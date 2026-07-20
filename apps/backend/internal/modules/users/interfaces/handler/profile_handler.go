package handler

import (
	"context"
	"errors"
	"io"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/users/application"
	"github.com/niblan/niblan/internal/modules/users/domain"
	"github.com/niblan/niblan/internal/modules/users/interfaces/dto"
)

// AccountIDContextKey must match auth's interfaces.AccountIDContextKey.
// Duplicated as a plain string constant (instead of importing the auth
// package) so the users module stays decoupled from auth's internals —
// both sides only need to agree on this one context key name.
const AccountIDContextKey = "account_id"

// maxImageUploadBytes caps the raw request body at the transport level,
// generously above the application layer's 5MB business limit (see
// application.maxImageSizeBytes) — Go's http.MaxBytesReader aborts the
// TCP connection outright when its cap is hit mid-upload (the browser
// sees ERR_CONNECTION_ABORTED, not a clean error response), so this
// needs enough headroom for real-world photos to fully arrive before
// the 5MB business rule rejects them cleanly.
const maxImageUploadBytes = 20 * 1024 * 1024

const birthDateLayout = "2006-01-02"

type ProfileHandler struct {
	service application.Service
}

func NewProfileHandler(service application.Service) *ProfileHandler {
	return &ProfileHandler{service: service}
}

func (h *ProfileHandler) Me(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "missing account context"})
		return
	}

	profile, err := h.service.GetMyProfile(c.Request.Context(), accountID)
	if err != nil {
		if errors.Is(err, domain.ErrProfileNotFound) {
			c.JSON(http.StatusNotFound, gin.H{"error": "profile not found"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to load profile"})
		return
	}

	c.JSON(http.StatusOK, toProfileResponse(profile))
}

func (h *ProfileHandler) UpdateProfile(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "missing account context"})
		return
	}

	var req dto.UpdateProfileRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid payload"})
		return
	}

	// nilIfEmpty treats an empty string on an optional field as "not
	// provided" — the frontend form sends every field on every save
	// (including ones the user never touched), so "" has to mean
	// "leave unchanged", not "clear this" or "reject the request".
	nilIfEmpty := func(s *string) *string {
		if s == nil || *s == "" {
			return nil
		}
		return s
	}

	countryCode := nilIfEmpty(req.CountryCode)
	if countryCode != nil && len(*countryCode) != 2 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "country_code must be 2 letters"})
		return
	}

	genderStr := nilIfEmpty(req.Gender)
	if genderStr != nil {
		switch *genderStr {
		case "male", "female", "unspecified":
		default:
			c.JSON(http.StatusBadRequest, gin.H{"error": "gender must be male, female or unspecified"})
			return
		}
	}

	if req.Username != nil && *req.Username != "" && (len(*req.Username) < 3 || len(*req.Username) > 30) {
		c.JSON(http.StatusBadRequest, gin.H{"error": "username must be between 3 and 30 characters"})
		return
	}
	if req.DisplayName != nil && len(*req.DisplayName) > 80 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "display_name must be at most 80 characters"})
		return
	}
	if req.Bio != nil && len(*req.Bio) > 500 {
		c.JSON(http.StatusBadRequest, gin.H{"error": "bio must be at most 500 characters"})
		return
	}

	update := domain.ProfileUpdate{
		Username:        nilIfEmpty(req.Username),
		DisplayName:     nilIfEmpty(req.DisplayName),
		Bio:             req.Bio, // empty bio is valid — it means "clear the bio"
		CountryCode:     countryCode,
		Locale:          nilIfEmpty(req.Locale),
		Timezone:        nilIfEmpty(req.Timezone),
		IsProfilePublic: req.IsProfilePublic,
	}

	if genderStr != nil {
		g := domain.Gender(*genderStr)
		update.Gender = &g
	}

	if bd := nilIfEmpty(req.BirthDate); bd != nil {
		parsed, err := time.Parse(birthDateLayout, *bd)
		if err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "birth_date must be in YYYY-MM-DD format"})
			return
		}
		update.BirthDate = &parsed
	}

	profile, err := h.service.UpdateProfile(c.Request.Context(), accountID, update)
	if err != nil {
		status, msg := profileUpdateErrorResponse(err)
		c.JSON(status, gin.H{"error": msg})
		return
	}

	c.JSON(http.StatusOK, toProfileResponse(profile))
}

func (h *ProfileHandler) UploadAvatar(c *gin.Context) {
	h.uploadImage(c, h.service.UploadAvatar)
}

func (h *ProfileHandler) UploadCover(c *gin.Context) {
	h.uploadImage(c, h.service.UploadCover)
}

// uploadImage handles the multipart parsing shared by the avatar and
// cover endpoints; upload (UploadAvatar or UploadCover) does the actual
// business-layer work — this is the only thing that differs between them.
func (h *ProfileHandler) uploadImage(c *gin.Context, upload func(ctx context.Context, accountID string, data []byte, mimeType string) (*domain.Profile, error)) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "missing account context"})
		return
	}

	c.Request.Body = http.MaxBytesReader(c.Writer, c.Request.Body, maxImageUploadBytes)

	fileHeader, err := c.FormFile("file")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "file is required (multipart field name: file)"})
		return
	}

	file, err := fileHeader.Open()
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to read uploaded file"})
		return
	}
	defer file.Close()

	data, err := io.ReadAll(file)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "file too large or unreadable"})
		return
	}

	mimeType := fileHeader.Header.Get("Content-Type")

	profile, err := upload(c.Request.Context(), accountID, data, mimeType)
	if err != nil {
		status := http.StatusInternalServerError
		msg := "failed to upload file"
		switch {
		case errors.Is(err, domain.ErrUnsupportedFileType):
			status = http.StatusUnsupportedMediaType
			msg = "unsupported file type — use png, jpeg, webp or gif"
		case errors.Is(err, domain.ErrFileTooLarge):
			status = http.StatusRequestEntityTooLarge
			msg = "file too large — max 5MB"
		}
		c.JSON(status, gin.H{"error": msg})
		return
	}

	c.JSON(http.StatusOK, toProfileResponse(profile))
}

func toProfileResponse(profile *domain.Profile) dto.ProfileResponse {
	email := ""
	if profile.Email != nil {
		email = *profile.Email
	}

	var birthDate *string
	if profile.BirthDate != nil {
		s := profile.BirthDate.Format(birthDateLayout)
		birthDate = &s
	}

	return dto.ProfileResponse{
		ID:              profile.AccountID,
		Username:        profile.Username,
		DisplayName:     profile.DisplayName,
		Email:           email,
		Bio:             profile.Bio,
		AvatarURL:       profile.AvatarURL,
		CoverURL:        profile.CoverURL,
		CountryCode:     profile.CountryCode,
		Locale:          profile.Locale,
		Timezone:        profile.Timezone,
		Gender:          string(profile.Gender),
		BirthDate:       birthDate,
		IsProfilePublic: profile.IsProfilePublic,
		CreatedAt:       profile.CreatedAt,
		LastLoginAt:     profile.LastLoginAt,
	}
}

func profileUpdateErrorResponse(err error) (int, string) {
	switch {
	case errors.Is(err, domain.ErrUsernameTaken):
		return http.StatusConflict, "username already taken"
	case errors.Is(err, domain.ErrInvalidCountryCode):
		return http.StatusBadRequest, "invalid country code"
	case errors.Is(err, domain.ErrProfileNotFound):
		return http.StatusNotFound, "profile not found"
	default:
		return http.StatusInternalServerError, "failed to update profile"
	}
}
