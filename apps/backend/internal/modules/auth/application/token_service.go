package application

import (
	"crypto/rand"
	"crypto/sha256"
	"encoding/hex"
)

// generateRandomToken returns a URL-safe random token to hand to the user
// (e.g. in a password reset email/response).
func generateRandomToken() string {
	b := make([]byte, 32)
	_, _ = rand.Read(b)
	return hex.EncodeToString(b)
}

// hashToken is what we actually store in auth.password_reset_tokens —
// never the raw token, so a DB leak doesn't hand out usable reset tokens.
func hashToken(token string) string {
	sum := sha256.Sum256([]byte(token))
	return hex.EncodeToString(sum[:])
}
