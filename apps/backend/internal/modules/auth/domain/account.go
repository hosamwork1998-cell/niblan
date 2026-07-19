package domain

import "time"

// AccountStatus mirrors the auth_account_status enum in the database.
type AccountStatus string

const (
	AccountStatusPendingVerification AccountStatus = "pending_verification"
	AccountStatusActive              AccountStatus = "active"
	AccountStatusSuspended           AccountStatus = "suspended"
	AccountStatusBanned              AccountStatus = "banned"
	AccountStatusDeactivated         AccountStatus = "deactivated"
)

// Account mirrors the auth.accounts table. It holds credentials only —
// display information (name, bio, avatar...) lives in users.profiles
// and is owned by the users module.
type Account struct {
	ID                  string
	Email               *string
	Phone               *string
	PasswordHash        string
	Status              AccountStatus
	EmailVerifiedAt     *time.Time
	PhoneVerifiedAt     *time.Time
	MFAEnabled          bool
	FailedLoginAttempts int16
	LockedUntil         *time.Time
	LastLoginAt         *time.Time
	CreatedAt           time.Time
	UpdatedAt           time.Time
	DeletedAt           *time.Time
}

// IsUsable reports whether the account is allowed to authenticate.
func (a *Account) IsUsable() bool {
	return a.Status != AccountStatusSuspended &&
		a.Status != AccountStatusBanned &&
		a.Status != AccountStatusDeactivated &&
		a.DeletedAt == nil
}
