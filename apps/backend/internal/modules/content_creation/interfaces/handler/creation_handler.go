package handler

import (
	"errors"
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/content_creation/application"
	"github.com/niblan/niblan/internal/modules/content_creation/domain"
	"github.com/niblan/niblan/internal/modules/content_creation/interfaces/dto"
)

// AccountIDContextKey must match auth's interfaces.AccountIDContextKey
// and users/interfaces/handler's copy of the same constant — every
// module that sits behind RequireAuth reads the account id from this
// same Gin context key.
const AccountIDContextKey = "account_id"

type CreationHandler struct {
	service application.Service
}

func NewCreationHandler(service application.Service) *CreationHandler {
	return &CreationHandler{service: service}
}

func (h *CreationHandler) ListMine(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "missing account context"})
		return
	}

	creations, err := h.service.ListMyCreations(c.Request.Context(), accountID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to load creations"})
		return
	}

	items := make([]dto.CreationResponse, 0, len(creations))
	for _, cr := range creations {
		items = append(items, toCreationResponse(&cr))
	}

	c.JSON(http.StatusOK, dto.ListCreationsResponse{Creations: items})
}

func (h *CreationHandler) Create(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, gin.H{"error": "missing account context"})
		return
	}

	var req dto.CreatePostRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid payload — title is required"})
		return
	}

	creation, err := h.service.CreatePost(c.Request.Context(), accountID, req.Title, req.Description)
	if err != nil {
		if errors.Is(err, domain.ErrContentTypeNotFound) {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "post type not configured — run seed-content-types.sql"})
			return
		}
		c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create post"})
		return
	}

	c.JSON(http.StatusCreated, toCreationResponse(creation))
}

func toCreationResponse(cr *domain.Creation) dto.CreationResponse {
	return dto.CreationResponse{
		ID:          cr.ID,
		TypeCode:    cr.TypeCode,
		TypeName:    cr.TypeDisplayName,
		Title:       cr.Title,
		Description: cr.Description,
		Status:      string(cr.Status),
		PublishedAt: cr.PublishedAt,
		CreatedAt:   cr.CreatedAt,
	}
}
