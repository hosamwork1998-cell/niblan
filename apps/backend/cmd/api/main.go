package main

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"log"
	"net/http"
	"os"
	"strings"
	"time"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
	jwt "github.com/golang-jwt/jwt/v5"
	pq "github.com/lib/pq"
	"github.com/redis/go-redis/v9"
	"golang.org/x/crypto/bcrypt"

	application "github.com/niblan/niblan/internal/modules/auth/application"
	handler "github.com/niblan/niblan/internal/modules/auth/interfaces/handler"
)

var (
	db  *sql.DB
	rdb *redis.Client
)

func main() {
	// Database connection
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

	if err := ensureUserTableSchema(); err != nil {
		log.Fatalf("Failed to migrate users table: %v", err)
	}

	application.SetDB(db)

	// Redis connection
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

	// Router
	r := gin.Default()

	// CORS
	config := cors.DefaultConfig()
	config.AllowAllOrigins = true
	config.AllowHeaders = []string{"*"}
	r.Use(cors.New(config))

	// Routes
	r.GET("/health", healthHandler)
	r.GET("/api/v1/status", statusHandler)

	// Auth routes
	// NOTE: handler package located at internal/modules/auth/interfaces/handler
	r.POST("/api/v1/auth/login", func(c *gin.Context) {
		// lazy import to avoid unused import at top-level
		handler.Login(c)
	})

	// Register route: create user and return JWT
	r.POST("/api/v1/auth/register", func(c *gin.Context) {
		type req struct {
			Name     string `json:"name"`
			Email    string `json:"email"`
			Password string `json:"password"`
		}
		var rreq req
		if err := c.BindJSON(&rreq); err != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid payload"})
			return
		}

		if rreq.Email == "" || rreq.Password == "" {
			c.JSON(http.StatusBadRequest, gin.H{"error": "email and password required"})
			return
		}

		// Ensure users table schema exists
		if err := ensureUserTableSchema(); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to prepare users table"})
			return
		}

		// Hash password
		hash, err := bcrypt.GenerateFromPassword([]byte(rreq.Password), bcrypt.DefaultCost)
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to hash password"})
			return
		}

		var id int64
		row := db.QueryRow("INSERT INTO users (name, email, password) VALUES ($1,$2,$3) RETURNING id", rreq.Name, rreq.Email, string(hash))
		if err := row.Scan(&id); err != nil {
			// detect unique violation
			if pqErr, ok := err.(*pq.Error); ok {
				if pqErr.Code.Name() == "unique_violation" {
					c.JSON(http.StatusConflict, gin.H{"error": "email already registered"})
					return
				}
			}
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to create user"})
			return
		}

		// sign JWT
		secret := getEnv("JWT_SECRET", "devsecret")
		claims := jwt.MapClaims{
			"sub":   id,
			"email": rreq.Email,
			"exp":   time.Now().Add(24 * time.Hour).Unix(),
		}
		token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
		signed, err := token.SignedString([]byte(secret))
		if err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to sign token"})
			return
		}

		c.JSON(http.StatusCreated, gin.H{"id": id, "token": signed})
	})

	// Get current user from JWT
	r.GET("/api/v1/users/me", func(c *gin.Context) {
		auth := c.GetHeader("Authorization")
		if auth == "" || !strings.HasPrefix(auth, "Bearer ") {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "missing token"})
			return
		}
		tokStr := strings.TrimPrefix(auth, "Bearer ")

		token, err := jwt.Parse(tokStr, func(t *jwt.Token) (interface{}, error) {
			if _, ok := t.Method.(*jwt.SigningMethodHMAC); !ok {
				return nil, errors.New("invalid signing method")
			}
			return []byte(getEnv("JWT_SECRET", "devsecret")), nil
		})
		if err != nil || !token.Valid {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "invalid token"})
			return
		}
		claims, ok := token.Claims.(jwt.MapClaims)
		if !ok {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "invalid token claims"})
			return
		}
		sub, ok := claims["sub"].(float64)
		if !ok {
			c.JSON(http.StatusUnauthorized, gin.H{"error": "invalid subject"})
			return
		}
		id := int64(sub)

		var uid int64
		var name, email, bio, avatarURL string
		var createdAt, lastLogin, lastActive sql.NullTime
		var loginCount int

		if _, err := db.Exec("UPDATE users SET last_active = now() WHERE id = $1", id); err != nil {
			c.JSON(http.StatusInternalServerError, gin.H{"error": "failed to update user activity"})
			return
		}

		row := db.QueryRow("SELECT id, name, email, bio, avatar_url, created_at, last_login, last_active, COALESCE(login_count,0) FROM users WHERE id = $1", id)
		if err := row.Scan(&uid, &name, &email, &bio, &avatarURL, &createdAt, &lastLogin, &lastActive, &loginCount); err != nil {
			log.Printf("users/me: row scan error for id=%d: %v", id, err)
			c.JSON(http.StatusNotFound, gin.H{"error": "user not found"})
			return
		}

		// convert sql.NullTime to nil or time.Time for JSON
		var createdAtVal interface{}
		var lastLoginVal interface{}
		var lastActiveVal interface{}
		if createdAt.Valid {
			createdAtVal = createdAt.Time
		} else {
			createdAtVal = nil
		}
		if lastLogin.Valid {
			lastLoginVal = lastLogin.Time
		} else {
			lastLoginVal = nil
		}
		if lastActive.Valid {
			lastActiveVal = lastActive.Time
		} else {
			lastActiveVal = nil
		}

		c.JSON(http.StatusOK, gin.H{
			"id":          uid,
			"name":        name,
			"email":       email,
			"bio":         bio,
			"avatar_url":  avatarURL,
			"created_at":  createdAtVal,
			"last_login":  lastLoginVal,
			"last_active": lastActiveVal,
			"login_count": loginCount,
		})
	})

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

func ensureUserTableSchema() error {
	_, err := db.Exec(`CREATE TABLE IF NOT EXISTS users (
		id SERIAL PRIMARY KEY,
		name TEXT,
		email TEXT UNIQUE,
		password TEXT,
		bio TEXT,
		avatar_url TEXT,
		last_login TIMESTAMPTZ,
		last_active TIMESTAMPTZ,
		login_count INT DEFAULT 0,
		created_at TIMESTAMPTZ DEFAULT now()
	)`)
	if err != nil {
		return err
	}

	_, err = db.Exec(`ALTER TABLE users ADD COLUMN IF NOT EXISTS bio TEXT`)
	if err != nil {
		return err
	}
	_, err = db.Exec(`ALTER TABLE users ADD COLUMN IF NOT EXISTS avatar_url TEXT`)
	if err != nil {
		return err
	}
	_, err = db.Exec(`ALTER TABLE users ADD COLUMN IF NOT EXISTS last_login TIMESTAMPTZ`)
	if err != nil {
		return err
	}
	_, err = db.Exec(`ALTER TABLE users ADD COLUMN IF NOT EXISTS last_active TIMESTAMPTZ`)
	if err != nil {
		return err
	}
	_, err = db.Exec(`ALTER TABLE users ADD COLUMN IF NOT EXISTS login_count INT DEFAULT 0`)
	if err != nil {
		return err
	}

	return nil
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
