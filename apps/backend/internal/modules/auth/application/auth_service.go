package application

import (
	"database/sql"
	"errors"
	"os"
	"time"

	jwt "github.com/golang-jwt/jwt/v5"
	"golang.org/x/crypto/bcrypt"
)

var db *sql.DB

func SetDB(database *sql.DB) {
	db = database
}

func Authenticate(email, password string) (string, error) {
	if email == "" || password == "" {
		return "", errors.New("invalid credentials")
	}

	var id int64
	var hash string
	var storedEmail string
	if err := db.QueryRow("SELECT id, email, password FROM users WHERE email = $1", email).Scan(&id, &storedEmail, &hash); err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return "", errors.New("invalid credentials")
		}
		return "", err
	}

	if err := bcrypt.CompareHashAndPassword([]byte(hash), []byte(password)); err != nil {
		return "", errors.New("invalid credentials")
	}

	if _, err := db.Exec("UPDATE users SET last_login = now(), last_active = now(), login_count = COALESCE(login_count, 0) + 1 WHERE id = $1", id); err != nil {
		return "", err
	}

	secret := os.Getenv("JWT_SECRET")
	if secret == "" {
		secret = "devsecret"
	}

	claims := jwt.MapClaims{
		"sub":   id,
		"email": storedEmail,
		"exp":   time.Now().Add(24 * time.Hour).Unix(),
	}
	token := jwt.NewWithClaims(jwt.SigningMethodHS256, claims)
	signed, err := token.SignedString([]byte(secret))
	if err != nil {
		return "", err
	}

	return signed, nil
}
