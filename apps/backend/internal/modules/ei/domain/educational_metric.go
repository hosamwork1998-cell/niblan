package domain

// EducationalMetric represents a single educational metric
type EducationalMetric struct {
	ID        string
	KPIId     string
	Name      string
	Value     float64
	Unit      string
	Timestamp string
}

// EducationalTrendRecord represents trend data
type EducationalTrendRecord struct {
	ID        string
	UserID    string
	Metric    string
	Value     float64
	Direction string
	Timestamp string
}

// ValueObjects and constants
const (
	MetricTypeEngagement    = "engagement"
	MetricTypePerformance   = "performance"
	MetricTypeProgress      = "progress"
	MetricTypeRetention     = "retention"
	MetricTypeComprehension = "comprehension"

	HealthStatusExcellent = "excellent"
	HealthStatusGood      = "good"
	HealthStatusFair      = "fair"
	HealthStatusPoor      = "poor"

	TrendUp     = "up"
	TrendDown   = "down"
	TrendStable = "stable"
)
