package repository

import (
	"context"
	"database/sql"
	"fmt"
	"strings"

	pq "github.com/lib/pq"

	"github.com/niblan/niblan/internal/modules/posts/domain"
)

type PostgresPostRepository struct {
	db         *sql.DB
	cdnBaseURL string
}

func NewPostgresPostRepository(db *sql.DB, cdnBaseURL string) *PostgresPostRepository {
	return &PostgresPostRepository{db: db, cdnBaseURL: cdnBaseURL}
}

func (r *PostgresPostRepository) Create(ctx context.Context, post *domain.Post) error {
	const query = `
		INSERT INTO posts.posts (account_id, title, body, visibility, status, published_at)
		VALUES ($1, $2, $3, $4, $5, $6)
		RETURNING id, created_at, updated_at`

	var publishedAt interface{}
	if post.PublishedAt != nil {
		publishedAt = *post.PublishedAt
	}

	return r.db.QueryRowContext(ctx, query,
		post.AccountID, post.Title, post.Body, post.Visibility, post.Status, publishedAt,
	).Scan(&post.ID, &post.CreatedAt, &post.UpdatedAt)
}

func (r *PostgresPostRepository) FindByID(ctx context.Context, id, viewerAccountID string) (*domain.Post, error) {
	posts, err := r.loadPosts(ctx, "p.id = $1 AND p.deleted_at IS NULL", []interface{}{id}, viewerAccountID)
	if err != nil {
		return nil, err
	}
	if len(posts) == 0 {
		return nil, domain.ErrPostNotFound
	}
	return &posts[0], nil
}

func (r *PostgresPostRepository) ListByAccount(ctx context.Context, accountID, viewerAccountID string) ([]domain.Post, error) {
	return r.loadPosts(ctx, "p.account_id = $1 AND p.deleted_at IS NULL", []interface{}{accountID}, viewerAccountID)
}

func (r *PostgresPostRepository) ListFeed(ctx context.Context, viewerAccountID string, limit, offset int) ([]domain.Post, error) {
	where := "p.status = 'published' AND p.visibility = 'public' AND p.deleted_at IS NULL"
	posts, err := r.loadPostsWithPaging(ctx, where, nil, viewerAccountID, limit, offset)
	if err != nil {
		return nil, err
	}
	return posts, nil
}

func (r *PostgresPostRepository) Delete(ctx context.Context, id, accountID string) error {
	res, err := r.db.ExecContext(ctx, `
		UPDATE posts.posts SET deleted_at = now(), updated_at = now()
		WHERE id = $1 AND account_id = $2 AND deleted_at IS NULL`, id, accountID)
	if err != nil {
		return err
	}
	n, err := res.RowsAffected()
	if err != nil {
		return err
	}
	if n == 0 {
		return domain.ErrPostNotFound
	}
	return nil
}

