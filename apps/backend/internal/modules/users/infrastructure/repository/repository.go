package repository

import (
	"context"

	"github.com/niblan/niblan/internal/modules/users/domain"
)

type ProfileRepository interface {
	// Create inserts a users.profiles row for an account that was just
	// created in auth.accounts. Called by the auth module through the
	// ProfileCreator interface at registration time.
	Create(ctx context.Context, accountID, username, displayName string) error

	// FindByAccountID returns the full profile (joined with account
	// email and resolved avatar URL) for GET /users/me.
	FindByAccountID(ctx context.Context, accountID string) (*domain.Profile, error)

	// InsertFile records an uploaded file's metadata in shared.files
	// and returns its id. The actual bytes are already on disk (or
	// wherever FileStorage put them) by the time this is called.
	InsertFile(ctx context.Context, bucket, objectKey, mimeType string, sizeBytes int64, checksumSHA256, uploadedBy string) (string, error)

	// SetAvatar points a profile's avatar_file_id at an existing shared.files row.
	SetAvatar(ctx context.Context, accountID, fileID string) error

	// SetCover points a profile's cover_file_id at an existing shared.files row.
	SetCover(ctx context.Context, accountID, fileID string) error

	// Update applies a partial update (PATCH semantics — nil fields are
	// left untouched) to a profile.
	Update(ctx context.Context, accountID string, update domain.ProfileUpdate) error
}
