package application

// Commands and Queries for EI module
type CalculateKPICommand struct {
	UserID  string
	KPIType string
}

type GetKPIQuery struct {
	UserID  string
	KPIType string
}

type AssessHealthCommand struct {
	UserID string
}

type GenerateInsightsCommand struct {
	UserID string
}

type CreateReflectionCommand struct {
	UserID   string
	Prompt   string
	Response string
}

type AnalyzeTrendsCommand struct {
	UserID string
	Metric string
}
