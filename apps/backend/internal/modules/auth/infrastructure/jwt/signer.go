package jwt

import (
	"time"

	jwtlib "github.com/golang-jwt/jwt/v5"
)

// Signer issues stateless JWTs. There is no DB-backed session tracking
// yet (auth.sessions exists in the schema for that, for a future pass
// with refresh tokens) — for now a token is valid until it expires.
type Signer struct {
	secret []byte
	ttl    time.Duration
}

func NewSigner(secret string, ttl time.Duration) *Signer {
	return &Signer{secret: []byte(secret), ttl: ttl}
}

func (s *Signer) Sign(accountID, email string) (string, error) {
	claims := jwtlib.MapClaims{
		"sub":   accountID,
		"email": email,
		"iat":   time.Now().Unix(),
		"exp":   time.Now().Add(s.ttl).Unix(),
	}
	token := jwtlib.NewWithClaims(jwtlib.SigningMethodHS256, claims)
	return token.SignedString(s.secret)
}
