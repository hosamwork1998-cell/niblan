package dto

// Dashboard DTO
type DashboardResponse struct {
	UserID   string       `json:"user_id"`
	KPIs     []KPIDTO     `json:"kpis"`
	Health   HealthDTO    `json:"health"`
	Insights []InsightDTO `json:"insights"`
	Timeline TimelineDTO  `json:"timeline"`
}

type KPIDTO struct {
	ID          string  `json:"id"`
	Type        string  `json:"type"`
	Value       float64 `json:"value"`
	TargetValue float64 `json:"target_value"`
	Percentage  float64 `json:"percentage"`
	Trend       string  `json:"trend"`
}

type HealthDTO struct {
	Score           float64            `json:"score"`
	Status          string             `json:"status"`
	Components      map[string]float64 `json:"components"`
	Recommendations []string           `json:"recommendations"`
}

type InsightDTO struct {
	ID          string   `json:"id"`
	Title       string   `json:"title"`
	Description string   `json:"description"`
	Category    string   `json:"category"`
	Importance  string   `json:"importance"`
	ActionItems []string `json:"action_items"`
}

type TimelineDTO struct {
	UserID     string         `json:"user_id"`
	Events     []EventDTO     `json:"events"`
	Milestones []MilestoneDTO `json:"milestones"`
}

type EventDTO struct {
	ID        string  `json:"id"`
	Type      string  `json:"type"`
	Content   string  `json:"content"`
	Timestamp string  `json:"timestamp"`
	Impact    float64 `json:"impact"`
}

type MilestoneDTO struct {
	Title       string `json:"title"`
	Description string `json:"description"`
	AchievedAt  string `json:"achieved_at"`
}
