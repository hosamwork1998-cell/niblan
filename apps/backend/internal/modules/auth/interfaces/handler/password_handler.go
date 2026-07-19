package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/auth/application"
	"github.com/niblan/niblan/internal/modules/auth/interfaces/dto"
)

type PasswordHandler struct {
	service application.Service
}

func NewPasswordHandler(service application.Service) *PasswordHandler {
	return &PasswordHandler{service: service}
}

func (h *PasswordHandler) RequestReset(c *gin.Context) {
	var req dto.PasswordResetRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid payload"})
		return
	}

	token, err := h.service.RequestPasswordReset(c.Request.Context(), req.Email)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "failed to generate reset token"})
		return
	}

	// TODO: once an email provider is wired up, send `token` by email
	// instead of returning it in the response.
	c.JSON(http.StatusOK, gin.H{
		"message": "if the account exists, a reset code was sent",
		"token":   token,
	})
}

func (h *PasswordHandler) ConfirmReset(c *gin.Context) {
	var req dto.PasswordResetConfirmRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid payload"})
		return
	}

	if err := h.service.ConfirmPasswordReset(c.Request.Context(), req.Token, req.Password); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: err.Error()})
		return
	}

	c.JSON(http.StatusOK, gin.H{"message": "password updated"})
}
