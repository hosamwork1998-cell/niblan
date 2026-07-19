package application

// RegisterCommand carries everything needed to create both the
// auth.accounts row and the users.profiles row for a new user.
type RegisterCommand struct {
	Username    string
	DisplayName string
	Email       string
	Password    string
}

type LoginCommand struct {
	Email    string
	Password string
}
