package interfaces

import (
	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/users/interfaces/handler"
)

// RegisterRoutes wires the users module's endpoints onto r. authMiddleware
// is auth's Module.AuthMiddleware — passed in rather than imported so this
// module doesn't need to know anything about JWTs.
func RegisterRoutes(r gin.IRouter, authMiddleware gin.HandlerFunc, profileHandler *handler.ProfileHandler) {
	group := r.Group("/api/v1/users")
	group.Use(authMiddleware)
	{
		group.GET("/me", profileHandler.Me)
		group.PATCH("/me", profileHandler.UpdateProfile)
		group.POST("/me/avatar", profileHandler.UploadAvatar)
		group.POST("/me/cover", profileHandler.UploadCover)
	}
}
