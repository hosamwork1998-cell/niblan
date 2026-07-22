package posts

import (
	"database/sql"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/posts/application"
	"github.com/niblan/niblan/internal/modules/posts/infrastructure/repository"
	"github.com/niblan/niblan/internal/modules/posts/infrastructure/storage"
	"github.com/niblan/niblan/internal/modules/posts/interfaces"
	"github.com/niblan/niblan/internal/modules/posts/interfaces/handler"
)

type Module struct {
	registerRoutes func(r gin.IRouter, authMiddleware gin.HandlerFunc)
}

func (m *Module) MountRoutes(r gin.IRouter, authMiddleware gin.HandlerFunc) {
	m.registerRoutes(r, authMiddleware)
}

// New wires the posts module.
//   - cdnBaseURL: same value passed to the users module — resolves
//     media/avatar URLs from shared.files.
//   - uploadsRootDir: local disk folder where post media actually gets
//     written (e.g. "./uploads", same UPLOADS_DIR as the users module —
//     media lands in a "posts-media" subfolder there).
func New(db *sql.DB, cdnBaseURL, uploadsRootDir string) *Module {
	repos := application.Repositories{
		Posts:    repository.NewPostgresPostRepository(db, cdnBaseURL),
		Media:    repository.NewPostgresMediaRepository(db),
		Likes:    repository.NewPostgresLikeRepository(db),
		Comments: repository.NewPostgresCommentRepository(db, cdnBaseURL),
	}
	fileStorage := storage.NewLocalStorage(uploadsRootDir)
	service := application.NewService(repos, fileStorage, cdnBaseURL)

	postHandler := handler.NewPostHandler(service)
	commentHandler := handler.NewCommentHandler(service)
	likeHandler := handler.NewLikeHandler(service)
	feedHandler := handler.NewFeedHandler(service)
	mediaHandler := handler.NewMediaHandler(service)

	return &Module{
		registerRoutes: func(r gin.IRouter, authMiddleware gin.HandlerFunc) {
			interfaces.RegisterRoutes(r, authMiddleware, postHandler, commentHandler, likeHandler, feedHandler, mediaHandler)
		},
	}
}
