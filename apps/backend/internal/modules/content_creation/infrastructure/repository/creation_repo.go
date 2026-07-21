package repository

import (
	"context"
	"database/sql"
	"errors"

	"github.com/niblan/niblan/internal/modules/content_creation/domain"
)

type PostgresCreationRepository struct {
	db *sql.DB
}

func NewPostgresCreationRepository(db *sql.DB) *PostgresCreationRepository {
	return &PostgresCreationRepository{db: db}
}

func (r *PostgresCreationRepository) ListByAccount(ctx context.Context, accountID string) ([]domain.Creation, error) {
	const query = `
		SELECT c.id, c.account_id, t.type_code, t.display_name, c.title,
		       c.description, c.status, c.published_at, c.created_at, c.updated_at
		FROM content_creation.creations c
		JOIN content_creation.types t ON t.id = c.content_type_id
		WHERE c.account_id = $1 AND c.deleted_at IS NULL
		ORDER BY c.created_at DESC`

	rows, err := r.db.QueryContext(ctx, query, accountID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	creations := make([]domain.Creation, 0)
	for rows.Next() {
		c, err := scanCreation(rows)
		if err != nil {
			return nil, err
		}
		creations = append(creations, *c)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}

	return creations, nil
}

func (r *PostgresCreationRepository) FindByID(ctx context.Context, id string) (*domain.Creation, error) {
	const query = `
		SELECT c.id, c.account_id, t.type_code, t.display_name, c.title,
		       c.description, c.status, c.published_at, c.created_at, c.updated_at
		FROM content_creation.creations c
		JOIN content_creation.types t ON t.id = c.content_type_id
		WHERE c.id = $1 AND c.deleted_at IS NULL`

	row := r.db.QueryRowContext(ctx, query, id)
	c, err := scanCreation(row)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, domain.ErrCreationNotFound
		}
		return nil, err
	}
	return c, nil
}

func (r *PostgresCreationRepository) GetTypeIDByCode(ctx context.Context, typeCode string) (string, error) {
	var id string
	err := r.db.QueryRowContext(ctx, `
		SELECT id FROM content_creation.types WHERE type_code = $1`, typeCode,
	).Scan(&id)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return "", domain.ErrContentTypeNotFound
		}
		return "", err
	}
	return id, nil
}

func (r *PostgresCreationRepository) Create(ctx context.Context, accountID, contentTypeID, title string, description *string) (*domain.Creation, error) {
	var id string
	err := r.db.QueryRowContext(ctx, `
		INSERT INTO content_creation.creations (account_id, content_type_id, title, description, status, published_at)
		VALUES ($1, $2, $3, $4, 'published', now())
		RETURNING id`,
		accountID, contentTypeID, title, description,
	).Scan(&id)
	if err != nil {
		return nil, err
	}
	return r.FindByID(ctx, id)
}

// scanner is satisfied by both *sql.Row and *sql.Rows, so ListByAccount
// and FindByID can share one scan implementation.
type scanner interface {
	Scan(dest ...interface{}) error
}

func scanCreation(s scanner) (*domain.Creation, error) {
	var c domain.Creation
	var description sql.NullString
	var publishedAt sql.NullTime

	if err := s.Scan(
		&c.ID, &c.AccountID, &c.TypeCode, &c.TypeDisplayName, &c.Title,
		&description, &c.Status, &publishedAt, &c.CreatedAt, &c.UpdatedAt,
	); err != nil {
		return nil, err
	}

	if description.Valid {
		c.Description = &description.String
	}
	if publishedAt.Valid {
		c.PublishedAt = &publishedAt.Time
	}

	return &c, nil
}
