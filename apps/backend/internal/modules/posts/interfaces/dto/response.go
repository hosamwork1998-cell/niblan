package dto

import "time"

type ListPostsResponse struct {
	Posts []PostResponse `json:"posts"`
}

type CommentResponse struct {
	ID              string          `json:"id"`
	PostID          string          `json:"post_id"`
	ParentCommentID *string         `json:"parent_comment_id"`
	Body            string          `json:"body"`
	CreatedAt       time.Time       `json:"created_at"`
	Author          *AuthorResponse `json:"author"`
}

type ListCommentsResponse struct {
	Comments []CommentResponse `json:"comments"`
}

type ErrorResponse struct {
	Error string `json:"error"`
}

type UploadMediaResponse struct {
	FileID string `json:"file_id"`
	URL    string `json:"url"`
}
