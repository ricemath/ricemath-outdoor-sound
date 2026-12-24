package outdoorsound

import (
	"errors"
	"math"
	"strings"
	"testing"
)

func TestSeamPlainBitsAndSides(t *testing.T) {
	// Far from the seam: the plain bits and the active side gradient, no warning.
	u, err := MeteorologicalCorrectionU(Exact(340.0), Exact(2.0), Exact(1.5), Measured[float64]{Value: 100, StdDev: 1})
	plain, perr := MeteorologicalCorrection(340.0, 2.0, 1.5, 100.0)
	if perr != nil {
		t.Fatal(perr)
	}
	if err != nil || math.Float64bits(u.Value) != math.Float64bits(plain) || u.Warning != nil {
		t.Fatalf("%v %v", u, err)
	}
	// Left side (d below 10 (hs + hr)): value 0 and zero gradient.
	p, err := MeteorologicalCorrectionPropagate([]float64{340, 20, 15, 100}, []float64{0, 0, 0, 1}, nil)
	if err != nil || p.Output.StdDev != 0 || p.Output.Warning != nil {
		t.Fatalf("%v %v", p, err)
	}
	for _, g := range p.Gradient {
		if g != 0 {
			t.Fatalf("left gradient %v", p.Gradient)
		}
	}
}

func TestSeamCornerUsesLargerSideAndWarns(t *testing.T) {
	// d = 10 (hs + hr) = 35: the corner. The right gradient is the larger side.
	v := []float64{340, 2, 1.5, 35}
	s := []float64{1, 0.1, 0.1, 1}
	p, err := MeteorologicalCorrectionPropagate(v, s, nil)
	if err != nil || p.Output.Warning == nil || p.Output.Warning.Kind != NearLimit {
		t.Fatalf("%v %v", p, err)
	}
	if !strings.Contains(p.Output.String(), "near_limit") {
		t.Errorf("string %q", p.Output.String())
	}
	m := 10 * (v[1] + v[2])
	want := []float64{1 - m/v[3], -10 * v[0] / v[3], -10 * v[0] / v[3], v[0] * m / (v[3] * v[3])}
	for i := range want {
		if p.Gradient[i] != want[i] {
			t.Errorf("gradient %d: %v want %v", i, p.Gradient[i], want[i])
		}
	}
	// With zero uncertainty nothing is near the seam: no division by zero, no warning.
	q, err := MeteorologicalCorrectionPropagate(v, make([]float64, 4), nil)
	if err != nil || q.Output.StdDev != 0 || q.Output.Warning != nil || notFinite(q.Output.StdDev, q.Gradient) {
		t.Fatalf("%v %v", q, err)
	}
}

func TestSeamCornerStepScalingAndJump(t *testing.T) {
	c := &ctx{u: []float64{1, 1}, r: [][]float64{{1, 0}, {0, 1}}}
	sides := [2][]float64{{0, 0}, {3, 4}}
	// u = 5. A step at or below 0.01 u scales the gradient by (u + s) / u and reports u + s.
	g, idx, err := c.corner(sides, 1, 0.0, []float64{1, 1}, 0.05)
	if err != nil || idx < 0 {
		t.Fatalf("%v %v %v", g, idx, err)
	}
	if sd := c.std(g); math.Abs(sd-5.05) > 1e-12 {
		t.Errorf("std %v", sd)
	}
	// A larger step is unavailable, readable with errors.As.
	_, _, err = c.corner(sides, 1, 0.0, []float64{1, 1}, 0.0501)
	var ue *UnavailableError
	if !errors.As(err, &ue) || ue.Reason == "" {
		t.Errorf("jump: %v", err)
	}
	// u = 0: no division by zero, the step is a jump unless it is 0.
	z := [2][]float64{{0, 0}, {0, 0}}
	g, _, err = c.corner(z, 1, 0.0, []float64{1, 1}, 0)
	if err != nil || notFinite(0, g) {
		t.Errorf("u=0: %v %v", g, err)
	}
	if _, _, err = c.corner(z, 1, 0.0, []float64{1, 1}, 1e-9); !errors.As(err, &ue) {
		t.Errorf("u=0 step: %v", err)
	}
	// A missing active side is unavailable.
	if _, _, err = c.corner(sides, 2, 10, []float64{1, 1}, 0); !errors.As(err, &ue) {
		t.Errorf("missing side: %v", err)
	}
}

