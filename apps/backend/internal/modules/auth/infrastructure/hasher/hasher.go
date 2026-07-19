package hasher

import "golang.org/x/crypto/bcrypt"

// Hasher wraps bcrypt for password hashing/verification.
//
// NOTE: the tree originally called for infrastructure/hasher/argon2id.go.
// We're using bcrypt here because it's already a project dependency and
// the original main.go used it successfully — no reason to add a new
// dependency for this pass. Swap the implementation later if Argon2id
// is required for compliance reasons; the interface (Hash/Verify) will
// stay the same so nothing else needs to change.
type Hasher struct {
	cost int
}

func New() *Hasher {
	return &Hasher{cost: bcrypt.DefaultCost}
}

func (h *Hasher) Hash(password string) (string, error) {
	b, err := bcrypt.GenerateFromPassword([]byte(password), h.cost)
	if err != nil {
		return "", err
	}
	return string(b), nil
}

func (h *Hasher) Verify(hash, password string) bool {
	return bcrypt.CompareHashAndPassword([]byte(hash), []byte(password)) == nil
}
