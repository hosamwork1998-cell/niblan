package undo

import (
	"context"
)

// Command represents an operation that can be undone/redone
type Command interface {
	Execute(ctx context.Context) error
	Undo(ctx context.Context) error
	Redo(ctx context.Context) error
	Description() string
}

// UndoRedoService provides undo/redo functionality
type UndoRedoService interface {
	ExecuteCommand(ctx context.Context, cmd Command) error
	Undo(ctx context.Context) error
	Redo(ctx context.Context) error
	CanUndo(ctx context.Context) bool
	CanRedo(ctx context.Context) bool
	GetUndoHistory(ctx context.Context) []string
	GetRedoHistory(ctx context.Context) []string
	ClearHistory(ctx context.Context) error
}

// History maintains command history
type History struct {
	UndoStack []Command
	RedoStack []Command
	MaxSize   int
}

// NewHistory creates a new history tracker
func NewHistory(maxSize int) *History {
	return &History{
		UndoStack: make([]Command, 0),
		RedoStack: make([]Command, 0),
		MaxSize:   maxSize,
	}
}

func (h *History) Push(cmd Command) {
	if len(h.UndoStack) >= h.MaxSize {
		// Remove oldest command
		h.UndoStack = h.UndoStack[1:]
	}
	h.UndoStack = append(h.UndoStack, cmd)
	// Clear redo stack when new command is executed
	h.RedoStack = make([]Command, 0)
}

func (h *History) PopUndo() Command {
	if len(h.UndoStack) == 0 {
		return nil
	}
	cmd := h.UndoStack[len(h.UndoStack)-1]
	h.UndoStack = h.UndoStack[:len(h.UndoStack)-1]
	return cmd
}

func (h *History) PopRedo() Command {
	if len(h.RedoStack) == 0 {
		return nil
	}
	cmd := h.RedoStack[len(h.RedoStack)-1]
	h.RedoStack = h.RedoStack[:len(h.RedoStack)-1]
	return cmd
}

func (h *History) CanUndo() bool {
	return len(h.UndoStack) > 0
}

func (h *History) CanRedo() bool {
	return len(h.RedoStack) > 0
}
