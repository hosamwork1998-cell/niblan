package application

import "context"

// AuthResult is returned by Register/Login on success.
type AuthResult struct {
	AccountID string
	Token     string
}

// Service is the auth module's public API, consumed by its HTTP handlers.
type Service interface {
	Register(ctx context.Context, cmd RegisterCommand) (*AuthResult, error)
	Login(ctx context.Context, cmd LoginCommand) (*AuthResult, error)
	RequestPasswordReset(ctx context.Context, email string) (string, error)
	ConfirmPasswordReset(ctx context.Context, token, newPassword string) error
}

// ProfileCreator lets the auth module ask the users module to create a
// profile row for a freshly-registered account, without auth importing
// users' internals directly. The users module will implement this
// interface (next step) and it gets injected when wiring in main.go.
type ProfileCreator interface {
	CreateProfile(ctx context.Context, accountID, username, displayName string) error
}
