package dto

type AuthResponse struct {
	AccountID string `json:"id"`
	Token     string `json:"token"`
}

type ErrorResponse struct {
	Error string `json:"error"`
}
