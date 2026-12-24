package outdoorsound

import (
	"errors"
	"math"
	"testing"
)

// Fixture and Rust function name uses the UK spelling.
const molarConcentrationFixture = "molar_concentration_water_vap" + "our"

func replayAll[T Float](t *testing.T) [5][2]int {
	t.Helper()
	var c [5][2]int
	set := func(i int, r report) { c[i] = [2]int{r.Rows, r.ErrorRows} }
	set(0, replay(t, "saturation_pressure_ratio", func(_ string, a []T) (T, error) { return SaturationPressureRatio(a[0]) }))
	set(1, replay(t, molarConcentrationFixture, func(_ string, a []T) (T, error) { return MolarConcentrationWaterVapour(a[0], a[1], a[2]) }))
	set(2, replay(t, "relaxation_frequency_oxygen", func(_ string, a []T) (T, error) { return RelaxationFrequencyOxygen(a[0], a[1]) }))
	set(3, replay(t, "relaxation_frequency_nitrogen", func(_ string, a []T) (T, error) { return RelaxationFrequencyNitrogen(a[0], a[1], a[2]) }))
	set(4, replay(t, "attenuation_coefficient", func(_ string, a []T) (T, error) { return AttenuationCoefficient(a[0], a[1], a[2], a[3]) }))
	return c
}

func TestReplayAbsorption(t *testing.T) {
	want := [5][2]int{{16, 4}, {47, 11}, {31, 7}, {41, 11}, {116, 15}}
	want32 := want
	want32[4][0] = 115
	got64, got32 := replayAll[float64](t), replayAll[float32](t)
	ensure(t, got64 == want && got32 == want32, "counts %v %v, want %v %v", got64, got32, want, want32)
}

func must[T Float](v T, err error) T {
	if err != nil {
		panic(err)
	}
	return v
}

func TestAttenuationCoefficientRisesAndTendsToTheClassicalTerm(t *testing.T) {
	last := 0.0
	for _, f := range []float64{10, 63, 125, 500, 1000, 4000, 16000, 1e5} {
		a := must(AttenuationCoefficient(f, 283.15, 70.0, 101325.0))
		ensure(t, a > last, "%g: %v", f, a)
		last = a
	}
	f, tk, p := 1e7, 293.15, 90000.0
	classical := 8.686 * f * f * 1.84e-11 * (101325.0 / p) * math.Sqrt(tk/293.15)
	a := must(AttenuationCoefficient(f, tk, 50.0, p))
	ensure(t, math.Abs(a/classical-1) < 1e-3, "classical term: %g %g", a, classical)
}

func TestRelaxationFrequenciesScaleWithPressure(t *testing.T) {
	for _, h := range []float64{0, 0.5, 2.3} {
		o1 := must(RelaxationFrequencyOxygen(h, 50000.0))
		o2 := must(RelaxationFrequencyOxygen(h, 100000.0))
		n1 := must(RelaxationFrequencyNitrogen(h, 300.0, 50000.0))
		n2 := must(RelaxationFrequencyNitrogen(h, 300.0, 100000.0))
		ensure(t, near(o2, 2*o1, 4) && near(n2, 2*n1, 4), "h=%g", h)
	}
	o := must(RelaxationFrequencyOxygen(float32(0), 101325))
	ensure(t, near(o, 24, 2), "oxygen %g", o)
	n := must(RelaxationFrequencyNitrogen(0.0, 4*293.15, 101325.0))
	ensure(t, near(n, 4.5, 4), "nitrogen %g", n)
}

func TestMolarConcentrationIsLinearAndF32Agrees(t *testing.T) {
	h1 := must(MolarConcentrationWaterVapour(20.0, 293.15, 101325.0))
	h4 := must(MolarConcentrationWaterVapour(80.0, 293.15, 101325.0))
	hp := must(MolarConcentrationWaterVapour(20.0, 293.15, 50662.5))
	ensure(t, near(h4, 4*h1, 4) && near(hp, 2*h1, 4), "linearity: %g %g %g", h1, h4, hp)
	s := must(SaturationPressureRatio(273.16))
	ensure(t, math.Abs(s-0.00603) < 1e-5, "saturation %g", s)
	a64 := must(AttenuationCoefficient(2000.0, 288.15, 60.0, 101325.0))
	a32 := must(AttenuationCoefficient(float32(2000), 288.15, 60.0, 101325.0))
	ensure(t, math.Abs(float64(a32)/a64-1) < 1e-5, "f32 %g f64 %g", a32, a64)
}

func TestBothDebyeBranchesAgreeAtTheSwitch(t *testing.T) {
	x, fr := 0.01, 500.0
	below, at := debye(x, fr, fr*(1-1e-12)), debye(x, fr, fr)
	ensure(t, math.Abs(below-at) <= 1e-10*at && math.Abs(at-x*fr/2) <= 4*eps[float64]()*at, "below %g at %g", below, at)
}

func TestDebyeDoesNotOverflowFarAboveTheRelaxationFrequency(t *testing.T) {
	x, fr := 0.01, 500.0
	far := debye(x, fr, 1e160)
	ensure(t, isFinite(far) && math.Abs(far-x*fr) <= 4*eps[float64]()*(x*fr), "far %g", far)
}

func TestAbsorptionErrors(t *testing.T) {
	_, e1 := SaturationPressureRatio(0.0)
	_, e2 := MolarConcentrationWaterVapour(float32(100.5), 293.15, 101325)
	_, e3 := RelaxationFrequencyOxygen(-1.0, ReferencePressure)
	_, e4 := AttenuationCoefficient(1000.0, 293.15, 50.0, math.NaN())
	for i, name := range []string{"temperature", "relative_humidity", "molar_concentration", "pressure"} {
		var in *InvalidInputError
		ensure(t, errors.As([]error{e1, e2, e3, e4}[i], &in) && in.Name == name, "want invalid input %s", name)
	}
}
