package domain

import "time"

// Like mirrors posts.post_likes — a simple (post_id, account_id) fact,
// no separate id column (composite primary key on the table).
type Like struct {
	PostID    string
	AccountID string
	CreatedAt time.Time
}
