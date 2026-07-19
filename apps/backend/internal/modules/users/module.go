package users

import (
	"database/sql"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/users/application"
	"github.com/niblan/niblan/internal/modules/users/infrastructure/repository"
	"github.com/niblan/niblan/internal/modules/users/infrastructure/storage"
	"github.com/niblan/niblan/internal/modules/users/interfaces"
	"github.com/niblan/niblan/internal/modules/users/interfaces/handler"
)

type Module struct {
	// ProfileCreator satisfies auth's application.ProfileCreator interface
	// (identical CreateProfile signature) — pass this straight into
	// auth.New() when wiring both modules together in main.go.
	ProfileCreator application.Service

	registerRoutes func(r gin.IRouter, authMiddleware gin.HandlerFunc)
}

// MountRoutes registers this module's endpoints on r, protected by
// authMiddleware (auth's Module.AuthMiddleware).
func (m *Module) MountRoutes(r gin.IRouter, authMiddleware gin.HandlerFunc) {
	m.registerRoutes(r, authMiddleware)
}

// New wires the users module.
//   - cdnBaseURL: how avatar_url gets built from shared.files (bucket, object_key).
//     Point it at wherever uploadsRootDir is served from, e.g.
//     "http://localhost:8080/files" if main.go does r.Static("/files", uploadsRootDir).
//   - uploadsRootDir: local disk folder where avatar files actually get written
//     (e.g. "./uploads" from UPLOADS_DIR env). Swap LocalStorage for an S3-backed
//     FileStorage implementation later without touching anything else here.
func New(db *sql.DB, cdnBaseURL, uploadsRootDir string) *Module {
	profileRepo := repository.NewPostgresProfileRepository(db, cdnBaseURL)
	fileStorage := storage.NewLocalStorage(uploadsRootDir, "avatars")
	service := application.NewService(profileRepo, fileStorage)
	profileHandler := handler.NewProfileHandler(service)

	return &Module{
		ProfileCreator: service,
		registerRoutes: func(r gin.IRouter, authMiddleware gin.HandlerFunc) {
			interfaces.RegisterRoutes(r, authMiddleware, profileHandler)
		},
	}
}
