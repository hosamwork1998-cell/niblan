package dto

type CreateCommentRequest struct {
	Body            string  `json:"body" binding:"required,max=2000"`
	ParentCommentID *string `json:"parent_comment_id,omitempty"`
}
