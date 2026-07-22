package repository

import (
	"context"

	"github.com/niblan/niblan/internal/modules/posts/domain"
)

type PostRepository interface {
	// Create inserts posts.posts and sets post.ID/CreatedAt/UpdatedAt on
	// the passed-in struct. Does not touch media/quotes — see MediaRepository.
	Create(ctx context.Context, post *domain.Post) error

	// FindByID loads a single post with its media, quotes, and author
	// attached. viewerAccountID (may be "") is used to populate LikedByViewer.
	FindByID(ctx context.Context, id, viewerAccountID string) (*domain.Post, error)

	// ListByAccount returns everything an account has posted (their own
	// profile view — includes drafts/private posts since it's their own
	// content), newest first, with media/quotes/author attached.
	ListByAccount(ctx context.Context, accountID, viewerAccountID string) ([]domain.Post, error)

	// ListFeed returns public, published posts across all accounts,
	// newest first — the basis for a home/discovery feed.
	ListFeed(ctx context.Context, viewerAccountID string, limit, offset int) ([]domain.Post, error)

	Delete(ctx context.Context, id, accountID string) error

	IncrementLikeCount(ctx context.Context, postID string, delta int) error
	IncrementCommentCount(ctx context.Context, postID string, delta int) error
}

// MediaRepository handles post_media and post_quotes — attachments are
// bulk-inserted right after the post itself is created.
type MediaRepository interface {
	AttachMedia(ctx context.Context, postID string, items []domain.Media) error
	AttachQuotes(ctx context.Context, postID string, items []domain.Quote) error

	// UploadFile records a freshly-uploaded file's metadata in
	// shared.files and returns its id — used by the standalone
	// "upload media, get a file_id back" endpoint that runs BEFORE a
	// post is created (a post can reference several already-uploaded files).
	UploadFile(ctx context.Context, bucket, objectKey, mimeType string, sizeBytes int64, checksumSHA256, uploadedBy string) (string, error)
}

type LikeRepository interface {
	// Like is idempotent: liking an already-liked post returns created=false, no error.
	Like(ctx context.Context, postID, accountID string) (created bool, err error)
	// Unlike is idempotent: unliking a not-liked post returns removed=false, no error.
	Unlike(ctx context.Context, postID, accountID string) (removed bool, err error)
}

type CommentRepository interface {
	Create(ctx context.Context, comment *domain.Comment) error
	ListByPost(ctx context.Context, postID string) ([]domain.Comment, error)
	Delete(ctx context.Context, id, accountID string) error
}
