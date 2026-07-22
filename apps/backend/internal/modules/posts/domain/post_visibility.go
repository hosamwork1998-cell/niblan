package domain

// ValidVisibility reports whether s is one of the recognized
// posts.posts.visibility enum values.
func ValidVisibility(s string) bool {
	switch Visibility(s) {
	case VisibilityPublic, VisibilityFollowers, VisibilityPrivate:
		return true
	default:
		return false
	}
}

// CanView reports whether an authenticated account (or an anonymous
// viewer, if viewerAccountID is empty) is allowed to see a post with
// the given visibility, authored by authorAccountID.
//
// NOTE: "followers" visibility currently only allows the author
// themself through — proper follower-list checking depends on
// users.follows, which this module doesn't query yet. Tighten this
// once that's wired in; for now it fails closed (safe default) rather
// than showing followers-only posts to everyone.
func CanView(visibility Visibility, authorAccountID, viewerAccountID string) bool {
	if authorAccountID == viewerAccountID && viewerAccountID != "" {
		return true
	}
	switch visibility {
	case VisibilityPublic:
		return true
	case VisibilityFollowers, VisibilityPrivate:
		return false
	default:
		return false
	}
}
