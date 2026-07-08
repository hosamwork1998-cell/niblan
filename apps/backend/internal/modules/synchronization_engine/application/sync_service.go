package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/synchronization_engine/domain"
)

// SyncService defines interface for synchronization operations
type SyncService interface {
	StartSync(ctx context.Context, deviceID string) (*domain.SyncSession, error)
	SyncChanges(ctx context.Context, sessionID string, changes []interface{}) error
	ResolveSyncConflict(ctx context.Context, conflictID string, resolution interface{}) error
	EndSync(ctx context.Context, sessionID string) error
	GetSyncStatus(ctx context.Context, sessionID string) (*domain.SyncSession, error)
}

// SyncSessionRepository defines persistence interface
type SyncSessionRepository interface {
	Save(ctx context.Context, session *domain.SyncSession) error
	GetByID(ctx context.Context, id string) (*domain.SyncSession, error)
	Delete(ctx context.Context, id string) error
}
