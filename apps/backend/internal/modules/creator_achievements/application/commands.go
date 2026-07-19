package application

// Commands
type UpdateCreatorLevelCommand struct {
	CreatorID string
}

type EarnMilestoneCommand struct {
	CreatorID   string
	MilestoneID string
}

type UpdateStreakCommand struct {
	CreatorID string
}

type EarnBadgeCommand struct {
	CreatorID string
	BadgeID   string
}

type UpdateQualityScoreCommand struct {
	CreatorID string
}

// Queries
type GetLevelQuery struct {
	CreatorID string
}

type GetMilestonesQuery struct {
	CreatorID string
}

type GetStreakQuery struct {
	CreatorID string
}

type GetBadgesQuery struct {
	CreatorID string
}

type GetQualityScoreQuery struct {
	CreatorID string
}
