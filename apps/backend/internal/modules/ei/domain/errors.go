package domain

// Errors for Educational Intelligence domain
type EIError struct {
	Code    string
	Message string
}

func (e *EIError) Error() string {
	return e.Message
}

var (
	ErrKPINotFound      = &EIError{Code: "KPI_NOT_FOUND", Message: "KPI not found"}
	ErrInvalidMetric    = &EIError{Code: "INVALID_METRIC", Message: "Invalid metric type"}
	ErrUserNotFound     = &EIError{Code: "USER_NOT_FOUND", Message: "User not found"}
	ErrInsufficientData = &EIError{Code: "INSUFFICIENT_DATA", Message: "Insufficient data for analysis"}
	ErrUnauthorized     = &EIError{Code: "UNAUTHORIZED", Message: "Unauthorized access"}
)
