package handler

import (
	"io"
	"net/http"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/posts/application"
	"github.com/niblan/niblan/internal/modules/posts/interfaces/dto"
)

// maxMediaUploadBytes caps the raw request body at the transport level,
// generously above the application layer's per-type limits (5-20MB) —
// Go's http.MaxBytesReader aborts the connection outright when its cap
// is hit mid-upload, so this needs enough headroom for real files to
// fully arrive before the business-rule limits reject them cleanly.
const maxMediaUploadBytes = 25 * 1024 * 1024

type MediaHandler struct {
	service application.Service
}

func NewMediaHandler(service application.Service) *MediaHandler {
	return &MediaHandler{service: service}
}

// Upload stores a file (image/gif/audio) and returns its file_id + url,
// ready to reference in POST /api/v1/posts media[].file_id. Call this
// once per file BEFORE creating the post.
func (h *MediaHandler) Upload(c *gin.Context) {
	accountID := c.GetString(AccountIDContextKey)
	if accountID == "" {
		c.JSON(http.StatusUnauthorized, dto.ErrorResponse{Error: "missing account context"})
		return
	}

	c.Request.Body = http.MaxBytesReader(c.Writer, c.Request.Body, maxMediaUploadBytes)

	fileHeader, err := c.FormFile("file")
	if err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "file is required (multipart field name: file)"})
		return
	}

	file, err := fileHeader.Open()
	if err != nil {
		c.JSON(http.StatusInternalServerError, dto.ErrorResponse{Error: "failed to read uploaded file"})
		return
	}
	defer file.Close()

	data, err := io.ReadAll(file)
	if err != nil {
		c.JSON(http.StatusBadRequest, dto.ErrorResponse{Error: "file too large or unreadable"})
		return
	}

	mimeType := fileHeader.Header.Get("Content-Type")

	fileID, url, err := h.service.UploadMedia(c.Request.Context(), accountID, data, mimeType)
	if err != nil {
		status, msg := postErrorResponse(err)
		c.JSON(status, dto.ErrorResponse{Error: msg})
		return
	}

	c.JSON(http.StatusCreated, dto.UploadMediaResponse{FileID: fileID, URL: url})
}
