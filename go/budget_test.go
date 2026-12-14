package outdoorsound

import (
	"errors"
	"math"
	"testing"
)

func replayBudget[T Float](t *testing.T) [4][2]int {
	t.Helper()
	var counts [4][2]int
	set := func(i int, r report) { counts[i] = [2]int{r.Rows, r.ErrorRows} }
	set(0, replay(t, "receiver_level", func(_ string, a []T) (T, error) { return ReceiverLevel(a[0], a[1], a[2:]) }))
	set(1, replay(t, "meteorological_correction", func(_ string, a []T) (T, error) { return MeteorologicalCorrection(a[0], a[1], a[2], a[3]) }))
	set(2, replay(t, "a_weighted_level", func(_ string, a []T) (T, error) { l, c := halves(a); return AWeightedLevel(l, c) }))
	set(3, replay(t, "ground_attenuation_alternative", func(_ string, a []T) (T, error) { return GroundAttenuationAlternative(a[0], a[1]) }))
	return counts
}

func TestReceiverLevelMeteorologicalCorrectionAWeightedLevelGroundAttenuationAlternativeReplay(t *testing.T) {
	want := [4][2]int{{8, 3}, {26, 8}, {9, 3}, {31, 6}}
	ensure(t, replayBudget[float64](t) == want && replayBudget[float32](t) == want, "budget counts")
}

func TestReceiverLevelIndependentOfAttenuationOrder(t *testing.T) {
	a := must(ReceiverLevel(100.0, 3, []float64{10.3, -2.1, 5.7, 0.02}))
	b := must(ReceiverLevel(100.0, 3, []float64{0.02, 5.7, -2.1, 10.3}))
	ensure(t, math.Abs(a-b) <= 1e-12 && math.Abs(must(ReceiverLevel(100.0, 3, nil))-103) <= 0, "receiver levels: %g %g", a, b)
}

func TestMeteorologicalCorrectionContinuousAndTendsToC0(t *testing.T) {
	for _, d := range []float64{1, 50} {
		ensure(t, math.Abs(must(MeteorologicalCorrection(3.0, 2, 3, d))) <= 0, "below threshold")
	}
	above := must(MeteorologicalCorrection(3.0, 2, 3, 50+1e-10))
	far := must(MeteorologicalCorrection(3.0, 2, 3, 1e16))
	ensure(t, above >= 0 && above < 1e-10 && math.Abs(far-3) < 1e-12, "limits: %g %g", above, far)
}

func TestAWeightedLevelEqualBandsAddEnergyAtExtremeLevels(t *testing.T) {
	for _, level := range []float64{-3500, 0, 65, 3500} {
		for n := 1; n <= 8; n++ {
			bands, corrections := make([]float64, n), make([]float64, n)
			for i := range bands {
				bands[i] = level
			}
			got := must(AWeightedLevel(bands, corrections))
			ensure(t, math.Abs(got-(level+10*math.Log10(float64(n)))) <= 1e-12, "level %g n %d: %g", level, n, got)
		}
	}
}

func TestGroundAttenuationAlternativeZeroHeightLimitAndShortRangeFloor(t *testing.T) {
	for _, d := range []float64{1e-6, 1, 100, 1e30} {
		ensure(t, math.Abs(must(GroundAttenuationAlternative(0.0, d))-4.8) <= 0, "distance %g", d)
	}
	ensure(t, math.Abs(must(GroundAttenuationAlternative(1.0, 1))) <= 0, "short range floor")
}

func TestAWeightedLevelReceiverLevelSliceChecksNameFirstInvalidArgument(t *testing.T) {
	for _, c := range []struct {
		l, c []float64
		name string
	}{
		{nil, nil, "band_levels"},
		{[]float64{math.NaN()}, nil, "band_levels"},
		{[]float64{1}, nil, "a_corrections"},
		{[]float64{1}, []float64{0, 0}, "a_corrections"},
		{[]float64{1}, []float64{math.Inf(1)}, "a_corrections"},
	} {
		_, err := AWeightedLevel(c.l, c.c)
		namedInvalid(t, err, c.name)
	}
	_, err := ReceiverLevel(math.NaN(), math.NaN(), []float64{math.NaN()})
	namedInvalid(t, err, "sound_power_level")
	_, err = ReceiverLevel(0.0, math.NaN(), []float64{math.NaN()})
	namedInvalid(t, err, "directivity_correction")
}

func TestReceiverLevelAWeightedLevelNonFiniteResultsAreErrors(t *testing.T) {
	_, e1 := ReceiverLevel(math.MaxFloat64, math.MaxFloat64, nil)
	_, e2 := AWeightedLevel([]float64{math.MaxFloat64}, []float64{math.MaxFloat64})
	for _, err := range []error{e1, e2} {
		var e *NoValueError
		ensure(t, errors.As(err, &e), "want NoValue, got %v", err)
	}
}

func TestReceiverLevelMeteorologicalCorrectionAWeightedLevelGroundAttenuationAlternativeF32Agreement(t *testing.T) {
	pairs := [][2]float64{
		{float64(must(ReceiverLevel(float32(100), 3, []float32{10.3, 5.7}))), must(ReceiverLevel(100.0, 3, []float64{10.3, 5.7}))},
		{float64(must(MeteorologicalCorrection(float32(3), 2, 3, 1000))), must(MeteorologicalCorrection(3.0, 2, 3, 1000))},
		{float64(must(AWeightedLevel([]float32{60, 65, 70}, []float32{-10, -3, 0}))), must(AWeightedLevel([]float64{60, 65, 70}, []float64{-10, -3, 0}))},
		{float64(must(GroundAttenuationAlternative(float32(1), 100))), must(GroundAttenuationAlternative(1.0, 100))},
	}
	for _, p := range pairs {
		ensure(t, math.Abs(p[0]-p[1]) < 1e-4, "precision: %v", p)
	}
}

func TestMeteorologicalCorrectionGroundAttenuationAlternativeCheckOrder(t *testing.T) {
	for i, name := range []string{"c0", "source_height", "receiver_height", "distance"} {
		a := [4]float64{1, 1, 1, 1}
		for j := i; j < len(a); j++ {
			a[j] = math.NaN()
		}
		_, err := MeteorologicalCorrection(a[0], a[1], a[2], a[3])
		namedInvalid(t, err, name)
	}
	_, err := GroundAttenuationAlternative(-1.0, 0)
	namedInvalid(t, err, "mean_height")
}
