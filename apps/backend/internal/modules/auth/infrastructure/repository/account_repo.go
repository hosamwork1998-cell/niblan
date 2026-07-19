package repository

import (
	"context"
	"database/sql"
	"errors"

	"github.com/niblan/niblan/internal/modules/auth/domain"
)

type PostgresAccountRepository struct {
	db *sql.DB
}

func NewPostgresAccountRepository(db *sql.DB) *PostgresAccountRepository {
	return &PostgresAccountRepository{db: db}
}

func (r *PostgresAccountRepository) Create(ctx context.Context, acc *domain.Account) error {
	const query = `
		INSERT INTO auth.accounts (email, password_hash, status)
		VALUES ($1, $2, $3)
		RETURNING id, created_at, updated_at`

	return r.db.QueryRowContext(ctx, query, acc.Email, acc.PasswordHash, acc.Status).
		Scan(&acc.ID, &acc.CreatedAt, &acc.UpdatedAt)
}

func (r *PostgresAccountRepository) FindByEmail(ctx context.Context, email string) (*domain.Account, error) {
	const query = `
		SELECT id, email, phone, password_hash, status, email_verified_at,
		       mfa_enabled, failed_login_attempts, locked_until, last_login_at,
		       created_at, updated_at
		FROM auth.accounts
		WHERE email = $1 AND deleted_at IS NULL`

	return scanAccount(r.db.QueryRowContext(ctx, query, email))
}

func (r *PostgresAccountRepository) FindByID(ctx context.Context, id string) (*domain.Account, error) {
	const query = `
		SELECT id, email, phone, password_hash, status, email_verified_at,
		       mfa_enabled, failed_login_attempts, locked_until, last_login_at,
		       created_at, updated_at
		FROM auth.accounts
		WHERE id = $1 AND deleted_at IS NULL`

	return scanAccount(r.db.QueryRowContext(ctx, query, id))
}

func (r *PostgresAccountRepository) UpdateLastLogin(ctx context.Context, id string) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE auth.accounts
		SET last_login_at = now(), failed_login_attempts = 0
		WHERE id = $1`, id)
	return err
}

func (r *PostgresAccountRepository) UpdatePasswordHash(ctx context.Context, id, newHash string) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE auth.accounts SET password_hash = $1 WHERE id = $2`, newHash, id)
	return err
}

func scanAccount(row *sql.Row) (*domain.Account, error) {
	var acc domain.Account
	var email, phone sql.NullString
	var emailVerifiedAt, lockedUntil, lastLoginAt sql.NullTime

	err := row.Scan(
		&acc.ID, &email, &phone, &acc.PasswordHash, &acc.Status, &emailVerifiedAt,
		&acc.MFAEnabled, &acc.FailedLoginAttempts, &lockedUntil, &lastLoginAt,
		&acc.CreatedAt, &acc.UpdatedAt,
	)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, domain.ErrAccountNotFound
		}
		return nil, err
	}

	if email.Valid {
		acc.Email = &email.String
	}
	if phone.Valid {
		acc.Phone = &phone.String
	}
	if emailVerifiedAt.Valid {
		acc.EmailVerifiedAt = &emailVerifiedAt.Time
	}
	if lockedUntil.Valid {
		acc.LockedUntil = &lockedUntil.Time
	}
	if lastLoginAt.Valid {
		acc.LastLoginAt = &lastLoginAt.Time
	}
	return &acc, nil
}
