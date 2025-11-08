package domain

import (
	"errors"
	"fmt"
)

// Common error types
var (
	// User-related errors
	ErrUserNotFound      = errors.New("user not found")
	ErrInvalidUserID     = errors.New("invalid user id")
	ErrDuplicateUsername = errors.New("username already exists")
	ErrInvalidUsername   = errors.New("invalid username")
	ErrInvalidAvatar     = errors.New("invalid avatar")
	ErrUserValidation    = errors.New("user validation failed")

	// Database-related errors
	ErrDatabaseConnection = errors.New("database connection error")
	ErrDatabaseOperation  = errors.New("database operation failed")
	ErrDatabaseTimeout    = errors.New("database operation timed out")

	// Authentication/Authorization errors (for future use)
	ErrUnauthorized = errors.New("unauthorized access")
	ErrForbidden    = errors.New("forbidden access")
	ErrInvalidToken = errors.New("invalid token")
	ErrTokenExpired = errors.New("token expired")

	// Request/Response errors
	ErrInvalidRequest = errors.New("invalid request")
	ErrInvalidJSON    = errors.New("invalid JSON payload")
	ErrMissingField   = errors.New("required field missing")
	ErrInvalidField   = errors.New("invalid field value")
)

// Error wrappers
func WrapError(err error, message string) error {
	return fmt.Errorf("%s: %w", message, err)
}

// Error checking helpers
func IsNotFound(err error) bool {
	return errors.Is(err, ErrUserNotFound)
}

func IsDuplicate(err error) bool {
	return errors.Is(err, ErrDuplicateUsername)
}

func IsValidationError(err error) bool {
	return errors.Is(err, ErrUserValidation) ||
		errors.Is(err, ErrInvalidUsername) ||
		errors.Is(err, ErrInvalidAvatar) ||
		errors.Is(err, ErrMissingField) ||
		errors.Is(err, ErrInvalidField)
}

func IsDatabaseError(err error) bool {
	return errors.Is(err, ErrDatabaseConnection) ||
		errors.Is(err, ErrDatabaseOperation) ||
		errors.Is(err, ErrDatabaseTimeout)
}

func IsAuthError(err error) bool {
	return errors.Is(err, ErrUnauthorized) ||
		errors.Is(err, ErrForbidden) ||
		errors.Is(err, ErrInvalidToken) ||
		errors.Is(err, ErrTokenExpired)
}
