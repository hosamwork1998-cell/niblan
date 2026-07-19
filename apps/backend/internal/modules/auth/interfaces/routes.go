package interfaces

import (
	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/auth/interfaces/handler"
)

// RegisterRoutes wires the auth module's HTTP endpoints onto r.
// Call this once from bootstrap/main with the handlers built in the
// module's wiring function (see README.md in this bundle).
func RegisterRoutes(r gin.IRouter, authHandler *handler.AuthHandler, passwordHandler *handler.PasswordHandler) {
	group := r.Group("/api/v1/auth")
	{
		group.POST("/register", authHandler.Register)
		group.POST("/login", authHandler.Login)
		group.POST("/reset/request", passwordHandler.RequestReset)
		group.POST("/reset/confirm", passwordHandler.ConfirmReset)
	}
}
