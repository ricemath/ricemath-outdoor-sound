package outdoorsound

import (
	"errors"
	"math"
	"testing"
)

// The Rust tests of src/types.rs read no fixture file, so there is no replay for Complex.

func TestComplexParts(t *testing.T) {
	z := NewComplex(1.5, -2.0)
	if math.Float64bits(z.Re) != math.Float64bits(1.5) || math.Float64bits(z.Im) != math.Float64bits(-2.0) {
		t.Fatalf("parts: %v", z)
	}
	if z != (Complex[float64]{Re: 1.5, Im: -2.0}) {
		t.Fatal("literal differs")
	}
	w := z
	if w != z {
		t.Fatal("copy differs")
	}
	t.Logf("Complex parts: no fixture replay; unit test ported")
}

func TestComplexFloat32(t *testing.T) {
	z := NewComplex[float32](0.5, 1)
	if z.Re != 0.5 || z.Im != 1 {
		t.Fatalf("float32 parts: %v", z)
	}
}

func TestComplexHelpers(t *testing.T) {
	if !is32[float32]() || is32[float64]() {
		t.Fatal("is32")
	}
	if epsilon[float64]() != 0x1p-52 || epsilon[float32]() != 0x1p-23 {
		t.Fatal("epsilon")
	}
	nan := math.NaN()
	if fmin(nan, 1) != 1 || fmax(nan, 1) != 1 || fmin(1.0, 2) != 1 || fmax(1.0, 2) != 2 {
		t.Fatal("fmin/fmax")
	}
	if isFinite(math.Inf(1)) || isFinite(nan) || !isFinite(1.0) {
		t.Fatal("isFinite")
	}
	if sqrt(4.0) != 2 || log10(1000.0) != 3 || exp10(float32(2)) != 100 || powf(2.0, 10) != 1024 {
		t.Fatal("wrappers")
	}
	if hypot(float32(3e30), 4e30) != float32(5e30) || atan2(1.0, 0) != math.Pi/2 || fromF64[float32](0.1) != float32(0.1) {
		t.Fatal("hypot/atan2/fromF64")
	}
}

func TestComplexWrappersAtZero(t *testing.T) {
	if abs(math.Copysign(0, -1)) != 0 || abs(float32(-2.5)) != 2.5 || exp(float32(0)) != 1 ||
		expM1(0.0) != 0 || ln(1.0) != 0 || ln1p(0.0) != 0 || sin(0.0) != 0 || cos(float32(0)) != 1 ||
		tanh(0.0) != 0 || !isNaN(math.NaN()) || isNaN(1.0) {
		t.Fatal("wrapper values at zero")
	}
}

func TestComplexChecks(t *testing.T) {
	var inv *InvalidInputError
	if checkFinite("level", -1e300) != nil || checkNonNegative("height", math.Copysign(0, -1)) != nil {
		t.Fatal("good values")
	}
	err := checkFinite("level", float32(math.NaN()))
	if !errors.As(err, &inv) || inv.Name != "level" || inv.Reason != "must be finite" {
		t.Fatalf("finite: %v", err)
	}
	for _, bad := range []float64{-1e-300, math.NaN(), math.Inf(1)} {
		if err := checkNonNegative("height", bad); !errors.Is(err, ErrInvalidInput) {
			t.Fatalf("nonneg %v: %v", bad, err)
		}
	}
	if checkPositive("distance", float32(1e-30)) != nil || checkPositive("distance", 0.0) == nil {
		t.Fatal("positive")
	}
	if checkClosed("rh", 100.0, 0, 100) != nil || checkClosed("rh", float32(0), 0, 100) != nil {
		t.Fatal("closed good")
	}
	for _, bad := range []float64{-1e-9, 100.000001, math.NaN(), math.Inf(-1)} {
		if checkClosed("rh", bad, 0, 100) == nil {
			t.Fatalf("closed %v", bad)
		}
	}
	if _, err := value(math.Inf(1)); !errors.Is(err, ErrNoValue) {
		t.Fatal("value inf")
	}
	if v, err := value(0.5); err != nil || v != 0.5 {
		t.Fatal("value ok")
	}
}
