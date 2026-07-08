package drafts

import (
	"context"
	"time"
)

// Draft represents a draft version of content
type Draft struct {
	DraftID      string
	ContentID    string
	CreatedAt    time.Time
	UpdatedAt    time.Time
	CreatedBy    string
	Title        string
	Content      []byte
	Status       string
	LastAutosave time.Time
	IsAutoSaving bool
}

// DraftService provides draft management functionality
type DraftService interface {
	CreateDraft(ctx context.Context, contentID, title string) (*Draft, error)
	GetDraft(ctx context.Context, draftID string) (*Draft, error)
	UpdateDraft(ctx context.Context, draftID string, content []byte) (*Draft, error)
	Autosave(ctx context.Context, draftID string, content []byte) error
	PublishDraft(ctx context.Context, draftID string) error
	DiscardDraft(ctx context.Context, draftID string) error
	ListDrafts(ctx context.Context, userID string) ([]*Draft, error)
	RecoverDraft(ctx context.Context, draftID string) (*Draft, error)
}

// DraftRepository defines persistence interface
type DraftRepository interface {
	Save(ctx context.Context, draft *Draft) error
	GetByID(ctx context.Context, id string) (*Draft, error)
	GetByContentID(ctx context.Context, contentID string) (*Draft, error)
	GetByUserID(ctx context.Context, userID string) ([]*Draft, error)
	Delete(ctx context.Context, id string) error
}
