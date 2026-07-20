package dto

import "time"

// ProfileResponse is the exact JSON shape returned by GET /api/v1/users/me,
// PATCH /api/v1/users/me, POST /api/v1/users/me/avatar and
// POST /api/v1/users/me/cover. The frontend's UserProfile type
// (auth.service.ts) must mirror this.
type ProfileResponse struct {
	ID              string     `json:"id"`
	Username        string     `json:"username"`
	DisplayName     string     `json:"display_name"`
	Email           string     `json:"email"`
	Bio             *string    `json:"bio"`
	AvatarURL       *string    `json:"avatar_url"`
	CoverURL        *string    `json:"cover_url"`
	CountryCode     *string    `json:"country_code"`
	Locale          string     `json:"locale"`
	Timezone        string     `json:"timezone"`
	Gender          string     `json:"gender"`
	BirthDate       *string    `json:"birth_date"`
	IsProfilePublic bool       `json:"is_profile_public"`
	CreatedAt       time.Time  `json:"created_at"`
	LastLoginAt     *time.Time `json:"last_login_at"`
}
