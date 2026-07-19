package repository

import (
	"context"

	"github.com/niblan/niblan/internal/modules/auth/domain"
)

// AccountRepository is the persistence contract for auth.accounts.
// The application layer depends on this interface, not on *sql.DB
// directly, so services stay testable without a real database.
type AccountRepository interface {
	Create(ctx context.Context, acc *domain.Account) error
	FindByEmail(ctx context.Context, email string) (*domain.Account, error)
	FindByID(ctx context.Context, id string) (*domain.Account, error)
	UpdateLastLogin(ctx context.Context, id string) error
	UpdatePasswordHash(ctx context.Context, id, newHash string) error
}
