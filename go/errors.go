package outdoorsound

import "errors"

// Sentinel errors, one for each variant of the Rust Error.
var (
	// ErrInvalidInput matches an *InvalidInputError.
	ErrInvalidInput = errors.New("invalid input")
	// ErrNoValue matches a *NoValueError.
	ErrNoValue = errors.New("no value")
)

// InvalidInputError says that an input is not valid.
type InvalidInputError struct {
	Name   string
	Reason string
}

// Error gives the text of the Rust Display.
func (e *InvalidInputError) Error() string {
	return "invalid input " + e.Name + ": " + e.Reason
}

// Is reports whether target is ErrInvalidInput.
func (e *InvalidInputError) Is(target error) bool { return target == ErrInvalidInput }

// NoValueError says that the quantity has no finite value for valid inputs.
type NoValueError struct {
	Reason string
}

// Error gives the text of the Rust Display.
func (e *NoValueError) Error() string { return "no value: " + e.Reason }

// Is reports whether target is ErrNoValue.
func (e *NoValueError) Is(target error) bool { return target == ErrNoValue }
