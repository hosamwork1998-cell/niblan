package domain

import "time"

// CreatorAchievementEvent represents domain events
type CreatorAchievementEvent interface {
	GetCreatorID() string
	GetTimestamp() time.Time
}

// MilestoneEarnedEvent
type MilestoneEarnedEvent struct {
	CreatorID   string
	MilestoneID string
	Title       string
	Timestamp   time.Time
}

func (e *MilestoneEarnedEvent) GetCreatorID() string {
	return e.CreatorID
}

func (e *MilestoneEarnedEvent) GetTimestamp() time.Time {
	return e.Timestamp
}

// LevelUpEvent
type LevelUpEvent struct {
	CreatorID string
	NewLevel  int
	Timestamp time.Time
}

func (e *LevelUpEvent) GetCreatorID() string {
	return e.CreatorID
}

func (e *LevelUpEvent) GetTimestamp() time.Time {
	return e.Timestamp
}

// StreakUpdatedEvent
type StreakUpdatedEvent struct {
	CreatorID     string
	CurrentStreak int
	Timestamp     time.Time
}

func (e *StreakUpdatedEvent) GetCreatorID() string {
	return e.CreatorID
}

func (e *StreakUpdatedEvent) GetTimestamp() time.Time {
	return e.Timestamp
}

// BadgeEarnedEvent
type BadgeEarnedEvent struct {
	CreatorID string
	BadgeID   string
	BadgeName string
	Timestamp time.Time
}

func (e *BadgeEarnedEvent) GetCreatorID() string {
	return e.CreatorID
}

func (e *BadgeEarnedEvent) GetTimestamp() time.Time {
	return e.Timestamp
}
