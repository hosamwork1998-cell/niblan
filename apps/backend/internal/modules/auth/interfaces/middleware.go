package interfaces

import (
	"net/http"
	"strings"

	"github.com/gin-gonic/gin"

	authjwt "github.com/niblan/niblan/internal/modules/auth/infrastructure/jwt"
)

// AccountIDContextKey is where RequireAuth stores the authenticated
// account's id in the Gin context. Other modules (e.g. users' /users/me)
// read it with c.GetString(interfaces.AccountIDContextKey).
const AccountIDContextKey = "account_id"

// RequireAuth returns Gin middleware that validates the Bearer token
// and, on success, stores the account id in the context for downstream
// handlers. This is what the users module will use to protect
// GET /users/me — no other module needs to know how JWTs work.
func RequireAuth(verifier *authjwt.Verifier) gin.HandlerFunc {
	return func(c *gin.Context) {
		authHeader := c.GetHeader("Authorization")
		if authHeader == "" || !strings.HasPrefix(authHeader, "Bearer ") {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "missing token"})
			return
		}

		tokenStr := strings.TrimPrefix(authHeader, "Bearer ")
		accountID, err := verifier.Verify(tokenStr)
		if err != nil {
			c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "invalid or expired token"})
			return
		}

		c.Set(AccountIDContextKey, accountID)
		c.Next()
	}
}
