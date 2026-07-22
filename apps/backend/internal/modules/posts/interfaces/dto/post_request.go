package dto

type MediaAttachmentRequest struct {
	FileID   string  `json:"file_id" binding:"required"`
	Type     string  `json:"type" binding:"required,oneof=image gif audio video"`
	Position int     `json:"position"`
	Caption  *string `json:"caption,omitempty"`
}

type QuoteRequest struct {
	QuoteText   string  `json:"quote_text" binding:"required"`
	Attribution *string `json:"attribution,omitempty"`
	Position    int     `json:"position"`
}

type CreatePostRequest struct {
	Title      *string                  `json:"title,omitempty"`
	Body       *string                  `json:"body,omitempty"`
	Visibility string                   `json:"visibility,omitempty"`
	Media      []MediaAttachmentRequest `json:"media,omitempty"`
	Quotes     []QuoteRequest           `json:"quotes,omitempty"`
}
