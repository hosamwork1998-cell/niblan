package domain

import "time"

type Visibility string

const (
	VisibilityPublic    Visibility = "public"
	VisibilityFollowers Visibility = "followers"
	VisibilityPrivate   Visibility = "private"
)

type Status string

const (
	StatusDraft     Status = "draft"
	StatusPublished Status = "published"
	StatusArchived  Status = "archived"
)

// Post mirrors posts.posts.
type Post struct {
	ID            string
	AccountID     string
	Title         *string
	Body          *string
	Visibility    Visibility
	Status        Status
	LikeCount     int
	CommentCount  int
	PublishedAt   *time.Time
	CreatedAt     time.Time
	UpdatedAt     time.Time

	// Populated by the repository when loading a full post (not columns
	// on posts.posts itself).
	Media  []Media
	Quotes []Quote
	Author *Author

	// Whether the current viewer (if authenticated) has liked this post.
	// Only populated where relevant (e.g. list/feed queries), left false otherwise.
	LikedByViewer bool
}

// Author is a small denormalized snapshot joined in from
// users.profiles/auth.accounts for display purposes.
type Author struct {
	AccountID   string
	Username    string
	DisplayName string
	AvatarURL   *string
}
