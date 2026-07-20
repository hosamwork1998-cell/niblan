package repository

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"strings"

	pq "github.com/lib/pq"

	"github.com/niblan/niblan/internal/modules/users/domain"
)

type PostgresProfileRepository struct {
	db         *sql.DB
	cdnBaseURL string
}

// NewPostgresProfileRepository builds the repository. cdnBaseURL turns a
// shared.files row (bucket, object_key) into a servable URL — pass your
// real object storage / CDN base (env var). Until file upload existed,
// avatar_file_id/cover_file_id were always null for every profile.
func NewPostgresProfileRepository(db *sql.DB, cdnBaseURL string) *PostgresProfileRepository {
	return &PostgresProfileRepository{db: db, cdnBaseURL: cdnBaseURL}
}

func (r *PostgresProfileRepository) Create(ctx context.Context, accountID, username, displayName string) error {
	_, err := r.db.ExecContext(ctx, `
		INSERT INTO users.profiles (account_id, username, display_name)
		VALUES ($1, $2, $3)`, accountID, username, displayName)
	if err != nil {
		if pqErr, ok := err.(*pq.Error); ok && pqErr.Code.Name() == "unique_violation" {
			return domain.ErrUsernameTaken
		}
		return err
	}
	return nil
}

func (r *PostgresProfileRepository) FindByAccountID(ctx context.Context, accountID string) (*domain.Profile, error) {
	const query = `
		SELECT
			p.id, p.account_id, p.username, p.display_name, p.bio,
			p.avatar_file_id, p.cover_file_id, p.country_code, p.locale,
			p.timezone, p.gender, p.birth_date, p.is_profile_public,
			p.created_at, p.updated_at,
			a.email, a.last_login_at,
			fa.bucket, fa.object_key,
			fc.bucket, fc.object_key
		FROM users.profiles p
		JOIN auth.accounts a ON a.id = p.account_id
		LEFT JOIN shared.files fa ON fa.id = p.avatar_file_id
		LEFT JOIN shared.files fc ON fc.id = p.cover_file_id
		WHERE p.account_id = $1 AND p.deleted_at IS NULL`

	row := r.db.QueryRowContext(ctx, query, accountID)

	var p domain.Profile
	var bio, avatarFileID, coverFileID, countryCode sql.NullString
	var birthDate sql.NullTime
	var email sql.NullString
	var lastLoginAt sql.NullTime
	var avatarBucket, avatarObjectKey sql.NullString
	var coverBucket, coverObjectKey sql.NullString

	err := row.Scan(
		&p.ID, &p.AccountID, &p.Username, &p.DisplayName, &bio,
		&avatarFileID, &coverFileID, &countryCode, &p.Locale,
		&p.Timezone, &p.Gender, &birthDate, &p.IsProfilePublic,
		&p.CreatedAt, &p.UpdatedAt,
		&email, &lastLoginAt,
		&avatarBucket, &avatarObjectKey,
		&coverBucket, &coverObjectKey,
	)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, domain.ErrProfileNotFound
		}
		return nil, err
	}

	if bio.Valid {
		p.Bio = &bio.String
	}
	if avatarFileID.Valid {
		p.AvatarFileID = &avatarFileID.String
	}
	if coverFileID.Valid {
		p.CoverFileID = &coverFileID.String
	}
	if countryCode.Valid {
		p.CountryCode = &countryCode.String
	}
	if birthDate.Valid {
		p.BirthDate = &birthDate.Time
	}
	if email.Valid {
		p.Email = &email.String
	}
	if lastLoginAt.Valid {
		p.LastLoginAt = &lastLoginAt.Time
	}
	if avatarBucket.Valid && avatarObjectKey.Valid && r.cdnBaseURL != "" {
		url := fmt.Sprintf("%s/%s/%s", strings.TrimRight(r.cdnBaseURL, "/"), avatarBucket.String, avatarObjectKey.String)
		p.AvatarURL = &url
	}
	if coverBucket.Valid && coverObjectKey.Valid && r.cdnBaseURL != "" {
		url := fmt.Sprintf("%s/%s/%s", strings.TrimRight(r.cdnBaseURL, "/"), coverBucket.String, coverObjectKey.String)
		p.CoverURL = &url
	}

	return &p, nil
}

func (r *PostgresProfileRepository) InsertFile(ctx context.Context, bucket, objectKey, mimeType string, sizeBytes int64, checksumSHA256, uploadedBy string) (string, error) {
	var id string
	// status is shared_file_status enum: pending | ready | quarantined | failed.
	// We're not doing virus scanning yet, so the file is usable as soon as
	// it's written to disk — 'ready' is correct here, not 'active'.
	err := r.db.QueryRowContext(ctx, `
		INSERT INTO shared.files (bucket, object_key, mime_type, size_bytes, checksum_sha256, uploaded_by, status)
		VALUES ($1, $2, $3, $4, $5, $6, 'ready')
		RETURNING id`,
		bucket, objectKey, mimeType, sizeBytes, checksumSHA256, uploadedBy,
	).Scan(&id)
	return id, err
}

func (r *PostgresProfileRepository) SetAvatar(ctx context.Context, accountID, fileID string) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE users.profiles SET avatar_file_id = $1, updated_at = now()
		WHERE account_id = $2`, fileID, accountID)
	return err
}

func (r *PostgresProfileRepository) SetCover(ctx context.Context, accountID, fileID string) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE users.profiles SET cover_file_id = $1, updated_at = now()
		WHERE account_id = $2`, fileID, accountID)
	return err
}

func (r *PostgresProfileRepository) Update(ctx context.Context, accountID string, u domain.ProfileUpdate) error {
	setParts := make([]string, 0, 9)
	args := make([]interface{}, 0, 10)
	argIdx := 1

	add := func(col string, val interface{}) {
		setParts = append(setParts, fmt.Sprintf("%s = $%d", col, argIdx))
		args = append(args, val)
		argIdx++
	}

	if u.Username != nil {
		add("username", *u.Username)
	}
	if u.DisplayName != nil {
		add("display_name", *u.DisplayName)
	}
	if u.Bio != nil {
		add("bio", *u.Bio)
	}
	if u.CountryCode != nil {
		add("country_code", *u.CountryCode)
	}
	if u.Locale != nil {
		add("locale", *u.Locale)
	}
	if u.Timezone != nil {
		add("timezone", *u.Timezone)
	}
	if u.Gender != nil {
		add("gender", *u.Gender)
	}
	if u.BirthDate != nil {
		add("birth_date", *u.BirthDate)
	}
	if u.IsProfilePublic != nil {
		add("is_profile_public", *u.IsProfilePublic)
	}

	if len(setParts) == 0 {
		return nil // nothing to update
	}
	setParts = append(setParts, "updated_at = now()")

	query := fmt.Sprintf("UPDATE users.profiles SET %s WHERE account_id = $%d", strings.Join(setParts, ", "), argIdx)
	args = append(args, accountID)

	_, err := r.db.ExecContext(ctx, query, args...)
	if err != nil {
		var pqErr *pq.Error
		if errors.As(err, &pqErr) {
			switch pqErr.Code.Name() {
			case "unique_violation":
				return domain.ErrUsernameTaken
			case "foreign_key_violation":
				return domain.ErrInvalidCountryCode
			}
		}
		return err
	}
	return nil
}
