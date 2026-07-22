package repository

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"strings"

	"github.com/niblan/niblan/internal/modules/posts/domain"
)

type PostgresCommentRepository struct {
	db         *sql.DB
	cdnBaseURL string
}

func NewPostgresCommentRepository(db *sql.DB, cdnBaseURL string) *PostgresCommentRepository {
	return &PostgresCommentRepository{db: db, cdnBaseURL: cdnBaseURL}
}

func (r *PostgresCommentRepository) Create(ctx context.Context, comment *domain.Comment) error {
	const query = `
		INSERT INTO posts.post_comments (post_id, account_id, parent_comment_id, body)
		VALUES ($1, $2, $3, $4)
		RETURNING id, created_at, updated_at`
	return r.db.QueryRowContext(ctx, query,
		comment.PostID, comment.AccountID, comment.ParentCommentID, comment.Body,
	).Scan(&comment.ID, &comment.CreatedAt, &comment.UpdatedAt)
}

func (r *PostgresCommentRepository) ListByPost(ctx context.Context, postID string) ([]domain.Comment, error) {
	const query = `
		SELECT c.id, c.post_id, c.account_id, c.parent_comment_id, c.body, c.created_at, c.updated_at,
		       up.username, up.display_name, f.bucket, f.object_key
		FROM posts.post_comments c
		JOIN users.profiles up ON up.account_id = c.account_id
		LEFT JOIN shared.files f ON f.id = up.avatar_file_id
		WHERE c.post_id = $1 AND c.deleted_at IS NULL
		ORDER BY c.created_at ASC`

	rows, err := r.db.QueryContext(ctx, query, postID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	comments := make([]domain.Comment, 0)
	for rows.Next() {
		var c domain.Comment
		var parentID sql.NullString
		var author domain.Author
		var bucket, objectKey sql.NullString

		if err := rows.Scan(
			&c.ID, &c.PostID, &c.AccountID, &parentID, &c.Body, &c.CreatedAt, &c.UpdatedAt,
			&author.Username, &author.DisplayName, &bucket, &objectKey,
		); err != nil {
			return nil, err
		}

		if parentID.Valid {
			c.ParentCommentID = &parentID.String
		}
		if bucket.Valid && objectKey.Valid && r.cdnBaseURL != "" {
			url := fmt.Sprintf("%s/%s/%s", strings.TrimRight(r.cdnBaseURL, "/"), bucket.String, objectKey.String)
			author.AvatarURL = &url
		}
		author.AccountID = c.AccountID
		c.Author = &author

		comments = append(comments, c)
	}

	return comments, rows.Err()
}

func (r *PostgresCommentRepository) Delete(ctx context.Context, id, accountID string) error {
	res, err := r.db.ExecContext(ctx, `
		UPDATE posts.post_comments SET deleted_at = now(), updated_at = now()
		WHERE id = $1 AND account_id = $2 AND deleted_at IS NULL`, id, accountID)
	if err != nil {
		return err
	}
	n, err := res.RowsAffected()
	if err != nil {
		return err
	}
	if n == 0 {
		return errors.New("comment not found or not owned by this account")
	}
	return nil
}
