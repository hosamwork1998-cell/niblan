package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/posts/application"
	"github.com/niblan/niblan/internal/modules/posts/interfaces/dto"
)

type LikeHandler struct {
	service application.Service
}

func NewLikeHandler(service application.Service) *LikeHandler {
	return &LikeHandler{service: service}
}

func (h *LikeHandler) Like(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "missing account context"})
		return
	}

	postID := c.Param("id")
	post, err := h.service.LikePost(c.Request.Context(), postID, accountID)
	if err != nil {
		status, msg := postErrorResponse(err)
		c.JSON(status, dto.ErrorResponse{Error: msg})
		return
	}

	c.JSON(http.StatusOK, toPostResponse(post))
}

func (h *LikeHandler) Unlike(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "missing account context"})
		return
	}

	postID := c.Param("id")
	post, err := h.service.UnlikePost(c.Request.Context(), postID, accountID)
	if err != nil {
		status, msg := postErrorResponse(err)
		c.JSON(status, dto.ErrorResponse{Error: msg})
		return
	}

	c.JSON(http.StatusOK, toPostResponse(post))
}
