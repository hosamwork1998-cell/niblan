package application

import (
	"context"

	"github.com/niblan/niblan/internal/modules/ei/domain"
)

// EIService defines the interface for Educational Intelligence services
type EIService interface {
	// KPI Operations
	CalculateKPI(ctx context.Context, userID, kpiType string) (*domain.EducationalKPI, error)
	GetKPI(ctx context.Context, userID, kpiType string) (*domain.EducationalKPI, error)
	GetAllKPIs(ctx context.Context, userID string) ([]domain.EducationalKPI, error)

	// Health Operations
	AssessLearningHealth(ctx context.Context, userID string) (*domain.LearningHealth, error)
	GetLearningHealth(ctx context.Context, userID string) (*domain.LearningHealth, error)

	// Insight Operations
	GenerateInsights(ctx context.Context, userID string) ([]domain.LearningInsight, error)
	GetInsights(ctx context.Context, userID string) ([]domain.LearningInsight, error)

	// Reflection Operations
	CreateReflection(ctx context.Context, userID, prompt, response string) (*domain.LearningReflection, error)
	GetReflections(ctx context.Context, userID string) ([]domain.LearningReflection, error)

	// Trend Operations
	AnalyzeTrends(ctx context.Context, userID, metric string) (*domain.EducationalTrend, error)
	GetTrends(ctx context.Context, userID string) ([]domain.EducationalTrend, error)

	// Dashboard Operations
	GetDashboard(ctx context.Context, userID string) (map[string]interface{}, error)
	GetTimeline(ctx context.Context, userID string) (*domain.PersonalLearningTimeline, error)
}
