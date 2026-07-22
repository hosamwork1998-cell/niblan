package domain

import "time"

// Comment mirrors posts.post_comments. ParentCommentID enables threaded
// replies — nil means a top-level comment.
type Comment struct {
	ID              string
	PostID          string
	AccountID       string
	ParentCommentID *string
	Body            string
	CreatedAt       time.Time
	UpdatedAt       time.Time

	Author *Author
}
