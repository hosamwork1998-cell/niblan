package contentcreation

import (
	"database/sql"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/content_creation/application"
	"github.com/niblan/niblan/internal/modules/content_creation/infrastructure/repository"
	"github.com/niblan/niblan/internal/modules/content_creation/interfaces"
	"github.com/niblan/niblan/internal/modules/content_creation/interfaces/handler"
)

type Module struct {
	registerRoutes func(r gin.IRouter, authMiddleware gin.HandlerFunc)
}

func (m *Module) MountRoutes(r gin.IRouter, authMiddleware gin.HandlerFunc) {
	m.registerRoutes(r, authMiddleware)
}

func New(db *sql.DB) *Module {
	repo := repository.NewPostgresCreationRepository(db)
	service := application.NewService(repo)
	creationHandler := handler.NewCreationHandler(service)

	return &Module{
		registerRoutes: func(r gin.IRouter, authMiddleware gin.HandlerFunc) {
			interfaces.RegisterRoutes(r, authMiddleware, creationHandler)
		},
	}
}
