package domain

import "time"

// Status mirrors the content_creation_status enum.
type Status string

const (
	StatusDraft      Status = "draft"
	StatusProcessing Status = "processing"
	StatusModeration Status = "moderation"
	StatusPublished  Status = "published"
	StatusUpdated    Status = "updated"
	StatusArchived   Status = "archived"
)

// Creation mirrors a content_creation.creations row, joined with its
// type (content_creation.types) for display purposes. This is the
// generic "post" backing the profile's منشورات tab — NOT books or
// articles, which have their own independent schemas.
type Creation struct {
	ID              string
	AccountID       string
	TypeCode        string
	TypeDisplayName string
	Title           string
	Description     *string
	Status          Status
	PublishedAt     *time.Time
	CreatedAt       time.Time
	UpdatedAt       time.Time
}
