package domain

import "errors"

var (
	ErrAccountNotFound    = errors.New("account not found")
	ErrEmailAlreadyExists = errors.New("email already registered")
	ErrInvalidCredentials = errors.New("invalid email or password")
	ErrAccountNotUsable   = errors.New("account is suspended, banned or deactivated")
	ErrInvalidResetToken  = errors.New("invalid or expired reset token")
)
