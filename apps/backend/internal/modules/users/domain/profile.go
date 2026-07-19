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
