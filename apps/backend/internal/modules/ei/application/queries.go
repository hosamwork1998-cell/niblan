package application

// Queries for EI module
type GetKPIDetailsQuery struct {
	UserID  string
	KPIType string
}

type GetHealthStatusQuery struct {
	UserID string
}

type GetInsightsListQuery struct {
	UserID string
}

type GetReflectionsQuery struct {
	UserID string
}

type GetTrendsQuery struct {
	UserID string
}

type GetDashboardQuery struct {
	UserID string
}

type GetTimelineQuery struct {
	UserID string
}
