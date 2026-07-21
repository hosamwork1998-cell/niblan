package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/content_creation/domain"
	"github.com/niblan/niblan/internal/modules/content_creation/infrastructure/repository"
)

// postTypeCode is the content_creation.types.type_code used for plain
// profile posts (see seed-content-types.sql). CreatePost always uses
// this — creating books/articles/podcast episodes/etc. will be separate
// service methods when we get to those tabs, each resolving its own type_code.
const postTypeCode = "post"

type Service interface {
	ListMyCreations(ctx context.Context, accountID string) ([]domain.Creation, error)
	CreatePost(ctx context.Context, accountID, title string, description *string) (*domain.Creation, error)
}

type serviceImpl struct {
	creations repository.CreationRepository
}

func NewService(creations repository.CreationRepository) Service {
	return &serviceImpl{creations: creations}
}

func (s *serviceImpl) ListMyCreations(ctx context.Context, accountID string) ([]domain.Creation, error) {
	return s.creations.ListByAccount(ctx, accountID)
}

func (s *serviceImpl) CreatePost(ctx context.Context, accountID, title string, description *string) (*domain.Creation, error) {
	typeID, err := s.creations.GetTypeIDByCode(ctx, postTypeCode)
	if err != nil {
		return nil, err
	}
	return s.creations.Create(ctx, accountID, typeID, title, description)
}
