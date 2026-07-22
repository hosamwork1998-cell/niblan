package handler

import (
	"github.com/niblan/niblan/internal/modules/posts/domain"
	"github.com/niblan/niblan/internal/modules/posts/interfaces/dto"
)

// AccountIDContextKey must match auth's interfaces.AccountIDContextKey
// and the same copy in every other module sitting behind RequireAuth.
const AccountIDContextKey = "account_id"

func toAuthorResponse(a *domain.Author) *dto.AuthorResponse {
	if a == nil {
		return nil
	}
	return &dto.AuthorResponse{
		AccountID:   a.AccountID,
		Username:    a.Username,
		DisplayName: a.DisplayName,
		AvatarURL:   a.AvatarURL,
	}
}

func toPostResponse(p *domain.Post) dto.PostResponse {
	media := make([]dto.MediaResponse, 0, len(p.Media))
	for _, m := range p.Media {
		media = append(media, dto.MediaResponse{
			ID:       m.ID,
			Type:     string(m.Type),
			URL:      m.URL,
			Position: m.Position,
			Caption:  m.Caption,
			MimeType: m.MimeType,
		})
	}

	quotes := make([]dto.QuoteResponse, 0, len(p.Quotes))
	for _, q := range p.Quotes {
		quotes = append(quotes, dto.QuoteResponse{
			ID:          q.ID,
			QuoteText:   q.QuoteText,
			Attribution: q.Attribution,
			Position:    q.Position,
		})
	}

	return dto.PostResponse{
		ID:            p.ID,
		Title:         p.Title,
		Body:          p.Body,
		Visibility:    string(p.Visibility),
		Status:        string(p.Status),
		LikeCount:     p.LikeCount,
		CommentCount:  p.CommentCount,
		LikedByViewer: p.LikedByViewer,
		PublishedAt:   p.PublishedAt,
		CreatedAt:     p.CreatedAt,
		Author:        toAuthorResponse(p.Author),
		Media:         media,
		Quotes:        quotes,
	}
}

func toCommentResponse(c *domain.Comment) dto.CommentResponse {
	return dto.CommentResponse{
		ID:              c.ID,
		PostID:          c.PostID,
		ParentCommentID: c.ParentCommentID,
		Body:            c.Body,
		CreatedAt:       c.CreatedAt,
		Author:          toAuthorResponse(c.Author),
	}
}
