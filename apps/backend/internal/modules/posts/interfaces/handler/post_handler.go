package handler

import (
	"errors"
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/posts/application"
	"github.com/niblan/niblan/internal/modules/posts/domain"
	"github.com/niblan/niblan/internal/modules/posts/interfaces/dto"
)

type PostHandler struct {
	service application.Service
}

func NewPostHandler(service application.Service) *PostHandler {
	return &PostHandler{service: service}
}

func (h *PostHandler) Create(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "missing account context"})
		return
	}

	var req dto.CreatePostRequest
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "invalid payload"})
		return
	}

	media := make([]application.MediaInput, 0, len(req.Media))
	for _, m := range req.Media {
		media = append(media, application.MediaInput{FileID: m.FileID, Type: m.Type, Position: m.Position, Caption: m.Caption})
	}
	quotes := make([]application.QuoteInput, 0, len(req.Quotes))
	for _, q := range req.Quotes {
		quotes = append(quotes, application.QuoteInput{QuoteText: q.QuoteText, Attribution: q.Attribution, Position: q.Position})
	}

	post, err := h.service.CreatePost(c.Request.Context(), application.CreatePostCommand{
		AccountID:  accountID,
		Title:      req.Title,
		Body:       req.Body,
		Visibility: req.Visibility,
		Media:      media,
		Quotes:     quotes,
	})
	if err != nil {
		status, msg := postErrorResponse(err)
		c.JSON(status, dto.ErrorResponse{Error: msg})
		return
	}

	c.JSON(http.StatusCreated, toPostResponse(post))
}

func (h *PostHandler) Get(c *gin.Context) {
	viewerAccountID := c.GetString(AccountIDContextKey) // may be "" for anonymous
	id := c.Param("id")

	post, err := h.service.GetPost(c.Request.Context(), id, viewerAccountID)
	if err != nil {
		status, msg := postErrorResponse(err)
		c.JSON(status, dto.ErrorResponse{Error: msg})
		return
	}

	c.JSON(http.StatusOK, toPostResponse(post))
}

func (h *PostHandler) ListMine(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "missing account context"})
		return
	}

	posts, err := h.service.ListMyPosts(c.Request.Context(), accountID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "failed to load posts"})
		return
	}

	items := make([]dto.PostResponse, 0, len(posts))
	for i := range posts {
		items = append(items, toPostResponse(&posts[i]))
	}
	c.JSON(http.StatusOK, dto.ListPostsResponse{Posts: items})
}

func (h *PostHandler) Delete(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "missing account context"})
		return
	}

	id := c.Param("id")
	if err := h.service.DeletePost(c.Request.Context(), id, accountID); err != nil {
		status, msg := postErrorResponse(err)
		c.JSON(status, dto.ErrorResponse{Error: msg})
		return
	}

	c.Status(http.StatusNoContent)
}

func postErrorResponse(err error) (int, string) {
	switch {
	case errors.Is(err, domain.ErrPostNotFound):
		return http.StatusNotFound, "post not found"
	case errors.Is(err, domain.ErrForbidden):
		return http.StatusForbidden, "not allowed to view this post"
	case errors.Is(err, domain.ErrInvalidVisibility):
		return http.StatusBadRequest, "invalid visibility value"
	case errors.Is(err, domain.ErrInvalidMediaType):
		return http.StatusBadRequest, "invalid media type"
	case errors.Is(err, domain.ErrFileTooLarge):
		return http.StatusRequestEntityTooLarge, "file too large"
	case errors.Is(err, domain.ErrEmptyPost):
		return http.StatusBadRequest, "post must have a title, body, or at least one attachment"
	case errors.Is(err, domain.ErrTooManyAttachments):
		return http.StatusBadRequest, "too many attachments on a single post"
	default:
		return http.StatusInternalServerError, "something went wrong"
	}
}
