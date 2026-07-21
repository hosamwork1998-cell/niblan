package repository

import (
	"context"

	"github.com/niblan/niblan/internal/modules/content_creation/domain"
)

type CreationRepository interface {
	// ListByAccount returns everything an account has created (any
	// content_creation type), newest first.
	ListByAccount(ctx context.Context, accountID string) ([]domain.Creation, error)

	// FindByID returns a single creation (joined with its type), used
	// right after Create to return the full row.
	FindByID(ctx context.Context, id string) (*domain.Creation, error)

	// GetTypeIDByCode resolves a content_creation.types.id from its
	// type_code (e.g. "post"). Returns domain.ErrContentTypeNotFound if
	// the seed script hasn't been run.
	GetTypeIDByCode(ctx context.Context, typeCode string) (string, error)

	// Create inserts a new content_creation.creations row and returns
	// the full (joined) row.
	Create(ctx context.Context, accountID, contentTypeID, title string, description *string) (*domain.Creation, error)
}
