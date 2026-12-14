package outdoorsound

import (
	"math"
	"testing"
)

func replayReflection[T Float](t *testing.T) [2][2]int {
	t.Helper()
	var counts [2][2]int
	set := func(i int, r report) { counts[i] = [2]int{r.Rows, r.ErrorRows} }
	set(0, replay(t, "delany_bazley_impedance", func(v string, a []T) (T, error) {
		z, err := DelanyBazleyImpedance(a[0], a[1])
		return partOf(t, v, z, err), err
	}))
	set(1, replay(t, "plane_wave_reflection_coefficient", func(v string, a []T) (T, error) {
		z, err := PlaneWaveReflectionCoefficient(complexOf(a[0:2]), a[2])
		return partOf(t, v, z, err), err
	}))
	return counts
}

// partOf picks the part of z named by variant; error rows have no variant.
func partOf[T Float](t *testing.T, variant string, z Complex[T], err error) T {
	if err != nil {
		return 0
	}
	return part(t, variant, z)
}

func TestDelanyBazleyImpedancePlaneWaveReflectionCoefficientReplay(t *testing.T) {
	want := [2][2]int{{44, 8}, {88, 8}}
	ensure(t, replayReflection[float64](t) == want, "float64 counts")
	ensure(t, replayReflection[float32](t) == want, "float32 counts")
}

func impedanceTendsToAir[T Float](t *testing.T) {
	last := must2(DelanyBazleyImpedance(T(10), T(20000)))
	for _, f := range []float64{100, 1000, 10000, 1e6, 1e9} {
		z := must2(DelanyBazleyImpedance(T(f), T(20000)))
		ensure(t, z.Re < last.Re && z.Re >= 1 && z.Im > last.Im && z.Im < 0, "frequency %g", f)
		last = z
	}
	ensure(t, abs(last.Re-1) < 1e-4 && abs(last.Im) < 1e-4, "air limit %v", last)
}

func must2[T Float](z Complex[T], err error) Complex[T] {
	if err != nil {
		panic(err)
	}
	return z
}

func TestDelanyBazleyImpedancePartsApproachAirWithFrequency(t *testing.T) {
	impedanceTendsToAir[float64](t)
	impedanceTendsToAir[float32](t)
}

func reflectionLimits[T Float](t *testing.T) {
	for _, z := range []Complex[T]{NewComplex[T](0, 0), NewComplex[T](2, -3), NewComplex[T](1e6, 1e6)} {
		r := must2(PlaneWaveReflectionCoefficient(z, 0))
		ensure(t, r.Re == -1 && r.Im == 0, "grazing %v: %v", z, r)
	}
	r := must2(PlaneWaveReflectionCoefficient(NewComplex[T](1, 0), 1))
	ensure(t, r.Re == 0 && r.Im == 0, "matched %v", r)
}

func TestPlaneWaveReflectionCoefficientGrazingAndMatchedNormalIncidenceAreExact(t *testing.T) {
	reflectionLimits[float64](t)
	reflectionLimits[float32](t)
}

func passiveSurface[T Float](t *testing.T) {
	for i := 0; i < 20; i++ {
		z := NewComplex(T(float64(i)/4), T(float64(i)-10))
		for _, c := range []float64{0, 0.01, 0.5, 1} {
			r := must2(PlaneWaveReflectionCoefficient(z, T(c)))
			ensure(t, hypot(r.Re, r.Im) <= 1+4*epsilon[T](), "magnitude %v at %g", r, c)
		}
	}
}

func TestPlaneWaveReflectionCoefficientPassiveReflectionHasMagnitudeAtMostOne(t *testing.T) {
	passiveSurface[float64](t)
	passiveSurface[float32](t)
}

func TestDelanyBazleyImpedancePlaneWaveReflectionCoefficientInvalidInputsAreNamedInArgumentOrder(t *testing.T) {
	nan, inf := math.NaN(), math.Inf(1)
	for _, z := range []Complex[float64]{NewComplex(-1.0, 0), NewComplex(nan, 0), NewComplex(1.0, inf)} {
		_, err := PlaneWaveReflectionCoefficient(z, 1.5)
		namedInvalid(t, err, "impedance")
	}
	for _, c := range []float64{-0.1, 1.5, nan, inf} {
		_, err := PlaneWaveReflectionCoefficient(NewComplex(1.0, 0), c)
		namedInvalid(t, err, "cos_angle")
	}
	_, err := DelanyBazleyImpedance(0.0, 0)
	namedInvalid(t, err, "frequency")
	_, err = DelanyBazleyImpedance(1.0, 0)
	namedInvalid(t, err, "flow_resistivity")
}

func TestDelanyBazleyImpedancePlaneWaveReflectionCoefficientF32AgreesWithF64(t *testing.T) {
	nearRel := func(a float32, b float64) bool { return math.Abs(float64(a)/b-1) < 1e-5 }
	for _, f := range []float32{20, 100, 1000, 20000} {
		z32, z64 := must2(DelanyBazleyImpedance(f, 20000)), must2(DelanyBazleyImpedance(float64(f), 20000))
		ensure(t, nearRel(z32.Re, z64.Re) && nearRel(z32.Im, z64.Im), "impedance at %g", f)
		for _, c := range []float32{0.01, 0.5, 1} {
			r32, r64 := must2(PlaneWaveReflectionCoefficient(z32, c)), must2(PlaneWaveReflectionCoefficient(z64, float64(c)))
			ensure(t, nearRel(r32.Re, r64.Re) && nearRel(r32.Im, r64.Im), "reflection at %g %g", f, c)
		}
	}
}
