package domain

import "time"

// Quote mirrors posts.post_quotes — a structured quote block (اقتباس)
// attached to a post, distinct from plain body text.
type Quote struct {
	ID          string
	PostID      string
	QuoteText   string
	Attribution *string
	Position    int
	CreatedAt   time.Time
}
