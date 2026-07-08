package bootstrap

// Migration provides bootstrap helpers for database migrations.
type Migration struct {
}

// NewMigration creates a new migration helper.
func NewMigration() *Migration {
    return &Migration{}
}
