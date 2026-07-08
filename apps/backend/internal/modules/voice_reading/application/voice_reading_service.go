package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/voice_reading/domain"
)

// VoiceReadingService defines interface for voice reading operations
type VoiceReadingService interface {
	StartReadingSession(ctx context.Context, bookID, userID string) (*domain.ReadingSession, error)
	UpdateReadingProgress(ctx context.Context, sessionID string, position int) error
	DetectCurrentSentence(ctx context.Context, sessionID string) (string, error)
	ProcessVoiceInput(ctx context.Context, sessionID string, audioData []byte) error
	EndReadingSession(ctx context.Context, sessionID string) error
	GetReadingProgress(ctx context.Context, sessionID string) (*domain.ReadingProgress, error)
}

// ReadingSessionRepository defines persistence interface
type ReadingSessionRepository interface {
	Save(ctx context.Context, session *domain.ReadingSession) error
	GetByID(ctx context.Context, id string) (*domain.ReadingSession, error)
	Delete(ctx context.Context, id string) error
}
