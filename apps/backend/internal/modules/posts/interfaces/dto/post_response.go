package dto

import "time"

type AuthorResponse struct {
	AccountID   string  `json:"account_id"`
	Username    string  `json:"username"`
	DisplayName string  `json:"display_name"`
	AvatarURL   *string `json:"avatar_url"`
}

type MediaResponse struct {
	ID       string  `json:"id"`
	Type     string  `json:"type"`
	URL      string  `json:"url"`
	Position int     `json:"position"`
	Caption  *string `json:"caption"`
	MimeType string  `json:"mime_type"`
}

type QuoteResponse struct {
	ID          string  `json:"id"`
	QuoteText   string  `json:"quote_text"`
	Attribution *string `json:"attribution"`
	Position    int     `json:"position"`
}

type PostResponse struct {
	ID            string          `json:"id"`
	Title         *string         `json:"title"`
	Body          *string         `json:"body"`
	Visibility    string          `json:"visibility"`
	Status        string          `json:"status"`
	LikeCount     int             `json:"like_count"`
	CommentCount  int             `json:"comment_count"`
	LikedByViewer bool            `json:"liked_by_viewer"`
	PublishedAt   *time.Time      `json:"published_at"`
	CreatedAt     time.Time       `json:"created_at"`
	Author        *AuthorResponse `json:"author"`
	Media         []MediaResponse `json:"media"`
	Quotes        []QuoteResponse `json:"quotes"`
}
