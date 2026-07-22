package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/posts/domain"
)

// Service is the posts module's public API. Consolidated here (and in
// service_impl.go) instead of split across post_service.go/
// comment_service.go/like_service.go/feed_service.go/visibility_service.go —
// one implementation covering all of it is equivalent and much less
// overhead to maintain at this module's current size. Split it later if
// any one area (e.g. feed ranking) grows complex enough to earn its own file.
type Service interface {
	CreatePost(ctx context.Context, cmd CreatePostCommand) (*domain.Post, error)
	GetPost(ctx context.Context, id, viewerAccountID string) (*domain.Post, error)
	ListMyPosts(ctx context.Context, accountID string) ([]domain.Post, error)
	ListFeed(ctx context.Context, q FeedQuery) ([]domain.Post, error)
	DeletePost(ctx context.Context, id, accountID string) error

	LikePost(ctx context.Context, postID, accountID string) (*domain.Post, error)
	UnlikePost(ctx context.Context, postID, accountID string) (*domain.Post, error)

	AddComment(ctx context.Context, cmd CreateCommentCommand) (*domain.Comment, error)
	ListComments(ctx context.Context, postID string) ([]domain.Comment, error)
	DeleteComment(ctx context.Context, id, accountID string) error

	// UploadMedia stores a file (image/gif/audio) and returns its
	// shared.files id + resolved URL, ready to reference in
	// CreatePostCommand.Media[].FileID. Must be called BEFORE
	// CreatePost — a post's media list references already-uploaded files.
	UploadMedia(ctx context.Context, accountID string, data []byte, mimeType string) (fileID, url string, err error)
}

// FileStorage is the application layer's view of wherever uploaded
// media bytes actually get written. LocalStorage (infrastructure/storage)
// satisfies this today; swap in an S3-backed implementation later
// without touching this file.
type FileStorage interface {
	Save(bucket string, data []byte, ext string) (objectKey string, sizeBytes int64, checksumSHA256 string, err error)
}
