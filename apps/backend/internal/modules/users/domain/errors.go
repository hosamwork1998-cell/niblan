package domain

import "errors"

var (
	ErrProfileNotFound     = errors.New("profile not found")
	ErrUsernameTaken       = errors.New("username already taken")
	ErrUnsupportedFileType = errors.New("unsupported file type")
	ErrFileTooLarge        = errors.New("file too large")
	ErrInvalidCountryCode  = errors.New("invalid country code")
)
