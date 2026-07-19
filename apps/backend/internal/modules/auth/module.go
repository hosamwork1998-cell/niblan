package auth

import (
	"database/sql"
	"time"

	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/auth/application"
	"github.com/niblan/niblan/internal/modules/auth/infrastructure/hasher"
	authjwt "github.com/niblan/niblan/internal/modules/auth/infrastructure/jwt"
	"github.com/niblan/niblan/internal/modules/auth/infrastructure/repository"
	"github.com/niblan/niblan/internal/modules/auth/interfaces"
	"github.com/niblan/niblan/internal/modules/auth/interfaces/handler"
)

// Module bundles everything bootstrap/main needs from the auth package:
// the routes to mount and the middleware other modules use to protect
// their own endpoints.
type Module struct {
	Verifier   *authjwt.Verifier
	AuthMiddleware gin.HandlerFunc
	registerRoutes func(r gin.IRouter)
}

// MountRoutes registers this module's endpoints on r. Call it once
// from bootstrap after all modules are built.
func (m *Module) MountRoutes(r gin.IRouter) {
	m.registerRoutes(r)
}

// New wires up the auth module. jwtSecret should come from config/env
// (JWT_SECRET), never hardcoded. profileCreator is the users module's
// implementation of application.ProfileCreator — pass it in once the
// users module exists (next step); until then you can pass a no-op
// implementation to compile this module standalone.
func New(db *sql.DB, jwtSecret string, profileCreator application.ProfileCreator) *Module {
	accountRepo := repository.NewPostgresAccountRepository(db)
	h := hasher.New()
	signer := authjwt.NewSigner(jwtSecret, 24*time.Hour)
	verifier := authjwt.NewVerifier(jwtSecret)

	service := application.NewService(db, accountRepo, h, signer, profileCreator)

	authHandler := handler.NewAuthHandler(service)
	passwordHandler := handler.NewPasswordHandler(service)

	return &Module{
		Verifier:       verifier,
		AuthMiddleware: interfaces.RequireAuth(verifier),
		registerRoutes: func(r gin.IRouter) {
			interfaces.RegisterRoutes(r, authHandler, passwordHandler)
		},
	}
}
