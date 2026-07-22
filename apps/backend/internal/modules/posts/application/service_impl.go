package application

import (
	"context"
	"fmt"
	"strings"
	"time"

	"github.com/niblan/niblan/internal/modules/posts/domain"
)

const (
	maxAttachmentsPerPost = 10
)

type mediaRule struct {
	ext       string
	mediaType domain.MediaType
	maxBytes  int64
}

var allowedMediaMimeTypes = map[string]mediaRule{
	"image/png":  {".png", domain.MediaImage, 5 * 1024 * 1024},
	"image/jpeg": {".jpg", domain.MediaImage, 5 * 1024 * 1024},
	"image/webp": {".webp", domain.MediaImage, 5 * 1024 * 1024},
	"image/gif":  {".gif", domain.MediaGIF, 8 * 1024 * 1024},
	"audio/mpeg": {".mp3", domain.MediaAudio, 20 * 1024 * 1024},
	"audio/wav":  {".wav", domain.MediaAudio, 20 * 1024 * 1024},
	"audio/ogg":  {".ogg", domain.MediaAudio, 20 * 1024 * 1024},
	"audio/webm": {".weba", domain.MediaAudio, 20 * 1024 * 1024},
}

type serviceImpl struct {
	repos      Repositories
	storage    FileStorage
	cdnBaseURL string
}

func NewService(repos Repositories, storage FileStorage, cdnBaseURL string) Service {
	return &serviceImpl{repos: repos, storage: storage, cdnBaseURL: cdnBaseURL}
}

func (s *serviceImpl) CreatePost(ctx context.Context, cmd CreatePostCommand) (*domain.Post, error) {
	visibility := domain.Visibility(cmd.Visibility)
	if cmd.Visibility == "" {
		visibility = domain.VisibilityPublic
	} else if !domain.ValidVisibility(cmd.Visibility) {
		return nil, domain.ErrInvalidVisibility
	}

	hasText := cmd.Title != nil && *cmd.Title != "" || cmd.Body != nil && *cmd.Body != ""
	if !hasText && len(cmd.Media) == 0 && len(cmd.Quotes) == 0 {
		return nil, domain.ErrEmptyPost
	}
	if len(cmd.Media) > maxAttachmentsPerPost {
		return nil, domain.ErrTooManyAttachments
	}

	now := time.Now()
	post := &domain.Post{
		AccountID:   cmd.AccountID,
		Title:       cmd.Title,
		Body:        cmd.Body,
		Visibility:  visibility,
		Status:      domain.StatusPublished,
		PublishedAt: &now,
	}

	if err := s.repos.Posts.Create(ctx, post); err != nil {
		return nil, err
	}

	if len(cmd.Media) > 0 {
		media := make([]domain.Media, 0, len(cmd.Media))
		for _, m := range cmd.Media {
			mt := domain.MediaType(m.Type)
			switch mt {
			case domain.MediaImage, domain.MediaGIF, domain.MediaAudio, domain.MediaVideo:
			default:
				return nil, domain.ErrInvalidMediaType
			}
			media = append(media, domain.Media{FileID: m.FileID, Type: mt, Position: m.Position, Caption: m.Caption})
		}
		if err := s.repos.Media.AttachMedia(ctx, post.ID, media); err != nil {
			return nil, err
		}
	}

	if len(cmd.Quotes) > 0 {
		quotes := make([]domain.Quote, 0, len(cmd.Quotes))
		for _, q := range cmd.Quotes {
			quotes = append(quotes, domain.Quote{QuoteText: q.QuoteText, Attribution: q.Attribution, Position: q.Position})
		}
		if err := s.repos.Media.AttachQuotes(ctx, post.ID, quotes); err != nil {
			return nil, err
		}
	}

	return s.repos.Posts.FindByID(ctx, post.ID, cmd.AccountID)
}

