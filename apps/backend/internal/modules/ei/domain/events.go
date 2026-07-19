package domain

// Domain Events for Educational Intelligence
type EIEvent interface {
	GetAggregateID() string
	GetTimestamp() string
	GetEventType() string
}

// KPICalculatedEvent fired when KPI is calculated
type KPICalculatedEvent struct {
	UserID    string
	KPIType   string
	Value     float64
	Timestamp string
}

func (e *KPICalculatedEvent) GetAggregateID() string {
	return e.UserID
}

func (e *KPICalculatedEvent) GetTimestamp() string {
	return e.Timestamp
}

func (e *KPICalculatedEvent) GetEventType() string {
	return "kpi.calculated"
}

// InsightGeneratedEvent fired when insight is generated
type InsightGeneratedEvent struct {
	UserID    string
	InsightID string
	Title     string
	Timestamp string
}

func (e *InsightGeneratedEvent) GetAggregateID() string {
	return e.UserID
}

func (e *InsightGeneratedEvent) GetTimestamp() string {
	return e.Timestamp
}

func (e *InsightGeneratedEvent) GetEventType() string {
	return "insight.generated"
}

// HealthStatusChangedEvent fired when health status changes
type HealthStatusChangedEvent struct {
	UserID         string
	PreviousStatus string
	NewStatus      string
	Timestamp      string
}

func (e *HealthStatusChangedEvent) GetAggregateID() string {
	return e.UserID
}

func (e *HealthStatusChangedEvent) GetTimestamp() string {
	return e.Timestamp
}

func (e *HealthStatusChangedEvent) GetEventType() string {
	return "health.status_changed"
}

// TrendAnalyzedEvent fired when trend analysis is complete
type TrendAnalyzedEvent struct {
	UserID    string
	Metric    string
	Direction string
	Timestamp string
}

func (e *TrendAnalyzedEvent) GetAggregateID() string {
	return e.UserID
}

func (e *TrendAnalyzedEvent) GetTimestamp() string {
	return e.Timestamp
}

func (e *TrendAnalyzedEvent) GetEventType() string {
	return "trend.analyzed"
}
