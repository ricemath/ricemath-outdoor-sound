package outdoorsound

// U and Propagate forms of the refraction and spreading functions (the Go side of the _u and
// _propagate functions of src/refraction.rs and src/spreading.rs). Where the output has an infinite
// slope (a ray that turns vertical, a height 0 under a square root) the result is unavailable:
// *UnavailableError for a Propagate call, and for a U call when the input has a standard deviation above 0.

import "math"

var rayVertical = [4]string{
	"the slope for sound_speed is infinite where the ray turns vertical",
	"the slope for gradient is infinite where the ray turns vertical",
	"the slope for launch_angle is infinite where the ray turns vertical",
	"the slope for distance is infinite where the ray turns vertical",
}

var zeroHeight = [2]string{
	"the slope for source_height is infinite at height 0",
	"the slope for receiver_height is infinite at height 0",
}

// RayRadiusOfCurvaturePropagate is the Propagate form of RayRadiusOfCurvature.
func RayRadiusOfCurvaturePropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"sound_speed", "gradient", "launch_angle"}, []limit{limPositive, limFree, limAngle},
		values, stdDevs, correlation,
		func() (T, error) { return RayRadiusOfCurvature(values[0], values[1], values[2]) },
		func(v []float64, c *ctx) ([]float64, int, error) {
			c0, g, th := v[0], v[1], v[2]
			rad := c0 / (math.Abs(g) * math.Cos(th))
			sign := 1.0
			if g < 0 {
				sign = -1.0
			}
			seam := c.nearEdge(math.Abs(g), []float64{0, sign, 0})
			return []float64{rad / c0, -rad / g, rad * math.Tan(th)}, seam, nil
		})
}

// RayRadiusOfCurvatureU is RayRadiusOfCurvature for measured inputs.
func RayRadiusOfCurvatureU[T Float](soundSpeed, gradient, launchAngle Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(soundSpeed, gradient, launchAngle)
	return output(RayRadiusOfCurvaturePropagate(v, s, nil))
}

// rayHeightDual gives q (the discriminant), its derivative and the derivative of the height along t.
func rayHeightDual(v, t []float64) (q, dq, slope float64, ok bool) {
	c0, g, th, x := v[0], v[1], v[2], v[3]
	dc0, dg, dth, dx := t[0], t[1], t[2], t[3]
	s, c := math.Sin(th), math.Cos(th)
	ds, dc := c*dth, -s*dth
	a := g * c / c0
	da := dg*c/c0 + g*dc/c0 - g*c*dc0/(c0*c0)
	tt := a*x - s
	dt := da*x + a*dx - ds
	q = (1.0 - tt) * (1.0 + tt)
	dq = -2.0 * tt * dt
	num := x * (2.0*s - a*x)
	dnum := dx*(2.0*s-a*x) + x*(2.0*ds-da*x-a*dx)
	var ddn float64
	switch {
	case q > 0:
		ddn = dc + dq/(2.0*math.Sqrt(q))
	case dq == 0:
		ddn = dc
	default:
		return q, dq, 0, false
	}
	root := 0.0
	if q > 0 {
		root = q
	}
	dn := c + math.Sqrt(root)
	return q, dq, (dnum*dn - num*ddn) / (dn * dn), true
}

func rayHeightCore[T Float](values, stdDevs []T, correlation [][]T, strict bool) (Propagated[T], error) {
	return run([]string{"sound_speed", "gradient", "launch_angle", "distance"},
		[]limit{limPositive, limFree, limAngle, limNonNeg}, values, stdDevs, correlation,
		func() (T, error) { return RayHeight(values[0], values[1], values[2], values[3]) },
		func(v []float64, c *ctx) ([]float64, int, error) {
			g, gq := make([]float64, 4), make([]float64, 4)
			q := 0.0
			for i := range g {
				qi, dq, slope, ok := rayHeightDual(v, unit(4, i))
				q, gq[i] = qi, dq
				if ok {
					g[i] = slope
				} else if strict || c.u[i] > 0 {
					return nil, -1, &UnavailableError{Reason: rayVertical[i]}
				}
			}
			return g, c.nearEdge(q, gq), nil
		})
}

// RayHeightPropagate is the Propagate form of RayHeight. A ray that turns vertical gives *UnavailableError.
func RayHeightPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return rayHeightCore(values, stdDevs, correlation, true)
}

// RayHeightU is RayHeight for measured inputs. At the vertical turn the slope is infinite: the result
// is *UnavailableError for an input with a standard deviation above 0.
func RayHeightU[T Float](soundSpeed, gradient, launchAngle, distance Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(soundSpeed, gradient, launchAngle, distance)
	return output(rayHeightCore(v, s, nil, false))
}