func (s *serviceImpl) GetPost(ctx context.Context, id, viewerAccountID string) (*domain.Post, error) {
	post, err := s.repos.Posts.FindByID(ctx, id, viewerAccountID)
	if err != nil {
		return nil, err
	}
	if !domain.CanView(post.Visibility, post.AccountID, viewerAccountID) {
		return nil, domain.ErrForbidden
	}
	return post, nil
}

func (s *serviceImpl) ListMyPosts(ctx context.Context, accountID string) ([]domain.Post, error) {
	return s.repos.Posts.ListByAccount(ctx, accountID, accountID)
}

func (s *serviceImpl) ListFeed(ctx context.Context, q FeedQuery) ([]domain.Post, error) {
	limit := q.Limit
	if limit <= 0 || limit > 50 {
		limit = 20
	}
	return s.repos.Posts.ListFeed(ctx, q.ViewerAccountID, limit, q.Offset)
}

func (s *serviceImpl) DeletePost(ctx context.Context, id, accountID string) error {
	return s.repos.Posts.Delete(ctx, id, accountID)
}

func (s *serviceImpl) LikePost(ctx context.Context, postID, accountID string) (*domain.Post, error) {
	created, err := s.repos.Likes.Like(ctx, postID, accountID)
	if err != nil {
		return nil, err
	}
	if created {
		if err := s.repos.Posts.IncrementLikeCount(ctx, postID, 1); err != nil {
			return nil, err
		}
	}
	return s.repos.Posts.FindByID(ctx, postID, accountID)
}

func (s *serviceImpl) UnlikePost(ctx context.Context, postID, accountID string) (*domain.Post, error) {
	removed, err := s.repos.Likes.Unlike(ctx, postID, accountID)
	if err != nil {
		return nil, err
	}
	if removed {
		if err := s.repos.Posts.IncrementLikeCount(ctx, postID, -1); err != nil {
			return nil, err
		}
	}
	return s.repos.Posts.FindByID(ctx, postID, accountID)
}

func (s *serviceImpl) AddComment(ctx context.Context, cmd CreateCommentCommand) (*domain.Comment, error) {
	comment := &domain.Comment{
		PostID:          cmd.PostID,
		AccountID:       cmd.AccountID,
		ParentCommentID: cmd.ParentCommentID,
		Body:            cmd.Body,
	}
	if err := s.repos.Comments.Create(ctx, comment); err != nil {
		return nil, err
	}
	if err := s.repos.Posts.IncrementCommentCount(ctx, cmd.PostID, 1); err != nil {
		return nil, err
	}
	return comment, nil
}

func (s *serviceImpl) ListComments(ctx context.Context, postID string) ([]domain.Comment, error) {
	return s.repos.Comments.ListByPost(ctx, postID)
}

func (s *serviceImpl) DeleteComment(ctx context.Context, id, accountID string) error {
	// NOTE: this doesn't decrement the parent post's comment_count — we'd
	// need the post_id first (DeleteComment only gets the comment id).
	// Acceptable for now (comment_count drifting slightly high on
	// deletes); revisit if that becomes a real problem.
	return s.repos.Comments.Delete(ctx, id, accountID)
}

func (s *serviceImpl) UploadMedia(ctx context.Context, accountID string, data []byte, mimeType string) (string, string, error) {
	rule, ok := allowedMediaMimeTypes[mimeType]
	if !ok {
		return "", "", domain.ErrInvalidMediaType
	}
	if int64(len(data)) > rule.maxBytes {
		return "", "", domain.ErrFileTooLarge
	}

	bucket := "posts-media"
	objectKey, sizeBytes, checksum, err := s.storage.Save(bucket, data, rule.ext)
	if err != nil {
		return "", "", err
	}

	fileID, err := s.repos.Media.UploadFile(ctx, bucket, objectKey, mimeType, sizeBytes, checksum, accountID)
	if err != nil {
		return "", "", err
	}

	url := ""
	if s.cdnBaseURL != "" {
		url = fmt.Sprintf("%s/%s/%s", strings.TrimRight(s.cdnBaseURL, "/"), bucket, objectKey)
	}

	return fileID, url, nil
}
