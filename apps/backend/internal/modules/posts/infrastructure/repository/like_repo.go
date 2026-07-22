package repository

import (
	"context"
	"database/sql"
)

type PostgresLikeRepository struct {
	db *sql.DB
}

func NewPostgresLikeRepository(db *sql.DB) *PostgresLikeRepository {
	return &PostgresLikeRepository{db: db}
}

func (r *PostgresLikeRepository) Like(ctx context.Context, postID, accountID string) (bool, error) {
	res, err := r.db.ExecContext(ctx, `
		INSERT INTO posts.post_likes (post_id, account_id)
		VALUES ($1, $2)
		ON CONFLICT (post_id, account_id) DO NOTHING`, postID, accountID)
	if err != nil {
		return false, err
	}
	n, err := res.RowsAffected()
	if err != nil {
		return false, err
	}
	return n > 0, nil
}

func (r *PostgresLikeRepository) Unlike(ctx context.Context, postID, accountID string) (bool, error) {
	res, err := r.db.ExecContext(ctx, `
		DELETE FROM posts.post_likes WHERE post_id = $1 AND account_id = $2`, postID, accountID)
	if err != nil {
		return false, err
	}
	n, err := res.RowsAffected()
	if err != nil {
		return false, err
	}
	return n > 0, nil
}
