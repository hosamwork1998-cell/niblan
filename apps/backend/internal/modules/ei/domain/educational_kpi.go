package domain

import "time"

// EducationalKPI represents a key performance indicator for educational metrics
type EducationalKPI struct {
	ID               string
	UserID           string
	MetricType       string
	Value            float64
	TargetValue      float64
	Percentage       float64
	Period           string
	LastUpdated      time.Time
	HistoricalValues []float64
	Trend            string // "up", "down", "stable"
}

// LearningHealth represents overall health of a learner
type LearningHealth struct {
	ID              string
	UserID          string
	HealthScore     float64 // 0-100
	Status          string  // "excellent", "good", "fair", "poor"
	Components      map[string]float64
	Recommendations []string
	LastUpdated     time.Time
}

// LearningInsight represents actionable insights for learners
type LearningInsight struct {
	ID          string
	UserID      string
	Title       string
	Description string
	Category    string
	Importance  string // "high", "medium", "low"
	ActionItems []string
	CreatedAt   time.Time
}

// LearningReflection represents reflection prompts and user responses
type LearningReflection struct {
	ID        string
	UserID    string
	Prompt    string
	Response  string
	Timestamp time.Time
	Sentiment string // "positive", "neutral", "negative"
}

// EducationalTrend represents learning trends over time
type EducationalTrend struct {
	ID         string
	UserID     string
	Metric     string
	Values     []float64
	Timestamps []time.Time
	Direction  string // "increasing", "decreasing", "stable"
}

// KnowledgeGap represents identified gaps in user knowledge
type KnowledgeGap struct {
	ID              string
	UserID          string
	Topic           string
	Severity        string // "critical", "high", "medium", "low"
	Resources       []string
	SuggestedTopics []string
}

// PersonalLearningTimeline represents a user's learning journey
type PersonalLearningTimeline struct {
	ID          string
	UserID      string
	Events      []LearningEvent
	Milestones  []LearningMilestone
	StartDate   time.Time
	LastUpdated time.Time
}

// LearningEvent represents a single learning event
type LearningEvent struct {
	ID        string
	Type      string
	Content   string
	Timestamp time.Time
	Impact    float64
}

// LearningMilestone represents significant achievements in learning
type LearningMilestone struct {
	ID          string
	Title       string
	Description string
	AchievedAt  time.Time
	Icon        string
}

// HistoricalSnapshot stores historical data for trend analysis
type HistoricalSnapshot struct {
	ID        string
	UserID    string
	Data      map[string]interface{}
	Timestamp time.Time
	Period    string // "daily", "weekly", "monthly"
}

// InstitutionalAnalytics represents analytics at institutional level
type InstitutionalAnalytics struct {
	ID                 string
	InstitutionID      string
	TotalLearners      int
	AverageEngagement  float64
	AveragePerformance float64
	TopPerformers      []string
	LowPerformers      []string
	LastUpdated        time.Time
}
