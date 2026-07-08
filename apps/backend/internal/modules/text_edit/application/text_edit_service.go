package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/text_edit/domain"
)

// TextEditService defines interface for text editing operations
type TextEditService interface {
	CreateTimeline(ctx context.Context, contentID string, config map[string]interface{}) (*domain.EditTimeline, error)
	UpdateTimeline(ctx context.Context, timelineID string, config map[string]interface{}) (*domain.EditTimeline, error)
	ApplyEffect(ctx context.Context, timelineID string, effect *domain.Effect) error
	RemoveEffect(ctx context.Context, effectID string) error
	PublishTimeline(ctx context.Context, timelineID string) error
	GetTimeline(ctx context.Context, timelineID string) (*domain.EditTimeline, error)
}

// TimelineRepository defines persistence interface
type TimelineRepository interface {
	Save(ctx context.Context, timeline *domain.EditTimeline) error
	GetByID(ctx context.Context, id string) (*domain.EditTimeline, error)
	Delete(ctx context.Context, id string) error
}
