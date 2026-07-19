package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/creator_achievements/domain"
)

// CreatorAchievementService interface
type CreatorAchievementService interface {
	// Level operations
	GetLevel(ctx context.Context, creatorID string) (*domain.CreatorLevel, error)
	UpdateLevel(ctx context.Context, creatorID string) error

	// Milestone operations
	GetMilestones(ctx context.Context, creatorID string) ([]domain.CreatorMilestone, error)
	EarnMilestone(ctx context.Context, creatorID, milestoneID string) error

	// Streak operations
	GetStreak(ctx context.Context, creatorID string) (*domain.CreatorStreak, error)
	UpdateStreak(ctx context.Context, creatorID string) error

	// Badge operations
	GetBadges(ctx context.Context, creatorID string) ([]domain.CreatorExclusiveBadge, error)
	EarnBadge(ctx context.Context, creatorID, badgeID string) error

	// Quality score
	GetQualityScore(ctx context.Context, creatorID string) (*domain.CreatorQualityScore, error)
	UpdateQualityScore(ctx context.Context, creatorID string) error
}
