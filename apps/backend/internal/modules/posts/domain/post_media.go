package domain

import "time"

type MediaType string

const (
	MediaImage MediaType = "image"
	MediaGIF   MediaType = "gif"
	MediaAudio MediaType = "audio"
	MediaVideo MediaType = "video"
)

// Media mirrors posts.post_media, joined with shared.files for the
// resolved URL.
type Media struct {
	ID        string
	PostID    string
	FileID    string
	Type      MediaType
	Position  int
	Caption   *string
	URL       string // resolved from shared.files (bucket/object_key), not a column
	MimeType  string
	CreatedAt time.Time
}
