package application

import "github.com/niblan/niblan/internal/modules/posts/infrastructure/repository"

// Repositories bundles every repository the service layer needs, so
// NewService takes one struct instead of four positional arguments.
type Repositories struct {
	Posts    repository.PostRepository
	Media    repository.MediaRepository
	Likes    repository.LikeRepository
	Comments repository.CommentRepository
}