func (r *PostgresPostRepository) IncrementLikeCount(ctx context.Context, postID string, delta int) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE posts.posts SET like_count = GREATEST(0, like_count + $1) WHERE id = $2`, delta, postID)
	return err
}

func (r *PostgresPostRepository) IncrementCommentCount(ctx context.Context, postID string, delta int) error {
	_, err := r.db.ExecContext(ctx, `
		UPDATE posts.posts SET comment_count = GREATEST(0, comment_count + $1) WHERE id = $2`, delta, postID)
	return err
}

// loadPosts is loadPostsWithPaging without a limit/offset (used for
// single-post and "all of this account's posts" lookups).
func (r *PostgresPostRepository) loadPosts(ctx context.Context, where string, args []interface{}, viewerAccountID string) ([]domain.Post, error) {
	return r.loadPostsWithPaging(ctx, where, args, viewerAccountID, 0, 0)
}

func (r *PostgresPostRepository) loadPostsWithPaging(ctx context.Context, where string, args []interface{}, viewerAccountID string, limit, offset int) ([]domain.Post, error) {
	query := fmt.Sprintf(`
		SELECT p.id, p.account_id, p.title, p.body, p.visibility, p.status,
		       p.like_count, p.comment_count, p.published_at, p.created_at, p.updated_at,
		       up.username, up.display_name, fa.bucket, fa.object_key
		FROM posts.posts p
		JOIN users.profiles up ON up.account_id = p.account_id
		LEFT JOIN shared.files fa ON fa.id = up.avatar_file_id
		WHERE %s
		ORDER BY p.created_at DESC`, where)

	if limit > 0 {
		query += fmt.Sprintf(" LIMIT %d OFFSET %d", limit, offset)
	}

	rows, err := r.db.QueryContext(ctx, query, args...)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	posts := make([]domain.Post, 0)
	ids := make([]string, 0)
	for rows.Next() {
		var p domain.Post
		var title, body sql.NullString
		var publishedAt sql.NullTime
		var author domain.Author
		var avatarBucket, avatarObjectKey sql.NullString

		if err := rows.Scan(
			&p.ID, &p.AccountID, &title, &body, &p.Visibility, &p.Status,
			&p.LikeCount, &p.CommentCount, &publishedAt, &p.CreatedAt, &p.UpdatedAt,
			&author.Username, &author.DisplayName, &avatarBucket, &avatarObjectKey,
		); err != nil {
			return nil, err
		}

		if title.Valid {
			p.Title = &title.String
		}
		if body.Valid {
			p.Body = &body.String
		}
		if publishedAt.Valid {
			p.PublishedAt = &publishedAt.Time
		}
		if avatarBucket.Valid && avatarObjectKey.Valid && r.cdnBaseURL != "" {
			url := fmt.Sprintf("%s/%s/%s", strings.TrimRight(r.cdnBaseURL, "/"), avatarBucket.String, avatarObjectKey.String)
			author.AvatarURL = &url
		}
		author.AccountID = p.AccountID
		p.Author = &author

		posts = append(posts, p)
		ids = append(ids, p.ID)
	}
	if err := rows.Err(); err != nil {
		return nil, err
	}
	if len(posts) == 0 {
		return posts, nil
	}

	mediaByPost, err := r.loadMediaForPosts(ctx, ids)
	if err != nil {
		return nil, err
	}
	quotesByPost, err := r.loadQuotesForPosts(ctx, ids)
	if err != nil {
		return nil, err
	}
	likedSet := map[string]bool{}
	if viewerAccountID != "" {
		likedSet, err = r.loadLikedSet(ctx, ids, viewerAccountID)
		if err != nil {
			return nil, err
		}
	}

	for i := range posts {
		posts[i].Media = mediaByPost[posts[i].ID]
		posts[i].Quotes = quotesByPost[posts[i].ID]
		posts[i].LikedByViewer = likedSet[posts[i].ID]
	}

	return posts, nil
}

func (r *PostgresPostRepository) loadMediaForPosts(ctx context.Context, postIDs []string) (map[string][]domain.Media, error) {
	rows, err := r.db.QueryContext(ctx, `
		SELECT m.id, m.post_id, m.file_id, m.media_type, m.position, m.caption, m.created_at,
		       f.bucket, f.object_key, f.mime_type
		FROM posts.post_media m
		JOIN shared.files f ON f.id = m.file_id
		WHERE m.post_id = ANY($1)
		ORDER BY m.post_id, m.position`, pq.Array(postIDs))
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	result := map[string][]domain.Media{}
	for rows.Next() {
		var m domain.Media
		var caption sql.NullString
		var bucket, objectKey string
		if err := rows.Scan(&m.ID, &m.PostID, &m.FileID, &m.Type, &m.Position, &caption, &m.CreatedAt, &bucket, &objectKey, &m.MimeType); err != nil {
			return nil, err
		}
		if caption.Valid {
			m.Caption = &caption.String
		}
		if r.cdnBaseURL != "" {
			m.URL = fmt.Sprintf("%s/%s/%s", strings.TrimRight(r.cdnBaseURL, "/"), bucket, objectKey)
		}
		result[m.PostID] = append(result[m.PostID], m)
	}
	return result, rows.Err()
}

func (r *PostgresPostRepository) loadQuotesForPosts(ctx context.Context, postIDs []string) (map[string][]domain.Quote, error) {
	rows, err := r.db.QueryContext(ctx, `
		SELECT id, post_id, quote_text, attribution, position, created_at
		FROM posts.post_quotes
		WHERE post_id = ANY($1)
		ORDER BY post_id, position`, pq.Array(postIDs))
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	result := map[string][]domain.Quote{}
	for rows.Next() {
		var q domain.Quote
		var attribution sql.NullString
		if err := rows.Scan(&q.ID, &q.PostID, &q.QuoteText, &attribution, &q.Position, &q.CreatedAt); err != nil {
			return nil, err
		}
		if attribution.Valid {
			q.Attribution = &attribution.String
		}
		result[q.PostID] = append(result[q.PostID], q)
	}
	return result, rows.Err()
}

func (r *PostgresPostRepository) loadLikedSet(ctx context.Context, postIDs []string, viewerAccountID string) (map[string]bool, error) {
	rows, err := r.db.QueryContext(ctx, `
		SELECT post_id FROM posts.post_likes
		WHERE post_id = ANY($1) AND account_id = $2`, pq.Array(postIDs), viewerAccountID)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	liked := map[string]bool{}
	for rows.Next() {
		var id string
		if err := rows.Scan(&id); err != nil {
			return nil, err
		}
		liked[id] = true
	}
	return liked, rows.Err()
}

// ---- MediaRepository ----

type PostgresMediaRepository struct {
	db *sql.DB
}

func NewPostgresMediaRepository(db *sql.DB) *PostgresMediaRepository {
	return &PostgresMediaRepository{db: db}
}

func (r *PostgresMediaRepository) AttachMedia(ctx context.Context, postID string, items []domain.Media) error {
	for _, m := range items {
		if _, err := r.db.ExecContext(ctx, `
			INSERT INTO posts.post_media (post_id, file_id, media_type, position, caption)
			VALUES ($1, $2, $3, $4, $5)`,
			postID, m.FileID, m.Type, m.Position, m.Caption,
		); err != nil {
			return err
		}
	}
	return nil
}

func (r *PostgresMediaRepository) AttachQuotes(ctx context.Context, postID string, items []domain.Quote) error {
	for _, q := range items {
		if _, err := r.db.ExecContext(ctx, `
			INSERT INTO posts.post_quotes (post_id, quote_text, attribution, position)
			VALUES ($1, $2, $3, $4)`,
			postID, q.QuoteText, q.Attribution, q.Position,
		); err != nil {
			return err
		}
	}
	return nil
}

func (r *PostgresMediaRepository) UploadFile(ctx context.Context, bucket, objectKey, mimeType string, sizeBytes int64, checksumSHA256, uploadedBy string) (string, error) {
	var id string
	// status is shared_file_status enum: pending | ready | quarantined | failed.
	// No virus scanning yet, so the file is usable as soon as it's on disk.
	err := r.db.QueryRowContext(ctx, `
		INSERT INTO shared.files (bucket, object_key, mime_type, size_bytes, checksum_sha256, uploaded_by, status)
		VALUES ($1, $2, $3, $4, $5, $6, 'ready')
		RETURNING id`,
		bucket, objectKey, mimeType, sizeBytes, checksumSHA256, uploadedBy,
	).Scan(&id)
	return id, err
}

