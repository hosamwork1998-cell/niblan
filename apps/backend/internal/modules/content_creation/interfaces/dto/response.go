package dto

import "time"

type CreationResponse struct {
	ID          string     `json:"id"`
	TypeCode    string     `json:"type_code"`
	TypeName    string     `json:"type_name"`
	Title       string     `json:"title"`
	Description *string    `json:"description"`
	Status      string     `json:"status"`
	PublishedAt *time.Time `json:"published_at"`
	CreatedAt   time.Time  `json:"created_at"`
}

type ListCreationsResponse struct {
	Creations []CreationResponse `json:"creations"`
}
