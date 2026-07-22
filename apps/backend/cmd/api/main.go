package main

import (
	"context"
	"database/sql"
	"fmt"
	"log"
	"net/http"
	"os"
	"time"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
	_ "github.com/lib/pq"
	"github.com/redis/go-redis/v9"

	authmodule "github.com/niblan/niblan/internal/modules/auth"
	contentcreation "github.com/niblan/niblan/internal/modules/content_creation"
	postsmodule "github.com/niblan/niblan/internal/modules/posts"
	usersmodule "github.com/niblan/niblan/internal/modules/users"
)

var (
	db  *sql.DB
	rdb *redis.Client
)

func main() {
	// ---- Database connection ----
	dbHost := getEnv("DB_HOST", "localhost")
	dbPort := getEnv("DB_PORT", "5432")
	dbUser := getEnv("DB_USER", "niblan")
	dbPass := getEnv("DB_PASSWORD", "niblan_pass")
	dbName := getEnv("DB_NAME", "niblan")

	connStr := fmt.Sprintf("host=%s port=%s user=%s password=%s dbname=%s sslmode=disable",
		dbHost, dbPort, dbUser, dbPass, dbName)

	var err error
	db, err = sql.Open("postgres", connStr)
	if err != nil {
		log.Fatalf("Failed to connect to database: %v", err)
	}
	defer db.Close()

	if err := db.Ping(); err != nil {
		log.Printf("Database ping failed: %v", err)
	} else {
		log.Println("✅ Database connected successfully")
	}

	// NOTE: schema is owned by Create-NIBLAN-Database.ps1 / the SQL
	// migration files — this app no longer creates or alters tables on
	// startup. The old ensureUserTableSchema()/public.users table is gone;
	// auth.accounts and users.profiles are the real schema now.

	// ---- Redis connection ----
	redisHost := getEnv("REDIS_HOST", "localhost")
	redisPort := getEnv("REDIS_PORT", "6379")
	rdb = redis.NewClient(&redis.Options{
		Addr: fmt.Sprintf("%s:%s", redisHost, redisPort),
	})

	ctx, cancel := context.WithTimeout(context.Background(), 5*time.Second)
	defer cancel()
	if err := rdb.Ping(ctx).Err(); err != nil {
		log.Printf("Redis ping failed: %v", err)
	} else {
		log.Println("✅ Redis connected successfully")
	}

	// ---- Wire modules ----
	// users depends on nothing from auth, so build it first. auth needs
	// users' ProfileCreator to create a users.profiles row on registration.
	cdnBaseURL := getEnv("FILES_CDN_BASE_URL", "http://localhost:"+getEnv("PORT", "8080")+"/files")
	uploadsDir := getEnv("UPLOADS_DIR", "./uploads")
	usersMod := usersmodule.New(db, cdnBaseURL, uploadsDir)

	jwtSecret := getEnv("JWT_SECRET", "devsecret")
	if jwtSecret == "devsecret" {
		log.Println("⚠️  JWT_SECRET is not set — using an insecure default. Set it before deploying.")
	}
	authMod := authmodule.New(db, jwtSecret, usersMod.ProfileCreator)

	// ---- Router ----
	r := gin.Default()

	config := cors.DefaultConfig()
	config.AllowAllOrigins = true
	config.AllowHeaders = []string{"*"}
	r.Use(cors.New(config))

	// Serves uploaded avatars (and any other future local uploads) at
	// /files/<bucket>/<object_key> — matches the URLs users' repository
	// builds from shared.files rows. Swap for a real CDN/S3 later; the
	// URL shape (cdnBaseURL + "/" + bucket + "/" + objectKey) stays the
	// same either way.
	r.Static("/files", uploadsDir)

	r.GET("/health", healthHandler)
	r.GET("/api/v1/status", statusHandler)

	// Auth module owns /api/v1/auth/* (register, login, reset/request, reset/confirm)
	authMod.MountRoutes(r)

	// Users module owns /api/v1/users/me, protected by auth's middleware
	usersMod.MountRoutes(r, authMod.AuthMiddleware)

	// Content creation module owns /api/v1/creations/mine — kept for
	// future content types (voice_reading, text_edit, podcast_episode).
	// NOT used for منشورات anymore — that's the posts module below now.
	creationsMod := contentcreation.New(db)
	creationsMod.MountRoutes(r, authMod.AuthMiddleware)

	// Posts module owns /api/v1/posts/* — the real backing for the
	// profile's منشورات tab (posts, media, quotes, likes, comments).
	postsMod := postsmodule.New(db, cdnBaseURL, uploadsDir)
	postsMod.MountRoutes(r, authMod.AuthMiddleware)

	// ---- Placeholder content routes (still mock data — separate task) ----
	r.GET("/api/v1/users", usersHandler)
	r.GET("/api/v1/books", booksHandler)
	r.GET("/api/v1/articles", articlesHandler)
	r.GET("/api/v1/podcasts", podcastsHandler)
	r.GET("/api/v1/creations", creationsHandler)
	r.GET("/api/v1/ai/status", aiStatusHandler)

	port := getEnv("PORT", "8080")
	log.Printf("🚀 NIBLAN Backend starting on port %s", port)
	if err := r.Run(":" + port); err != nil {
		log.Fatalf("Failed to start server: %v", err)
	}
}

func healthHandler(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"status":  "healthy",
		"service": "niblan-backend",
		"version": "1.0.0",
	})
}

func statusHandler(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"service":  "NIBLAN Backend",
		"version":  "1.0.0",
		"status":   "running",
		"modules":  []string{"auth", "users", "books", "articles", "podcasts", "content_creation", "voice_reading", "text_edit"},
		"database": db != nil,
		"redis":    rdb != nil,
	})
}

// ---- Everything below is still mock data — unrelated to auth/users, left as-is ----

func usersHandler(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"users": []gin.H{
			{"id": 1, "name": "Ahmed Hassan", "email": "ahmed@niblan.com"},
			{"id": 2, "name": "Sara Mohammed", "email": "sara@niblan.com"},
		},
	})
}

func booksHandler(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"books": []gin.H{
			{"id": 1, "title": "The Great Adventure", "author": "John Smith", "category": "Fiction"},
			{"id": 2, "title": "Learning Go", "author": "Jane Doe", "category": "Technology"},
		},
	})
}

func articlesHandler(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"articles": []gin.H{
			{"id": 1, "title": "Understanding Microservices", "author": "Tech Team"},
			{"id": 2, "title": "AI in Education", "author": "AI Research"},
		},
	})
}

func podcastsHandler(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"podcasts": []gin.H{
			{"id": 1, "title": "Tech Talks", "episode": 42},
			{"id": 2, "title": "Educational Insights", "episode": 15},
		},
	})
}

func creationsHandler(c *gin.Context) {
	c.JSON(http.StatusOK, gin.H{
		"creations": []gin.H{
			{"id": 1, "title": "Voice Reading: Chapter 1", "type": "voice_reading", "creator": "Ahmed"},
			{"id": 2, "title": "Text Edit: Summary", "type": "text_edit", "creator": "Sara"},
		},
	})
}

func aiStatusHandler(c *gin.Context) {
	aiURL := getEnv("AI_SERVICE_URL", "http://localhost:8000")
	c.JSON(http.StatusOK, gin.H{
		"ai_service_url": aiURL,
		"status":         "connected (via Docker network)",
	})
}

func getEnv(key, fallback string) string {
	if value := os.Getenv(key); value != "" {
		return value
	}
	return fallback
}
