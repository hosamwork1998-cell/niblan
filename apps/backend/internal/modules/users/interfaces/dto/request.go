package dto

// UpdateProfileRequest mirrors domain.ProfileUpdate: every field is a
// pointer so the client only needs to send what it's actually changing.
// omitempty means an absent field in the JSON body stays nil (unchanged);
// an explicit null also decodes to nil, same effect.
type UpdateProfileRequest struct {
	Username        *string `json:"username,omitempty" binding:"omitempty,min=3,max=30"`
	DisplayName     *string `json:"display_name,omitempty" binding:"omitempty,max=80"`
	Bio             *string `json:"bio,omitempty" binding:"omitempty,max=500"`
	CountryCode     *string `json:"country_code,omitempty" binding:"omitempty,len=2"`
	Locale          *string `json:"locale,omitempty"`
	Timezone        *string `json:"timezone,omitempty"`
	Gender          *string `json:"gender,omitempty" binding:"omitempty,oneof=male female unspecified"`
	BirthDate       *string `json:"birth_date,omitempty"` // "YYYY-MM-DD"
	IsProfilePublic *bool   `json:"is_profile_public,omitempty"`
}
