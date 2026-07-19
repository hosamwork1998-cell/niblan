package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/users/domain"
	"github.com/niblan/niblan/internal/modules/users/infrastructure/repository"
)

// Service is the users module's public API.
//
// NOTE: CreateProfile has the exact same signature as auth's
// application.ProfileCreator interface. That's deliberate — a Service
// value can be passed directly as the ProfileCreator when wiring the
// auth module (see module.go), no adapter type needed.
type Service interface {
	CreateProfile(ctx context.Context, accountID, username, displayName string) error
	GetMyProfile(ctx context.Context, accountID string) (*domain.Profile, error)
	UploadAvatar(ctx context.Context, accountID string, data []byte, mimeType string) (*domain.Profile, error)
}

// FileStorage is the application layer's view of wherever avatar bytes
// actually get written. LocalStorage (infrastructure/storage) satisfies
// this today; swap in an S3-backed implementation later without
// touching this file.
type FileStorage interface {
	Save(data []byte, ext string) (bucket, objectKey string, sizeBytes int64, checksumSHA256 string, err error)
}

const maxAvatarSizeBytes = 5 * 1024 * 1024 // 5MB

var allowedAvatarMimeTypes = map[string]string{
	"image/png":  ".png",
	"image/jpeg": ".jpg",
	"image/webp": ".webp",
	"image/gif":  ".gif",
}

type serviceImpl struct {
	profiles repository.ProfileRepository
	storage  FileStorage
}

func NewService(profiles repository.ProfileRepository, storage FileStorage) Service {
	return &serviceImpl{profiles: profiles, storage: storage}
}

func (s *serviceImpl) CreateProfile(ctx context.Context, accountID, username, displayName string) error {
	return s.profiles.Create(ctx, accountID, username, displayName)
}

func (s *serviceImpl) GetMyProfile(ctx context.Context, accountID string) (*domain.Profile, error) {
	return s.profiles.FindByAccountID(ctx, accountID)
}

func (s *serviceImpl) UploadAvatar(ctx context.Context, accountID string, data []byte, mimeType string) (*domain.Profile, error) {
	ext, ok := allowedAvatarMimeTypes[mimeType]
	if !ok {
		return nil, domain.ErrUnsupportedFileType
	}
	if len(data) > maxAvatarSizeBytes {
		return nil, domain.ErrFileTooLarge
	}

	bucket, objectKey, sizeBytes, checksum, err := s.storage.Save(data, ext)
	if err != nil {
		return nil, err
	}

	fileID, err := s.profiles.InsertFile(ctx, bucket, objectKey, mimeType, sizeBytes, checksum, accountID)
	if err != nil {
		return nil, err
	}

	if err := s.profiles.SetAvatar(ctx, accountID, fileID); err != nil {
		return nil, err
	}

	return s.profiles.FindByAccountID(ctx, accountID)
}

