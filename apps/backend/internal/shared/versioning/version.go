package versioning

import (
	"context"
	"time"
)

// Version represents a version of content
type Version struct {
	VersionID   string
	ContentID   string
	ContentType string
	CreatedAt   time.Time
	CreatedBy   string
	Content     []byte
	Metadata    map[string]interface{}
	IsActive    bool
}

// VersionService provides version management functionality
type VersionService interface {
	CreateVersion(ctx context.Context, contentID, contentType string, content []byte) (*Version, error)
	GetVersion(ctx context.Context, versionID string) (*Version, error)
	ListVersions(ctx context.Context, contentID string, limit, offset int) ([]*Version, error)
	RollbackToVersion(ctx context.Context, versionID string) error
	DeleteVersion(ctx context.Context, versionID string) error
	CompareVersions(ctx context.Context, versionID1, versionID2 string) (map[string]interface{}, error)
}

// VersionRepository defines persistence interface
type VersionRepository interface {
	Save(ctx context.Context, version *Version) error
	GetByID(ctx context.Context, id string) (*Version, error)
	GetByContentID(ctx context.Context, contentID string) ([]*Version, error)
	Delete(ctx context.Context, id string) error
}
