package domain

// CreatorAchievementErrors
type CreatorAchievementError struct {
	Code    string
	Message string
}

func (e *CreatorAchievementError) Error() string {
	return e.Message
}

var (
	ErrCreatorNotFound    = &CreatorAchievementError{Code: "CREATOR_NOT_FOUND", Message: "Creator not found"}
	ErrInvalidAchievement = &CreatorAchievementError{Code: "INVALID_ACHIEVEMENT", Message: "Invalid achievement"}
	ErrAlreadyEarned      = &CreatorAchievementError{Code: "ALREADY_EARNED", Message: "Achievement already earned"}
)
