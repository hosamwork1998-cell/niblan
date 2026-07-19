package validators

import "errors"

// ValidatePassword enforces password rules beyond the basic length check
// already covered by the request binding tags. Extend this as real
// requirements (e.g. character classes, breach-list checks) come in.
func ValidatePassword(password string) error {
	if len(password) < 8 {
		return errors.New("password must be at least 8 characters")
	}
	return nil
}
