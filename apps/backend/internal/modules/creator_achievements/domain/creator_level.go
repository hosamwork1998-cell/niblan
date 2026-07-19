package domain

import "time"

// CreatorLevel represents creator tier/level
type CreatorLevel struct {
	ID            string
	CreatorID     string
	Level         int
	Title         string
	BadgeIcon     string
	Achievements  int
	NextThreshold int
	UpdatedAt     time.Time
}

// CreatorMilestone represents significant creator achievements
type CreatorMilestone struct {
	ID          string
	CreatorID   string
	Title       string
	Description string
	Category    string
	Icon        string
	EarnedAt    time.Time
}

// CreatorStreak represents creator activity streaks
type CreatorStreak struct {
	ID             string
	CreatorID      string
	CurrentStreak  int
	LongestStreak  int
	LastActivityAt time.Time
}

// CreatorQualityScore represents creator content quality
type CreatorQualityScore struct {
	ID               string
	CreatorID        string
	OverallScore     float64
	EngagementScore  float64
	OriginalityScore float64
	UpdatedAt        time.Time
}

// CreatorExclusiveBadge represents exclusive creator badges
type CreatorExclusiveBadge struct {
	ID        string
	CreatorID string
	BadgeID   string
	BadgeName string
	EarnedAt  time.Time
	Criteria  string
}