func shadowZoneCore[T Float](values, stdDevs []T, correlation [][]T, strict bool) (Propagated[T], error) {
	return run([]string{"source_height", "receiver_height", "sound_speed", "gradient"},
		[]limit{limNonNeg, limNonNeg, limPositive, limNegative}, values, stdDevs, correlation,
		func() (T, error) { return ShadowZoneDistance(values[0], values[1], values[2], values[3]) },
		func(v []float64, c *ctx) ([]float64, int, error) {
			hs, hr, c0, g := v[0], v[1], v[2], v[3]
			hh := -c0 / g
			dhhC0, dhhG := -1.0/g, c0/(g*g)
			var o2, o3 float64
			slopes := [2]float64{}
			seam := -1
			for k, h := range [2]float64{hs, hr} {
				sh := math.Sqrt(h)
				sw := math.Sqrt(2.0*hh - h)
				if h == 0 {
					if strict || c.u[k] > 0 {
						return nil, -1, &UnavailableError{Reason: zeroHeight[k]}
					}
				} else {
					slopes[k] = sw/(2.0*sh) - sh/(2.0*sw)
				}
				dhh := sh / sw
				o2 += dhh * dhhC0
				o3 += dhh * dhhG
				gq := []float64{0, 0, dhhC0, dhhG}
				gq[k] = -1.0
				if seam < 0 {
					seam = c.nearEdge(hh-h, gq)
				}
			}
			return []float64{slopes[0], slopes[1], o2, o3}, seam, nil
		})
}

// ShadowZoneDistancePropagate is the Propagate form of ShadowZoneDistance. A height 0 gives *UnavailableError.
func ShadowZoneDistancePropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return shadowZoneCore(values, stdDevs, correlation, true)
}

// ShadowZoneDistanceU is ShadowZoneDistance for measured inputs. A height 0 with a standard deviation above 0
// gives *UnavailableError (the slope of the square root is infinite).
func ShadowZoneDistanceU[T Float](sourceHeight, receiverHeight, soundSpeed, gradient Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(sourceHeight, receiverHeight, soundSpeed, gradient)
	return output(shadowZoneCore(v, s, nil, false))
}

// PointSourceLevelPropagate is the Propagate form of PointSourceLevel.
func PointSourceLevelPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"sound_power_level", "directivity_factor", "distance"},
		[]limit{limFree, limPositive, limPositive}, values, stdDevs, correlation,
		func() (T, error) { return PointSourceLevel(values[0], values[1], values[2]) },
		fixed(func(v []float64) []float64 {
			k := 10.0 / ln10f
			return []float64{1.0, k / v[1], -2.0 * k / v[2]}
		}))
}

// PointSourceLevelU is PointSourceLevel for measured inputs.
func PointSourceLevelU[T Float](soundPowerLevel, directivityFactor, distance Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(soundPowerLevel, directivityFactor, distance)
	return output(PointSourceLevelPropagate(v, s, nil))
}

// DivergenceBetweenPropagate is the Propagate form of DivergenceBetween.
func DivergenceBetweenPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"reference_distance", "distance"}, []limit{limPositive, limPositive}, values, stdDevs,
		correlation, func() (T, error) { return DivergenceBetween(values[0], values[1]) },
		fixed(func(v []float64) []float64 {
			k := 20.0 / ln10f
			return []float64{-k / v[0], k / v[1]}
		}))
}

// DivergenceBetweenU is DivergenceBetween for measured inputs.
func DivergenceBetweenU[T Float](referenceDistance, distance Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(referenceDistance, distance)
	return output(DivergenceBetweenPropagate(v, s, nil))
}

// LineSourceLevelPropagate is the Propagate form of LineSourceLevel.
func LineSourceLevelPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"sound_power_level", "distance"}, []limit{limFree, limPositive}, values, stdDevs,
		correlation, func() (T, error) { return LineSourceLevel(values[0], values[1]) },
		fixed(func(v []float64) []float64 { return []float64{1.0, -10.0 / (ln10f * v[1])} }))
}

// LineSourceLevelU is LineSourceLevel for measured inputs.
func LineSourceLevelU[T Float](soundPowerLevel, distance Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(soundPowerLevel, distance)
	return output(LineSourceLevelPropagate(v, s, nil))
}

// FiniteLineSourceLevelPropagate is the Propagate form of FiniteLineSourceLevel. Within 2 standard
// deviations of end = start the warning names the input that moves end - start most.
func FiniteLineSourceLevelPropagate[T Float](values, stdDevs []T, correlation [][]T) (Propagated[T], error) {
	return run([]string{"sound_power_level", "distance", "start", "end"},
		[]limit{limFree, limPositive, limFree, limFree}, values, stdDevs, correlation,
		func() (T, error) { return FiniteLineSourceLevel(values[0], values[1], values[2], values[3]) },
		func(v []float64, c *ctx) ([]float64, int, error) {
			d, a, b := v[1], v[2], v[3]
			k := 10.0 / ln10f
			y := b - a
			x := d + a*(b/d)
			angle := math.Atan2(y, x)
			n2 := x*x + y*y
			// dangle = (x dy - y dx) / (x^2 + y^2) with y = end - start, x = d + start end / d.
			dangle := func(dy, dx float64) float64 { return (x*dy - y*dx) / n2 }
			gD := dangle(0, 1.0-a*b/(d*d))*k/angle - k/d
			gA := dangle(-1, b/d) * k / angle
			gB := dangle(1, a/d) * k / angle
			return []float64{1.0, gD, gA, gB}, c.nearEdge(y, []float64{0, 0, -1, 1}), nil
		})
}

// FiniteLineSourceLevelU is FiniteLineSourceLevel for measured inputs.
func FiniteLineSourceLevelU[T Float](soundPowerLevel, distance, start, end Measured[T]) (Uncertain[T], error) {
	v, s := measuredSlices(soundPowerLevel, distance, start, end)
	return output(FiniteLineSourceLevelPropagate(v, s, nil))
}
