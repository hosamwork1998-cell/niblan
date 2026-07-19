package application

// Repository interfaces
type EducationalKPIRepository interface {
	Save(kpi interface{}) error
	FindByUserID(userID string) (interface{}, error)
	FindByUserAndType(userID, kpiType string) (interface{}, error)
}

type LearningHealthRepository interface {
	Save(health interface{}) error
	FindByUserID(userID string) (interface{}, error)
}

type LearningInsightRepository interface {
	Save(insight interface{}) error
	FindByUserID(userID string) (interface{}, error)
}

type LearningReflectionRepository interface {
	Save(reflection interface{}) error
	FindByUserID(userID string) (interface{}, error)
}

type EducationalTrendRepository interface {
	Save(trend interface{}) error
	FindByUserID(userID string) (interface{}, error)
}

type TimelineRepository interface {
	Save(timeline interface{}) error
	FindByUserID(userID string) (interface{}, error)
}

type KnowledgeGapRepository interface {
	Save(gap interface{}) error
	FindByUserID(userID string) (interface{}, error)
}
