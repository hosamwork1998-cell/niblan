package handler

import (
	"errors"
	"io"
	"net/http"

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

// maxAvatarUploadBytes caps the raw request body. Set a bit above the
// application layer's 5MB content cap to leave room for multipart
// overhead (boundaries, headers) — the real size check happens in
// application.serviceImpl.UploadAvatar.
const maxAvatarUploadBytes = 6 * 1024 * 1024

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

func (h *ProfileHandler) UploadAvatar(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "missing account context"})
		return
	}

	c.Request.Body = http.MaxBytesReader(c.Writer, c.Request.Body, maxAvatarUploadBytes)

	fileHeader, err := c.FormFile("avatar")
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "avatar file is required (multipart field name: avatar)"})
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

	profile, err := h.service.UploadAvatar(c.Request.Context(), accountID, data, mimeType)
	if err != nil {
		status := http.StatusInternalServerError
		msg := "failed to upload avatar"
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

	return dto.ProfileResponse{
		ID:              profile.AccountID,
		Username:        profile.Username,
		DisplayName:     profile.DisplayName,
		Email:           email,
		Bio:             profile.Bio,
		AvatarURL:       profile.AvatarURL,
		CountryCode:     profile.CountryCode,
		Locale:          profile.Locale,
		IsProfilePublic: profile.IsProfilePublic,
		CreatedAt:       profile.CreatedAt,
		LastLoginAt:     profile.LastLoginAt,
	}
}
