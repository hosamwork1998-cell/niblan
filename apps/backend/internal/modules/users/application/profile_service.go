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
	UpdateProfile(ctx context.Context, accountID string, update domain.ProfileUpdate) (*domain.Profile, error)
	UploadAvatar(ctx context.Context, accountID string, data []byte, mimeType string) (*domain.Profile, error)
	UploadCover(ctx context.Context, accountID string, data []byte, mimeType string) (*domain.Profile, error)
}

// FileStorage is the application layer's view of wherever uploaded image
// bytes actually get written. LocalStorage (infrastructure/storage)
// satisfies this today; swap in an S3-backed implementation later
// without touching this file.
type FileStorage interface {
	Save(bucket string, data []byte, ext string) (objectKey string, sizeBytes int64, checksumSHA256 string, err error)
}

const maxImageSizeBytes = 5 * 1024 * 1024 // 5MB, applies to both avatar and cover

var allowedImageMimeTypes = map[string]string{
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

func (s *serviceImpl) UpdateProfile(ctx context.Context, accountID string, update domain.ProfileUpdate) (*domain.Profile, error) {
	if err := s.profiles.Update(ctx, accountID, update); err != nil {
		return nil, err
	}
	return s.profiles.FindByAccountID(ctx, accountID)
}

func (s *serviceImpl) UploadAvatar(ctx context.Context, accountID string, data []byte, mimeType string) (*domain.Profile, error) {
	return s.uploadImage(ctx, accountID, "avatars", data, mimeType, s.profiles.SetAvatar)
}

func (s *serviceImpl) UploadCover(ctx context.Context, accountID string, data []byte, mimeType string) (*domain.Profile, error) {
	return s.uploadImage(ctx, accountID, "covers", data, mimeType, s.profiles.SetCover)
}

// uploadImage is the shared plumbing behind UploadAvatar/UploadCover:
// validate → save to storage → record in shared.files → point the
// profile's avatar_file_id/cover_file_id at it via setter → return the
// fresh profile. The only differences between avatar and cover are the
// storage bucket and which repository setter gets called.
func (s *serviceImpl) uploadImage(ctx context.Context, accountID, bucket string, data []byte, mimeType string, setter func(ctx context.Context, accountID, fileID string) error) (*domain.Profile, error) {
	ext, ok := allowedImageMimeTypes[mimeType]
	if !ok {
		return nil, domain.ErrUnsupportedFileType
	}
	if len(data) > maxImageSizeBytes {
		return nil, domain.ErrFileTooLarge
	}

	objectKey, sizeBytes, checksum, err := s.storage.Save(bucket, data, ext)
	if err != nil {
		return nil, err
	}

	fileID, err := s.profiles.InsertFile(ctx, bucket, objectKey, mimeType, sizeBytes, checksum, accountID)
	if err != nil {
		return nil, err
	}

	if err := setter(ctx, accountID, fileID); err != nil {
		return nil, err
	}

	return s.profiles.FindByAccountID(ctx, accountID)
}
