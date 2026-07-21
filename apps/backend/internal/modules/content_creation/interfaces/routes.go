package interfaces

import (
	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/content_creation/interfaces/handler"
)

// RegisterRoutes wires this module's endpoints onto r. authMiddleware is
// auth's Module.AuthMiddleware — passed in rather than imported so this
// module doesn't need to know anything about JWTs.
func RegisterRoutes(r gin.IRouter, authMiddleware gin.HandlerFunc, creationHandler *handler.CreationHandler) {
	group := r.Group("/api/v1/creations")
	group.Use(authMiddleware)
	{
		group.GET("/mine", creationHandler.ListMine)
		group.POST("", creationHandler.Create)
	}
}