func TestSeamGroundAlternativeAndCorrelation(t *testing.T) {
	// h = 1.5, d = 100 gives g > 0: far from the seam the right side is used.
	p, err := GroundAttenuationAlternativePropagate([]float64{1.5, 100}, []float64{0.1, 1}, nil)
	if err != nil || p.Output.Warning != nil || p.Output.StdDev <= 0 {
		t.Fatalf("%v %v", p, err)
	}
	// Near g = 0 the warning is set, the value is the plain one.
	d := 100.0
	h := 4.8 / ((2.0 / d) * (17 + 300/d))
	n, err := GroundAttenuationAlternativePropagate([]float64{h, d}, []float64{0.01, 0.1}, nil)
	plain, perr := GroundAttenuationAlternative(h, d)
	if perr != nil {
		t.Fatal(perr)
	}
	if err != nil || n.Output.Warning == nil || n.Output.Warning.Kind != NearLimit ||
		math.Float64bits(n.Output.Value) != math.Float64bits(plain) {
		t.Fatalf("%v %v", n, err)
	}
	// Correlated inputs use the standard deviation of the branch quantity.
	r := [][]float64{{1, 1}, {1, 1}}
	if _, err = GroundAttenuationAlternativePropagate([]float64{h, d}, []float64{0.01, 0.1}, r); err != nil {
		t.Errorf("correlated: %v", err)
	}
	// Errors of the plain call and of the lengths match the other functions.
	var in *InvalidInputError
	if _, err = GroundAttenuationAlternativePropagate([]float64{-1, 100}, []float64{0, 0}, nil); !errors.As(err, &in) {
		t.Errorf("plain error: %v", err)
	}
	var le *BadLengthError
	if _, err = GroundAttenuationAlternativePropagate([]float64{1}, []float64{0, 0}, nil); !errors.As(err, &le) {
		t.Errorf("length: %v", err)
	}
}

func TestSeamKurzeAnderson(t *testing.T) {
	u, err := KurzeAndersonAttenuationU(Measured[float64]{Value: 2, StdDev: 0.1})
	plain, perr := KurzeAndersonAttenuation(2.0)
	if perr != nil {
		t.Fatal(perr)
	}
	if err != nil || u.Warning != nil || u.StdDev <= 0 || math.Float64bits(u.Value) != math.Float64bits(plain) {
		t.Fatalf("%v %v", u, err)
	}
	// Within 2 standard deviations of 0 the warning is set; the slope is finite at N = 0.
	n, err := KurzeAndersonAttenuationU(Measured[float64]{Value: 0, StdDev: 0.1})
	if err != nil || n.Warning == nil || n.Warning.Input != "fresnel_number" || math.IsNaN(n.StdDev) {
		t.Fatalf("%v %v", n, err)
	}
	// The slope matches a central difference on the plain call.
	for _, x := range []float64{0.0005, 0.01, 0.5, 3} {
		h := x * 1e-6
		a, aerr := KurzeAndersonAttenuation(x + h)
		b, berr := KurzeAndersonAttenuation(x - h)
		if aerr != nil || berr != nil {
			t.Fatal(aerr, berr)
		}
		if num := (a - b) / (2 * h); math.Abs(num-kurzeSlope(x)) > 1e-4*math.Max(1, math.Abs(num)) {
			t.Errorf("slope at %v: %v vs %v", x, kurzeSlope(x), num)
		}
	}
	var in *InvalidInputError
	if _, err = KurzeAndersonAttenuationU(Measured[float64]{Value: -1}); !errors.As(err, &in) {
		t.Errorf("plain error: %v", err)
	}
}
