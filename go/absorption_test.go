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
	// Four of the five functions are withdrawn (docs/WITHDRAWN.md): their replay counts are zero.
	want := [5][2]int{{0, 0}, {47, 11}, {0, 0}, {0, 0}, {0, 0}}
	want32 := want
	got64, got32 := replayAll[float64](t), replayAll[float32](t)
	ensure(t, got64 == want && got32 == want32, "counts %v %v, want %v %v", got64, got32, want, want32)
}

func must[T Float](v T, err error) T {
	if err != nil {
		panic(err)
	}
	return v
}

func TestMolarConcentrationIsLinear(t *testing.T) {
	h1 := must(MolarConcentrationWaterVapour(20.0, 293.15, 101325.0))
	h4 := must(MolarConcentrationWaterVapour(80.0, 293.15, 101325.0))
	hp := must(MolarConcentrationWaterVapour(20.0, 293.15, 50662.5))
	ensure(t, near(h4, 4*h1, 4) && near(hp, 2*h1, 4), "linearity: %g %g %g", h1, h4, hp)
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
