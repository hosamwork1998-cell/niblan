package handler

import (
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/posts/application"
	"github.com/niblan/niblan/internal/modules/posts/interfaces/dto"
)

type FeedHandler struct {
	service application.Service
}

func NewFeedHandler(service application.Service) *FeedHandler {
	return &FeedHandler{service: service}
}

func (h *FeedHandler) List(c *gin.Context) {
	viewerAccountID := c.GetString(AccountIDContextKey) // may be "" for anonymous viewers

	limit, _ := strconv.Atoi(c.Query("limit"))
	offset, _ := strconv.Atoi(c.Query("offset"))

	posts, err := h.service.ListFeed(c.Request.Context(), application.FeedQuery{
		ViewerAccountID: viewerAccountID,
		Limit:           limit,
		Offset:          offset,
	})
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "failed to load feed"})
		return
	}

	items := make([]dto.PostResponse, 0, len(posts))
	for i := range posts {
		items = append(items, toPostResponse(&posts[i]))
	}
	c.JSON(http.StatusOK, dto.FeedResponse{Posts: items, Limit: limit, Offset: offset})
}
