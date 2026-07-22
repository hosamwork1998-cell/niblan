package domain

import "errors"

var (
	ErrPostNotFound       = errors.New("post not found")
	ErrCommentNotFound    = errors.New("comment not found")
	ErrNotPostOwner       = errors.New("only the post's author can do this")
	ErrForbidden          = errors.New("not allowed to view this post")
	ErrInvalidVisibility  = errors.New("invalid visibility value")
	ErrInvalidMediaType   = errors.New("invalid media type")
	ErrFileTooLarge       = errors.New("file too large")
	ErrEmptyPost          = errors.New("post must have a title, body, or at least one attachment")
	ErrTooManyAttachments = errors.New("too many attachments on a single post")
)
