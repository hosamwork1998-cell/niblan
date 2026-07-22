package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/posts/application"
	"github.com/niblan/niblan/internal/modules/posts/interfaces/dto"
)

type CommentHandler struct {
	service application.Service
}

func NewCommentHandler(service application.Service) *CommentHandler {
	return &CommentHandler{service: service}
}

func (h *CommentHandler) Create(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "missing account context"})
		return
	}

	postID := c.Param("id")

	var req dto.CreateCommentRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid payload — body is required"})
		return
	}

	comment, err := h.service.AddComment(c.Request.Context(), application.CreateCommentCommand{
		PostID:          postID,
		AccountID:       accountID,
		ParentCommentID: req.ParentCommentID,
		Body:            req.Body,
	})
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "failed to add comment"})
		return
	}

	c.JSON(http.StatusCreated, toCommentResponse(comment))
}

func (h *CommentHandler) List(c *gin.Context) {
	postID := c.Param("id")

	comments, err := h.service.ListComments(c.Request.Context(), postID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "failed to load comments"})
		return
	}

	items := make([]dto.CommentResponse, 0, len(comments))
	for i := range comments {
		items = append(items, toCommentResponse(&comments[i]))
	}
	c.JSON(http.StatusOK, dto.ListCommentsResponse{Comments: items})
}

func (h *CommentHandler) Delete(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "missing account context"})
		return
	}

	commentID := c.Param("commentId")
	if err := h.service.DeleteComment(c.Request.Context(), commentID, accountID); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "failed to delete comment"})
		return
	}

	c.Status(http.StatusNoContent)
}
