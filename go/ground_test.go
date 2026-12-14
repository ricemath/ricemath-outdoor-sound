package outdoorsound

import (
	"math"
	"testing"
)

func replayGround[T Float](t *testing.T) [3][2]int {
	t.Helper()
	var counts [3][2]int
	set := func(i int, r report) { counts[i] = [2]int{r.Rows, r.ErrorRows} }
	set(0, replay(t, "path_length_difference", func(_ string, a []T) (T, error) { return PathLengthDifference(a[0], a[1], a[2]) }))
	set(1, replay(t, "specular_cos_angle", func(_ string, a []T) (T, error) { return SpecularCosAngle(a[0], a[1], a[2]) }))
	set(2, replay(t, "two_ray_excess_attenuation", func(_ string, a []T) (T, error) {
		return TwoRayExcessAttenuation(a[0], a[1], a[2], a[3], complexOf(a[4:6]))
	}))
	return counts
}

func TestPathLengthDifferenceSpecularCosAngleTwoRayExcessAttenuationReplay(t *testing.T) {
	want := [3][2]int{{18, 10}, {18, 10}, {71, 11}}
	ensure(t, replayGround[float64](t) == want, "float64 counts")
	ensure(t, replayGround[float32](t) == want, "float32 counts")
}

func TestTwoRayExcessAttenuationZeroReflectionIsFreeField(t *testing.T) {
	for _, d := range []float64{1, 50, 1e8} {
		ensure(t, math.Abs(must(TwoRayExcessAttenuation(2.0, 1, d, 3, NewComplex(0.0, 0)))) <= 1e-15, "distance %g", d)
	}
}

func TestTwoRayExcessAttenuationConstructivePhaseMatchesSphericalWaveSum(t *testing.T) {
	hs, hr, d := 2.0, 1.0, 50.0
	r1, r2 := math.Hypot(d, hs-hr), math.Hypot(d, hs+hr)
	k := 2 * math.Pi / (r2 - r1)
	a := must(TwoRayExcessAttenuation(hs, hr, d, k, NewComplex(1.0, 0)))
	ensure(t, math.Abs(a+20*math.Log10(1+r1/r2)) <= 1e-9, "got %g", a)
}

func TestPathLengthDifferenceSpecularCosAngleFarFieldGeometry(t *testing.T) {
	delta := must(PathLengthDifference(2.0, 1, 1e4))
	ensure(t, math.Abs(delta/(4.0/1e4)-1) <= 1e-6, "delta %g", delta)
	near, far := must(SpecularCosAngle(2.0, 1, 1)), must(SpecularCosAngle(2.0, 1, 1e8))
	ensure(t, far > 0 && far < near && math.Abs(far-3e-8) <= 1e-15, "far %g", far)
	ensure(t, must(PathLengthDifference(0.0, 1, 50)) == 0 && must(SpecularCosAngle(0.0, 0, 50)) == 0, "zero heights")
}

func TestPathLengthDifferenceSpecularCosAngleTwoRayExcessAttenuationInvalidInputsFollowArgumentOrder(t *testing.T) {
	nan := math.NaN()
	_, err := PathLengthDifference(-1.0, nan, 0)
	namedInvalid(t, err, "source_height")
	_, err = SpecularCosAngle(-1.0, 1, 50)
	namedInvalid(t, err, "source_height")
	_, err = TwoRayExcessAttenuation(-1.0, 1, 50, 0, NewComplex(nan, 0))
	namedInvalid(t, err, "source_height")
	_, err = TwoRayExcessAttenuation(2.0, 1, 50, 0, NewComplex(nan, 0))
	namedInvalid(t, err, "wavenumber")
	_, err = TwoRayExcessAttenuation(2.0, 1, 50, 3, NewComplex(0, math.Inf(1)))
	namedInvalid(t, err, "reflection")
	_, err = PathLengthDifference(1.0, 1, 0)
	namedInvalid(t, err, "distance")
}

func TestTwoRayExcessAttenuationPrecisionAgreesAtFiftyMetres(t *testing.T) {
	a64 := must(TwoRayExcessAttenuation(2.0, 1, 50, 3, NewComplex(-0.8, 0.1)))
	a32 := must(TwoRayExcessAttenuation(float32(2), 1, 50, 3, NewComplex[float32](-0.8, 0.1)))
	ensure(t, math.Abs(float64(a32)-a64) <= 1e-3, "%g %g", a32, a64)
}

func TestTwoRayExcessAttenuationDeepMinimumAndExactNullHasNoValue(t *testing.T) {
	ensure(t, must(TwoRayExcessAttenuation(2.0, 1, 1e8, 3, NewComplex(-1.0, 0))) > 100, "deep minimum")
	_, err := TwoRayExcessAttenuation(0.0, 1, 50, 3, NewComplex(-1.0, 0))
	ensure(t, errorOK("NoValue", err), "null: %v", err)
}
