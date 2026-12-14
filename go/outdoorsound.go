// Package outdoorsound is a pure Go port of the Rust crate ricemath-outdoor-sound of this
// repository: outdoor sound propagation functions. It uses the Go standard library only.
//
// The units are those of src/lib.rs: SI units (metres, seconds, pascals, kelvin), levels in
// decibels, and angles in radians unless a function says otherwise.
package outdoorsound

// Version is the version of the ported crate.
const Version = "0.1.1"

// Float is the set of float types the functions accept, as the Float trait of the Rust crate.
type Float interface{ ~float32 | ~float64 }
