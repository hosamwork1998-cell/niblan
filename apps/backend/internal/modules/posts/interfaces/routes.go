package interfaces

import (
	"github.com/gin-gonic/gin"

	"github.com/niblan/niblan/internal/modules/posts/interfaces/handler"
)

// RegisterRoutes wires the posts module's endpoints onto r, all behind
// authMiddleware.
//
// NOTE: everything here requires auth for now, including the feed and
// GET /posts/:id — there's no anonymous/public browsing yet. That needs
// an "optional auth" middleware variant in the auth module (fills in
// account id if a valid token is present, but doesn't reject the request
// if it's missing) — ask for it if public browsing becomes a requirement.
func RegisterRoutes(
	r gin.IRouter,
	authMiddleware gin.HandlerFunc,
	postHandler *handler.PostHandler,
	commentHandler *handler.CommentHandler,
	likeHandler *handler.LikeHandler,
	feedHandler *handler.FeedHandler,
	mediaHandler *handler.MediaHandler,
) {
	group := r.Group("/api/v1/posts")
	group.Use(authMiddleware)
	{
		group.POST("", postHandler.Create)
		group.POST("/media", mediaHandler.Upload)
		group.GET("/feed", feedHandler.List)
		group.GET("/mine", postHandler.ListMine)
		group.GET("/:id", postHandler.Get)
		group.DELETE("/:id", postHandler.Delete)

		group.POST("/:id/like", likeHandler.Like)
		group.DELETE("/:id/like", likeHandler.Unlike)

		group.POST("/:id/comments", commentHandler.Create)
		group.GET("/:id/comments", commentHandler.List)
		group.DELETE("/:id/comments/:commentId", commentHandler.Delete)
	}
}
