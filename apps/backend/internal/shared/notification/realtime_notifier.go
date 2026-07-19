package notification

import (
	"context"
	"errors"
	"sync"
	"time"
)

// NotificationType represents the type of notification
type NotificationType string

const (
	TypeAchievementUnlocked NotificationType = "achievement_unlocked"
	TypeBadgeEarned         NotificationType = "badge_earned"
	TypeFollowerAdded       NotificationType = "follower_added"
	TypeCommentAdded        NotificationType = "comment_added"
	TypePostLiked           NotificationType = "post_liked"
	TypeContentPublished    NotificationType = "content_published"
	TypeMessageReceived     NotificationType = "message_received"
	TypeSystemAnnouncement  NotificationType = "system_announcement"
)

// Notification represents a real-time notification
type Notification struct {
	ID        string                 `json:"id"`
	UserID    string                 `json:"user_id"`
	Type      NotificationType       `json:"type"`
	Title     string                 `json:"title"`
	Message   string                 `json:"message"`
	Data      map[string]interface{} `json:"data,omitempty"`
	Read      bool                   `json:"read"`
	CreatedAt time.Time              `json:"created_at"`
}

// RealtimeNotifier handles real-time notifications
type RealtimeNotifier interface {
	// Notify sends a real-time notification to a user
	Notify(ctx context.Context, userID string, notification *Notification) error

	// NotifyMultiple sends notifications to multiple users
	NotifyMultiple(ctx context.Context, userIDs []string, notification *Notification) error

	// Subscribe subscribes a user to real-time notifications
	Subscribe(ctx context.Context, userID string) (<-chan *Notification, error)

	// Unsubscribe unsubscribes a user from real-time notifications
	Unsubscribe(ctx context.Context, userID string) error

	// IsConnected checks if a user is connected
	IsConnected(userID string) bool

	// ConnectedCount returns the number of connected users
	ConnectedCount() int
}

// NotificationEvent represents a notification event for internal use
type NotificationEvent struct {
	UserID       string
	Notification *Notification
	Timestamp    time.Time
}

// WebSocketNotifier implements RealtimeNotifier using WebSocket
type WebSocketNotifier struct {
	subscribers map[string]chan *Notification
	mu          sync.RWMutex
}

// NewWebSocketNotifier creates a new WebSocket-based notifier
func NewWebSocketNotifier() *WebSocketNotifier {
	return &WebSocketNotifier{
		subscribers: make(map[string]chan *Notification),
	}
}

// Notify sends a notification to a specific user
func (wn *WebSocketNotifier) Notify(ctx context.Context, userID string, notification *Notification) error {
	wn.mu.RLock()
	ch, exists := wn.subscribers[userID]
	wn.mu.RUnlock()

	if !exists {
		return ErrUserNotConnected
	}

	select {
	case ch <- notification:
		return nil
	case <-ctx.Done():
		return ctx.Err()
	default:
		return ErrChannelFull
	}
}

// NotifyMultiple sends notifications to multiple users
func (wn *WebSocketNotifier) NotifyMultiple(ctx context.Context, userIDs []string, notification *Notification) error {
	wn.mu.RLock()
	defer wn.mu.RUnlock()

	var errors []error
	for _, userID := range userIDs {
		if ch, exists := wn.subscribers[userID]; exists {
			select {
			case ch <- notification:
			case <-ctx.Done():
				errors = append(errors, ctx.Err())
			default:
				errors = append(errors, ErrChannelFull)
			}
		}
	}

	if len(errors) > 0 {
		return errors[0] // Return first error
	}
	return nil
}

// Subscribe subscribes a user to receive notifications
func (wn *WebSocketNotifier) Subscribe(ctx context.Context, userID string) (<-chan *Notification, error) {
	wn.mu.Lock()
	defer wn.mu.Unlock()

	if _, exists := wn.subscribers[userID]; exists {
		return nil, ErrAlreadySubscribed
	}

	ch := make(chan *Notification, 256)
	wn.subscribers[userID] = ch
	return ch, nil
}

// Unsubscribe unsubscribes a user from notifications
func (wn *WebSocketNotifier) Unsubscribe(ctx context.Context, userID string) error {
	wn.mu.Lock()
	defer wn.mu.Unlock()

	if ch, exists := wn.subscribers[userID]; exists {
		close(ch)
		delete(wn.subscribers, userID)
	}
	return nil
}

// IsConnected checks if a user is connected
func (wn *WebSocketNotifier) IsConnected(userID string) bool {
	wn.mu.RLock()
	defer wn.mu.RUnlock()
	_, exists := wn.subscribers[userID]
	return exists
}

// ConnectedCount returns the number of connected users
func (wn *WebSocketNotifier) ConnectedCount() int {
	wn.mu.RLock()
	defer wn.mu.RUnlock()
	return len(wn.subscribers)
}

// Errors
var (
	ErrUserNotConnected  = errors.New("user not connected")
	ErrChannelFull       = errors.New("notification channel is full")
	ErrAlreadySubscribed = errors.New("user already subscribed")
)
