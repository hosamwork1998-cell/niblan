package domain

import "errors"

var (
	// ErrContentTypeNotFound means content_creation.types has no row for
	// the requested type_code — almost always means seed-content-types.sql
	// hasn't been run yet.
	ErrContentTypeNotFound = errors.New("content type not found — run the seed script for content_creation.types")
	ErrCreationNotFound    = errors.New("creation not found")
)
