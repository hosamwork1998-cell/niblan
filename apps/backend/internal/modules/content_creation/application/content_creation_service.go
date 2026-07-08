package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/content_creation/domain"
)

// ContentCreationService defines interface for content creation operations
type ContentCreationService interface {
	CreateContent(ctx context.Context, cmd CreateContentCommand) (*domain.Creation, error)
	UpdateContent(ctx context.Context, cmd UpdateContentCommand) (*domain.Creation, error)
	PublishContent(ctx context.Context, contentID string) error
	DeleteContent(ctx context.Context, contentID string) error
	GetContent(ctx context.Context, contentID string) (*domain.Creation, error)
	ListContentByCreator(ctx context.Context, creatorID string, limit, offset int) ([]*domain.Creation, error)
}

// CreateContentCommand represents content creation request
type CreateContentCommand struct {
	CreatorID   string
	Title       string
	Description string
	ContentType string
	Metadata    map[string]interface{}
}

// UpdateContentCommand represents content update request
type UpdateContentCommand struct {
	ContentID   string
	Title       string
	Description string
	Metadata    map[string]interface{}
}

// CreationRepository defines persistence interface
type CreationRepository interface {
	Save(ctx context.Context, creation *domain.Creation) error
	GetByID(ctx context.Context, id string) (*domain.Creation, error)
	GetByCreatorID(ctx context.Context, creatorID string) ([]*domain.Creation, error)
	Delete(ctx context.Context, id string) error
}
