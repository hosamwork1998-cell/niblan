package application

// FeedQuery parameterizes ListFeed. ViewerAccountID may be empty for an
// anonymous viewer (only public posts are ever returned by the feed
// regardless).
type FeedQuery struct {
	ViewerAccountID string
	Limit           int
	Offset          int
}
