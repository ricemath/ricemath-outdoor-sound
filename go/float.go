package outdoorsound

// Float helpers and input checks, the Go side of src/float.rs and src/error.rs.
//
// Wrappers that give the libm bits: abs, sqrt (exact in IEEE 754, also for float32, because
// the float64 root rounded to float32 is the correctly rounded float32 root), and fmin/fmax.
// Wrappers that are other algorithms than libm: exp, expM1, ln, ln1p, log10, exp10, powf,
// sin, cos, tanh, atan2 and hypot. For float32 they run in float64 and the result is rounded
// to float32, so results agree with the Rust within the fixture tolerances, not bit for bit.

import "math"

// is32 reports whether T is a 32-bit float type: 1 + 2^-30 rounds to 1 in float32 only.
func is32[T Float]() bool {
	var one, tiny float64 = 1, 1.0 / (1 << 30)
	return T(one)+T(tiny) == T(one)
}

// epsilon is the distance from 1 to the next larger value of T.
func epsilon[T Float]() T {
	var v float64 = math.Pow(2, -52)
	if is32[T]() {
		v = math.Pow(2, -23)
	}
	return T(v)
}

// fromF64 is the value of T nearest to v.
func fromF64[T Float](v float64) T { return T(v) }

// fmin is the smaller of a and b, and b when a is NaN (the rule of src/float.rs).
func fmin[T Float](a, b T) T {
	if a < b {
		return a
	}
	return b
}

// fmax is the larger of a and b, and b when a is NaN (the rule of src/float.rs).
func fmax[T Float](a, b T) T {
	if a > b {
		return a
	}
	return b
}

// isFinite is true when x is neither infinite nor NaN.
func isFinite[T Float](x T) bool {
	f := float64(x)
	return !math.IsNaN(f) && !math.IsInf(f, 0)
}

// isNaN is true for NaN.
func isNaN[T Float](x T) bool { return x != x } //nolint:gocritic // NaN test

func abs[T Float](x T) T      { return T(math.Abs(float64(x))) }
func sqrt[T Float](x T) T     { return T(math.Sqrt(float64(x))) }
func exp[T Float](x T) T      { return T(math.Exp(float64(x))) }
func expM1[T Float](x T) T    { return T(math.Expm1(float64(x))) }
func ln[T Float](x T) T       { return T(math.Log(float64(x))) }
func ln1p[T Float](x T) T     { return T(math.Log1p(float64(x))) }
func log10[T Float](x T) T    { return T(math.Log10(float64(x))) }
func powf[T Float](x, y T) T  { return T(math.Pow(float64(x), float64(y))) }
func sin[T Float](x T) T      { return T(math.Sin(float64(x))) }
func cos[T Float](x T) T      { return T(math.Cos(float64(x))) }
func tanh[T Float](x T) T     { return T(math.Tanh(float64(x))) }
func atan2[T Float](y, x T) T { return T(math.Atan2(float64(y), float64(x))) }
func hypot[T Float](x, y T) T { return T(math.Hypot(float64(x), float64(y))) }

// exp10 is 10 raised to the power x.
func exp10[T Float](x T) T {
	var ten float64 = 10
	return T(math.Pow(ten, float64(x)))
}

func invalid(name, reason string) error { return &InvalidInputError{Name: name, Reason: reason} }

func noValue(reason string) error { return &NoValueError{Reason: reason} }

// checkFinite checks that v is finite.
func checkFinite[T Float](name string, v T) error {
	if isFinite(v) {
		return nil
	}
	return invalid(name, "must be finite")
}

// checkNonNegative checks that v is finite and at least 0.
func checkNonNegative[T Float](name string, v T) error {
	if err := checkFinite(name, v); err != nil {
		return err
	}
	if v >= 0 {
		return nil
	}
	return invalid(name, "must be at least 0")
}

// checkPositive checks that v is finite and greater than 0.
func checkPositive[T Float](name string, v T) error {
	if err := checkFinite(name, v); err != nil {
		return err
	}
	if v > 0 {
		return nil
	}
	return invalid(name, "must be greater than 0")
}

// checkClosed checks that v is finite and lo <= v <= hi.
func checkClosed[T Float](name string, v, lo, hi T) error {
	if err := checkFinite(name, v); err != nil {
		return err
	}
	if v >= lo && v <= hi {
		return nil
	}
	return invalid(name, "must be in the stated closed range")
}

// value returns v when it is finite, else a NoValueError.
func value[T Float](v T) (T, error) {
	if isFinite(v) {
		return v, nil
	}
	return 0, noValue("the result is not a finite value of the type")
}
