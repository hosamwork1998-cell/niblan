package privacy

import (
	"context"
	"time"
)

// DeletionRequest represents a data deletion request
type DeletionRequest struct {
	RequestID    string
	UserID       string
	RequestType  string // "full_delete", "export", "anonymize"
	Status       string // "pending", "processing", "completed", "failed"
	CreatedAt    time.Time
	CompletedAt  *time.Time
	ErrorMessage string
}

// DeletionPipeline handles data deletion and privacy requests
type DeletionPipeline interface {
	RequestDeletion(ctx context.Context, userID, requestType string) (*DeletionRequest, error)
	ProcessDeletion(ctx context.Context, requestID string) error
	ExportData(ctx context.Context, userID string) ([]byte, error)
	AnonymizeData(ctx context.Context, userID string) error
	GetDeletionStatus(ctx context.Context, requestID string) (*DeletionRequest, error)
}

// PrivacyRepository defines persistence interface
type PrivacyRepository interface {
	SaveDeletionRequest(ctx context.Context, req *DeletionRequest) error
	GetDeletionRequest(ctx context.Context, requestID string) (*DeletionRequest, error)
	UpdateDeletionRequest(ctx context.Context, req *DeletionRequest) error
}
