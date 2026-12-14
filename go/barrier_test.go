package outdoorsound

import (
	"errors"
	"math"
	"testing"
)

func replayBarrier[T Float](t *testing.T) [4][2]int {
	t.Helper()
	var counts [4][2]int
	set := func(i int, r report) { counts[i] = [2]int{r.Rows, r.ErrorRows} }
	set(0, replay(t, "barrier_path_difference", func(_ string, a []T) (T, error) {
		return BarrierPathDifference(point(a[:2]), point(a[2:4]), point(a[4:]))
	}))
	set(1, replay(t, "fresnel_number", func(_ string, a []T) (T, error) { return FresnelNumber(a[0], a[1]) }))
	set(2, replay(t, "barrier_attenuation", func(_ string, a []T) (T, error) { return BarrierAttenuation(a[0], a[1], a[2], a[3], a[4]) }))
	set(3, replay(t, "kurze_anderson_attenuation", func(_ string, a []T) (T, error) { return KurzeAndersonAttenuation(a[0]) }))
	return counts
}

func TestBarrierPathDifferenceFresnelNumberBarrierAttenuationKurzeAndersonAttenuationReplay(t *testing.T) {
	want := [4][2]int{{14, 5}, {12, 6}, {57, 18}, {14, 3}}
	ensure(t, replayBarrier[float64](t) == want, "float64 counts")
	want[1][1] = 7
	ensure(t, replayBarrier[float32](t) == want, "float32 counts")
}

func barrierGeometry[T Float](t *testing.T) {
	t.Helper()
	p := func(x, y float64) [2]T { return [2]T{T(x), T(y)} }
	z := must(BarrierPathDifference(p(0, 1), p(10, 3), p(20, 5)))
	ensure(t, math.Abs(float64(z)) <= 0, "on line: %g", z)
	for _, h := range []float64{2, 4} {
		z = must(BarrierPathDifference(p(0, 1), p(10, h), p(20, 5)))
		mirror := must(BarrierPathDifference(p(0, -1), p(10, -h), p(20, -5)))
		ensure(t, (h > 3 && z > 0 || h < 3 && z < 0) && math.Abs(float64(mirror+z)) <= 0, "height %g: %g %g", h, z, mirror)
	}
}

func TestBarrierPathDifferenceSignAndVerticalMirror(t *testing.T) {
	barrierGeometry[float64](t)
	barrierGeometry[float32](t)
}

func TestBarrierAttenuationKurzeAndersonAttenuationLimits(t *testing.T) {
	dz := must(BarrierAttenuation(0.0, 0.5, 20, 1, 0.8))
	ensure(t, math.Abs(dz-10*math.Log10(3)) < 1e-14, "zero path: %g", dz)
	ensure(t, math.Float64bits(must(KurzeAndersonAttenuation(0.0))) == math.Float64bits(5) && math.Float32bits(must(KurzeAndersonAttenuation(float32(0)))) == math.Float32bits(5), "zero Fresnel")
	limit := 5 + 10*math.Log10(2*math.Pi*1e6)
	ensure(t, math.Abs(must(KurzeAndersonAttenuation(1e6))-limit) < 1e-6, "large Fresnel")
}

func namedInvalid(t *testing.T, err error, name string) {
	t.Helper()
	var e *InvalidInputError
	ensure(t, errors.As(err, &e) && e.Name == name, "want InvalidInput %s, got %v", name, err)
}

func TestBarrierPathDifferenceFresnelNumberBarrierAttenuationInvalidInputsAndCheckOrder(t *testing.T) {
	p := [2]float64{0, 0}
	for _, x := range []float64{-1, 0} {
		_, err := BarrierPathDifference(p, [2]float64{1, 2}, [2]float64{x, 0})
		namedInvalid(t, err, "receiver")
	}
	nan := math.NaN()
	for _, c := range []struct {
		s, e, r [2]float64
		name    string
	}{
		{[2]float64{nan, 0}, [2]float64{nan, 0}, [2]float64{nan, 0}, "source"},
		{p, [2]float64{0, nan}, [2]float64{-1, 0}, "edge"},
		{p, p, [2]float64{1, math.Inf(1)}, "receiver"},
	} {
		_, err := BarrierPathDifference(c.s, c.e, c.r)
		namedInvalid(t, err, c.name)
	}
	_, err := BarrierAttenuation(1.0, 0.5, 20, 1, 1.5)
	namedInvalid(t, err, "meteorological_factor")
	_, err = FresnelNumber(nan, 0)
	namedInvalid(t, err, "path_difference")
	_, err = BarrierAttenuation(0.0, 0, 0, 0, 0)
	namedInvalid(t, err, "wavelength")
}

func TestBarrierPathDifferenceFresnelNumberBarrierAttenuationKurzeAndersonAttenuationF32Agreement(t *testing.T) {
	z64 := must(BarrierPathDifference([2]float64{0, 1}, [2]float64{8, 4}, [2]float64{20, 2}))
	z32 := must(BarrierPathDifference([2]float32{0, 1}, [2]float32{8, 4}, [2]float32{20, 2}))
	n64, n32 := must(FresnelNumber(z64, 0.34)), must(FresnelNumber(z32, 0.34))
	d64, d32 := must(BarrierAttenuation(z64, 0.34, 20, 1, 0.9)), must(BarrierAttenuation(z32, 0.34, 20, 1, 0.9))
	k64, k32 := must(KurzeAndersonAttenuation(n64)), must(KurzeAndersonAttenuation(n32))
	for _, p := range [][2]float64{{float64(z32), z64}, {float64(n32), n64}, {float64(d32), d64}, {float64(k32), k64}} {
		ensure(t, math.Abs(p[0]/p[1]-1) < 1e-4, "precision: %v", p)
	}
}

func TestBarrierAttenuationCheckOrderAndBarrierPathDifferenceOverflow(t *testing.T) {
	for _, c := range []struct {
		args [5]float64
		name string
	}{
		{[5]float64{math.NaN(), 0, 0, 0, 0}, "path_difference"},
		{[5]float64{0, 1, 0, 0, 0}, "c2"},
		{[5]float64{0, 1, 1, 0, 0}, "c3"},
		{[5]float64{0, 1, 1, 1, 0}, "meteorological_factor"},
	} {
		a := c.args
		_, err := BarrierAttenuation(a[0], a[1], a[2], a[3], a[4])
		namedInvalid(t, err, c.name)
	}
	_, err := BarrierPathDifference([2]float64{-math.MaxFloat64, 0}, [2]float64{0, 1}, [2]float64{math.MaxFloat64, 0})
	var e *NoValueError
	ensure(t, errors.As(err, &e), "overflow: %v", err)
}
