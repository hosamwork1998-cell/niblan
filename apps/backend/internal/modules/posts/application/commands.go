package application

// MediaInput describes one attachment (image/gif/audio/video) to attach
// to a new post. FileID must already exist in shared.files — upload the
// file first (reusing the same upload endpoint pattern as avatar/cover),
// then pass its id here.
type MediaInput struct {
	FileID   string
	Type     string // "image" | "gif" | "audio" | "video"
	Position int
	Caption  *string
}

type QuoteInput struct {
	QuoteText   string
	Attribution *string
	Position    int
}

type CreatePostCommand struct {
	AccountID  string
	Title      *string
	Body       *string
	Visibility string // "public" | "followers" | "private" — defaults to "public" if empty
	Media      []MediaInput
	Quotes     []QuoteInput
}

type CreateCommentCommand struct {
	PostID          string
	AccountID       string
	ParentCommentID *string
	Body            string
}
