package domain

import "time"

type Gender string

const (
	GenderMale        Gender = "male"
	GenderFemale      Gender = "female"
	GenderUnspecified Gender = "unspecified"
)

// Profile mirrors users.profiles. Email and LastLoginAt are pulled in
// from auth.accounts via a join purely for convenience when returning
// a full "who am I" view — they are not columns on this table.
// AvatarURL is resolved from shared.files (bucket/object_key), also
// not a column here.
type Profile struct {
	ID              string
	AccountID       string
	Username        string
	DisplayName     string
	Bio             *string
	AvatarFileID    *string
	AvatarURL       *string
	CoverFileID     *string
	CoverURL        *string
	CountryCode     *string
	Locale          string
	Timezone        string
	Gender          Gender
	BirthDate       *time.Time
	IsProfilePublic bool
	CreatedAt       time.Time
	UpdatedAt       time.Time

	Email       *string
	LastLoginAt *time.Time
}

// ProfileUpdate carries a partial update for PATCH /users/me. A nil field
// means "leave unchanged" — this is why every field is a pointer, even
// ones that are non-optional on Profile itself. To clear Bio, send an
// empty string (a non-nil pointer to ""), not nil.
type ProfileUpdate struct {
	Username        *string
	DisplayName     *string
	Bio             *string
	CountryCode     *string
	Locale          *string
	Timezone        *string
	Gender          *Gender
	BirthDate       *time.Time
	IsProfilePublic *bool
}
