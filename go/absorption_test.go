package outdoorsound

import (
	"errors"
	"math"
	"testing"
)

type counts [5][2]int

func replayAll[T Float](t *testing.T) counts {
	t.Helper()
	var c counts
	set := func(i int, r report) { c[i] = [2]int{r.Rows, r.ErrorRows} }
	set(0, replay(t, "saturation_pressure_ratio", func(_ string, a []T) (T, error) { return SaturationPressureRatio(a[0]) }))
	set(1, replay(t, "molar_concentration_water_vapour", func(_ string, a []T) (T, error) {
		return MolarConcentrationWaterVapour(a[0], a[1], a[2])
	}))
	set(2, replay(t, "relaxation_frequency_oxygen", func(_ string, a []T) (T, error) { return RelaxationFrequencyOxygen(a[0], a[1]) }))
	set(3, replay(t, "relaxation_frequency_nitrogen", func(_ string, a []T) (T, error) {
		return RelaxationFrequencyNitrogen(a[0], a[1], a[2])
	}))
	set(4, replay(t, "attenuation_coefficient", func(_ string, a []T) (T, error) {
		return AttenuationCoefficient(a[0], a[1], a[2], a[3])
	}))
	return c
}

func TestReplayAbsorptionF64(t *testing.T) {
	if got, want := replayAll[float64](t), (counts{{16, 4}, {47, 11}, {31, 7}, {41, 11}, {116, 15}}); got != want {
		t.Fatalf("counts %v, want %v", got, want)
	}
}

func TestReplayAbsorptionF32(t *testing.T) {
	if got, want := replayAll[float32](t), (counts{{16, 4}, {47, 11}, {31, 7}, {41, 11}, {115, 15}}); got != want {
		t.Fatalf("counts %v, want %v", got, want)
	}
}

// must is the value, or a panic (a test failure with a trace) when the call gave an error.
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
		if !(a > last) {
			t.Fatalf("%g: %v", f, a)
		}
		last = a
	}
	f, tk, p := 1e7, 293.15, 90000.0
	classical := 8.686 * f * f * 1.84e-11 * (101325.0 / p) * math.Sqrt(tk/293.15)
	a := must(AttenuationCoefficient(f, tk, 50.0, p))
	if math.Abs(a/classical-1) >= 1e-3 {
		t.Fatalf("classical term: %g %g", a, classical)
	}
}

func TestRelaxationFrequenciesScaleWithPressure(t *testing.T) {
	for _, h := range []float64{0, 0.5, 2.3} {
		o1 := must(RelaxationFrequencyOxygen(h, 50000.0))
		o2 := must(RelaxationFrequencyOxygen(h, 100000.0))
		n1 := must(RelaxationFrequencyNitrogen(h, 300.0, 50000.0))
		n2 := must(RelaxationFrequencyNitrogen(h, 300.0, 100000.0))
		if !close(o2, 2*o1, 4) || !close(n2, 2*n1, 4) {
			t.Fatalf("h=%g: %g %g %g %g", h, o1, o2, n1, n2)
		}
	}
	if o := must(RelaxationFrequencyOxygen(float32(0), 101325)); !close(o, 24, 2) {
		t.Fatalf("oxygen %g", o)
	}
	if n := must(RelaxationFrequencyNitrogen(0.0, 4*293.15, 101325.0)); !close(n, 4.5, 4) {
		t.Fatalf("nitrogen %g", n)
	}
}

func TestMolarConcentrationIsLinearAndF32Agrees(t *testing.T) {
	h1 := must(MolarConcentrationWaterVapour(20.0, 293.15, 101325.0))
	h4 := must(MolarConcentrationWaterVapour(80.0, 293.15, 101325.0))
	hp := must(MolarConcentrationWaterVapour(20.0, 293.15, 50662.5))
	if !close(h4, 4*h1, 4) || !close(hp, 2*h1, 4) {
		t.Fatalf("linearity: %g %g %g", h1, h4, hp)
	}
	if s := must(SaturationPressureRatio(273.16)); math.Abs(s-0.00603) >= 1e-5 {
		t.Fatalf("saturation %g", s)
	}
	a64 := must(AttenuationCoefficient(2000.0, 288.15, 60.0, 101325.0))
	a32 := must(AttenuationCoefficient(float32(2000), 288.15, 60.0, 101325.0))
	if math.Abs(float64(a32)/a64-1) >= 1e-5 {
		t.Fatalf("f32 %g f64 %g", a32, a64)
	}
}

func TestBothDebyeBranchesAgreeAtTheSwitch(t *testing.T) {
	x, fr := 0.01, 500.0
	below, at := debye(x, fr, fr*(1-1e-12)), debye(x, fr, fr)
	if math.Abs(below-at) > 1e-10*at || math.Abs(at-x*fr/2) > 4*eps[float64]()*at {
		t.Fatalf("below %g at %g", below, at)
	}
}

func TestDebyeDoesNotOverflowFarAboveTheRelaxationFrequency(t *testing.T) {
	x, fr := 0.01, 500.0
	far := debye(x, fr, 1e160)
	if !isFinite(far) || math.Abs(far-x*fr) > 4*eps[float64]()*(x*fr) {
		t.Fatalf("far %g", far)
	}
}

func TestAbsorptionErrors(t *testing.T) {
	check := func(name string, err error) {
		t.Helper()
		var in *InvalidInputError
		if !errors.As(err, &in) || in.Name != name {
			t.Fatalf("want invalid input %s, got %v", name, err)
		}
	}
	_, err := SaturationPressureRatio(0.0)
	check("temperature", err)
	_, err = MolarConcentrationWaterVapour(float32(100.5), 293.15, 101325)
	check("relative_humidity", err)
	_, err = RelaxationFrequencyOxygen(-1.0, ReferencePressure)
	check("molar_concentration", err)
	_, err = AttenuationCoefficient(1000.0, 293.15, 50.0, math.NaN())
	check("pressure", err)
}
