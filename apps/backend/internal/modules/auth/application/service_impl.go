package application

import (
	"context"
	"database/sql"
	"errors"
	"time"

	"github.com/niblan/niblan/internal/modules/auth/domain"
	"github.com/niblan/niblan/internal/modules/auth/infrastructure/hasher"
	authjwt "github.com/niblan/niblan/internal/modules/auth/infrastructure/jwt"
	"github.com/niblan/niblan/internal/modules/auth/infrastructure/repository"
)

type serviceImpl struct {
	db       *sql.DB // used directly only for the reset-token table (no dedicated repo for it yet)
	accounts repository.AccountRepository
	hasher   *hasher.Hasher
	signer   *authjwt.Signer
	profiles ProfileCreator
}

func NewService(
	db *sql.DB,
	accounts repository.AccountRepository,
	h *hasher.Hasher,
	signer *authjwt.Signer,
	profiles ProfileCreator,
) Service {
	return &serviceImpl{
		db:       db,
		accounts: accounts,
		hasher:   h,
		signer:   signer,
		profiles: profiles,
	}
}

func (s *serviceImpl) Register(ctx context.Context, cmd RegisterCommand) (*AuthResult, error) {
	if _, err := s.accounts.FindByEmail(ctx, cmd.Email); err == nil {
		return nil, domain.ErrEmailAlreadyExists
	} else if !errors.Is(err, domain.ErrAccountNotFound) {
		return nil, err
	}

	hash, err := s.hasher.Hash(cmd.Password)
	if err != nil {
		return nil, err
	}

	acc := &domain.Account{
		Email:        &cmd.Email,
		PasswordHash: hash,
		Status:       domain.AccountStatusActive,
	}
	if err := s.accounts.Create(ctx, acc); err != nil {
		return nil, err
	}

	if err := s.profiles.CreateProfile(ctx, acc.ID, cmd.Username, cmd.DisplayName); err != nil {
		return nil, err
	}

	token, err := s.signer.Sign(acc.ID, cmd.Email)
	if err != nil {
		return nil, err
	}
	return &AuthResult{AccountID: acc.ID, Token: token}, nil
}

func (s *serviceImpl) Login(ctx context.Context, cmd LoginCommand) (*AuthResult, error) {
	acc, err := s.accounts.FindByEmail(ctx, cmd.Email)
	if err != nil {
		// Same error whether the email doesn't exist or the password is
		// wrong — don't leak which one it was.
		return nil, domain.ErrInvalidCredentials
	}
	if !acc.IsUsable() {
		return nil, domain.ErrAccountNotUsable
	}
	if !s.hasher.Verify(acc.PasswordHash, cmd.Password) {
		return nil, domain.ErrInvalidCredentials
	}

	_ = s.accounts.UpdateLastLogin(ctx, acc.ID)

	email := ""
	if acc.Email != nil {
		email = *acc.Email
	}
	token, err := s.signer.Sign(acc.ID, email)
	if err != nil {
		return nil, err
	}
	return &AuthResult{AccountID: acc.ID, Token: token}, nil
}

func (s *serviceImpl) RequestPasswordReset(ctx context.Context, email string) (string, error) {
	acc, err := s.accounts.FindByEmail(ctx, email)
	if err != nil {
		// Don't reveal whether the account exists — return no token,
		// handler responds with a generic "if it exists" message.
		return "", nil
	}

	token := generateRandomToken()
	tokenHash := hashToken(token)
	_, err = s.db.ExecContext(ctx, `
		INSERT INTO auth.password_reset_tokens (account_id, token_hash, expires_at)
		VALUES ($1, $2, $3)`,
		acc.ID, tokenHash, time.Now().Add(15*time.Minute))
	if err != nil {
		return "", err
	}
	return token, nil
}

func (s *serviceImpl) ConfirmPasswordReset(ctx context.Context, token, newPassword string) error {
	tokenHash := hashToken(token)

	var accountID string
	var expiresAt time.Time
	var usedAt sql.NullTime
	err := s.db.QueryRowContext(ctx, `
		SELECT account_id, expires_at, used_at
		FROM auth.password_reset_tokens
		WHERE token_hash = $1`, tokenHash,
	).Scan(&accountID, &expiresAt, &usedAt)
	if err != nil {
		return domain.ErrInvalidResetToken
	}
	if usedAt.Valid || time.Now().After(expiresAt) {
		return domain.ErrInvalidResetToken
	}

	hash, err := s.hasher.Hash(newPassword)
	if err != nil {
		return err
	}
	if err := s.accounts.UpdatePasswordHash(ctx, accountID, hash); err != nil {
		return err
	}

	_, err = s.db.ExecContext(ctx, `
		UPDATE auth.password_reset_tokens SET used_at = now() WHERE token_hash = $1`, tokenHash)
	return err
}
