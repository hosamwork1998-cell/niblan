package handler

import (
	"errors"
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/auth/application"
	"github.com/niblan/niblan/internal/modules/auth/domain"
	"github.com/niblan/niblan/internal/modules/auth/interfaces/dto"
)

type AuthHandler struct {
	service application.Service
}

func NewAuthHandler(service application.Service) *AuthHandler {
	return &AuthHandler{service: service}
}

func (h *AuthHandler) Register(c *gin.Context) {
	var req dto.RegisterRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid payload"})
		return
	}

	result, err := h.service.Register(c.Request.Context(), application.RegisterCommand{
		Username:    req.Username,
		DisplayName: req.DisplayName,
		Email:       req.Email,
		Password:    req.Password,
	})
	if err != nil {
		status := http.StatusInternalServerError
		if errors.Is(err, domain.ErrEmailAlreadyExists) {
			status = http.StatusConflict
		}
		c.JSON(status, dto.ErrorResponse{Error: err.Error()})
		return
	}

	c.JSON(http.StatusCreated, dto.AuthResponse{AccountID: result.AccountID, Token: result.Token})
}

func (h *AuthHandler) Login(c *gin.Context) {
	var req dto.LoginRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid payload"})
		return
	}

	result, err := h.service.Login(c.Request.Context(), application.LoginCommand{
		Email:    req.Email,
		Password: req.Password,
	})
	if err != nil {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "invalid email or password"})
		return
	}

	c.JSON(http.StatusOK, dto.AuthResponse{AccountID: result.AccountID, Token: result.Token})
}
