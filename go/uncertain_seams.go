package outdoorsound

// U and Propagate forms of the functions whose formula has a seam (the Go side of the _u and
// _propagate functions of src/budget.rs and src/barrier.rs). At a corner the value is continuous and the
// slope changes; near it the larger side gradient is used, scaled by (u+s)/u, and near_limit is set. A
// jump larger than 0.01 u makes the output unavailable: *UnavailableError.

import "math"

// corner is the corner handling at a seam: sides are the full gradients of the two sides, active the
// side of the plain call, q the quantity that decides the branch, gq its gradient and step the step of
// the value across the seam. It gives the gradient and, near the seam, the input that moves q most.
func (c *ctx) corner(sides [2][]float64, active int, q float64, gq []float64, step float64) (grad []float64, near int, err error) {
	sdQ := c.std(gq)
	if !(sdQ > 0 && math.Abs(q) <= 2*sdQ) {
		if active < 0 || active > 1 {
			return nil, -1, &UnavailableError{Reason: "the active seam side is missing"}
		}
		return append([]float64(nil), sides[active]...), -1, nil
	}
	s0, s1 := c.std(sides[0]), c.std(sides[1])
	g, u := sides[0], s0
	if s1 > s0 {
		g, u = sides[1], s1
	}
	if step > 0.01*u {
		return nil, -1, &UnavailableError{Reason: "the value jumps at the seam"}
	}
	scale := 1.0
	if u > 0 {
		scale = (u + step) / u
	}
	out := make([]float64, len(g))
	for i, x := range g {
		out[i] = x * scale
	}
	idx, best := 0, -1.0
	for i, slope := range gq {
		if m := math.Abs(slope * c.u[i]); m > best {
			best, idx = m, i
		}
	}
	return out, idx, nil
}

// kurzeSlope is the derivative of the Kurze-Anderson attenuation with respect to N.
func kurzeSlope(n float64) float64 {
	w := 2 * math.Pi * n
	k := 20.0 / ln10f
	if w < 0.01 {
		g := 1.0 + w/3.0 - w*w/45.0 + 2.0*w*w*w/945.0 - w*w*w*w/4725.0
		dg := 1.0/3.0 - 2.0*w/45.0 + 6.0*w*w/945.0 - 4.0*w*w*w/4725.0
		return k * dg / g * 2.0 * math.Pi
	}
	x := math.Sqrt(w)
	c := 1.0 / math.Tanh(x)
	sh := math.Sinh(x)
	return k * (c - x/(sh*sh)) / (x * c) * math.Pi / x
}

// KurzeAndersonAttenuationPropagate is the Propagate form of KurzeAndersonAttenuation.
func KurzeAndersonAttenuationPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"fresnel_number"}, []limit{limNonNeg}, values, stdDevs, correlation,
		func() (T, error) { return KurzeAndersonAttenuation(values[0]) },
		func(v []float64, c *ctx) ([]float64, int, error) {
			seam := -1
			if c.u[0] > 0 && v[0] <= 2*c.u[0] {
				seam = 0
			}
			return []float64{kurzeSlope(v[0])}, seam, nil
		})
}

// KurzeAndersonAttenuationU is KurzeAndersonAttenuation for measured inputs.
func KurzeAndersonAttenuationU[T Float](fresnelNumber Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(fresnelNumber)
	return output(KurzeAndersonAttenuationPropagate(v, s, nil))
}

// MeteorologicalCorrectionPropagate is the Propagate form of MeteorologicalCorrection. At
// distance = 10 (source_height + receiver_height) the value is continuous and the slope changes.
func MeteorologicalCorrectionPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"c0", "source_height", "receiver_height", "distance"},
		[]limit{limNonNeg, limNonNeg, limNonNeg, limPositive}, values, stdDevs, correlation,
		func() (T, error) { return MeteorologicalCorrection(values[0], values[1], values[2], values[3]) },
		func(v []float64, c *ctx) ([]float64, int, error) {
			c0, hs, hr, d := v[0], v[1], v[2], v[3]
			m := 10.0 * (hs + hr)
			right := []float64{1.0 - m/d, -10.0 * c0 / d, -10.0 * c0 / d, c0 * m / (d * d)}
			active := 0
			if d > m {
				active = 1
			}
			return c.corner([2][]float64{make([]float64, 4), right}, active, d-m,
				[]float64{0, -10, -10, 1}, 0)
		})
}

// MeteorologicalCorrectionU is MeteorologicalCorrection for measured inputs.
func MeteorologicalCorrectionU[T Float](c0, sourceHeight, receiverHeight, distance Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(c0, sourceHeight, receiverHeight, distance)
	return output(MeteorologicalCorrectionPropagate(v, s, nil))
}

// GroundAttenuationAlternativePropagate is the Propagate form of GroundAttenuationAlternative. At the
// value 0 of its branch quantity the value is continuous and the slope changes.
func GroundAttenuationAlternativePropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"mean_height", "distance"}, []limit{limNonNeg, limPositive}, values, stdDevs, correlation,
		func() (T, error) { return GroundAttenuationAlternative(values[0], values[1]) },
		func(v []float64, c *ctx) ([]float64, int, error) {
			h, d := v[0], v[1]
			g := 4.8 - ((2.0*h)/d)*(17.0+300.0/d)
			gr := []float64{-(2.0 / d) * (17.0 + 300.0/d), 34.0*h/(d*d) + 1200.0*h/(d*d*d)}
			active := 0
			if g > 0 {
				active = 1
			}
			return c.corner([2][]float64{make([]float64, 2), gr}, active, g, gr, 0)
		})
}

// GroundAttenuationAlternativeU is GroundAttenuationAlternative for measured inputs.
func GroundAttenuationAlternativeU[T Float](meanHeight, distance Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(meanHeight, distance)
	return output(GroundAttenuationAlternativePropagate(v, s, nil))
}
