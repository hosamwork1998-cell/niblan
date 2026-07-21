package dto

type CreatePostRequest struct {
	Title       string  `json:"title" binding:"required,max=300"`
	Description *string `json:"description,omitempty"`
}
