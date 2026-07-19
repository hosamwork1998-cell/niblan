package domain

// Value objects for Educational Intelligence domain
type ValueObjects struct {
	// Placeholder for value object definitions
}

// MetricRange represents valid ranges for metrics
type MetricRange struct {
	Min float64
	Max float64
}

// PercentageChange represents percentage change in metrics
type PercentageChange struct {
	Current  float64
	Previous float64
	Change   float64
	Percent  float64
}

// ComparisonBenchmark represents benchmark comparisons
type ComparisonBenchmark struct {
	UserValue          float64
	PeerAverage        float64
	InstitutionAverage float64
	GlobalAverage      float64
}
