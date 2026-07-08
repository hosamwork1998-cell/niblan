package config

// Loader loads configuration from the environment or external sources.
type Loader struct {
}

// NewLoader creates a new config loader.
func NewLoader() *Loader {
    return &Loader{}
}
