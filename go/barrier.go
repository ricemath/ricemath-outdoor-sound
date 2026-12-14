package outdoorsound

import "math"

// BarrierPathDifference is the signed excess path +/-(|SE| + |ER| - |SR|),
// positive above the sight line, in the common coordinate length unit.
// InvalidInputError names the first non-finite point or receiver when it is not
// right of source. NoValueError means the result is not finite.
func BarrierPathDifference[T Float](source [2]T, edge [2]T, receiver [2]T) (T, error) {
	for i, p := range [3][2]T{source, edge, receiver} {
		for _, coordinate := range p {
			if err := checkFinite([3]string{"source", "edge", "receiver"}[i], coordinate); err != nil {
				return 0, err
			}
		}
	}
	if receiver[0] <= source[0] {
		return 0, invalid("receiver", "must be to the right of source")
	}
	ux, uy := edge[0]-source[0], edge[1]-source[1]
	vx, vy := receiver[0]-edge[0], receiver[1]-edge[1]
	a, b := hypot(ux, uy), hypot(vx, vy)
	d := hypot(receiver[0]-source[0], receiver[1]-source[1])
	cr, dt := T(ux*vy)-T(uy*vx), T(ux*vx)+T(uy*vy)
	var delta T
	if dt > 0 {
		delta = T(T(2*cr)*(cr/(T(a*b)+dt))) / (a + b + d)
	} else {
		delta = T(2*(T(a*b)-dt)) / (a + b + d)
	}
	if cr < 0 {
		return value(delta)
	}
	return value(-delta)
}

// FresnelNumber is the dimensionless (2 pathDifference) / wavelength, with both
// lengths in one unit. InvalidInputError names a non-finite path_difference or
// non-positive/non-finite wavelength; NoValueError means a non-finite result.
func FresnelNumber[T Float](pathDifference T, wavelength T) (T, error) {
	if err := firstErr(checkFinite("path_difference", pathDifference), checkPositive("wavelength", wavelength)); err != nil {
		return 0, err
	}
	return value((2 * pathDifference) / wavelength)
}

// BarrierAttenuation is 10 log10(3 + (c2 / wavelength) c3 z Kmet) in dB.
// The path difference z and wavelength share a length unit; coefficients are caller inputs.
// InvalidInputError names the first non-finite argument, non-positive wavelength,
// c2 or c3, or meteorological_factor outside (0, 1]. NoValueError means a
// non-positive logarithm argument or non-finite result. No upper limit is applied.
func BarrierAttenuation[T Float](pathDifference T, wavelength T, c2 T, c3 T, meteorologicalFactor T) (T, error) {
	if err := firstErr(checkFinite("path_difference", pathDifference), checkPositive("wavelength", wavelength), checkPositive("c2", c2), checkPositive("c3", c3), checkPositive("meteorological_factor", meteorologicalFactor)); err != nil {
		return 0, err
	}
	if meteorologicalFactor > 1 {
		return 0, invalid("meteorological_factor", "must be at most 1")
	}
	g := T(T((c2/wavelength)*c3)*pathDifference) * meteorologicalFactor
	argument := 3 + g
	if argument > 0 {
		return value(10 * log10(argument))
	}
	return 0, noValue("the logarithm argument must be positive")
}

// KurzeAndersonAttenuation is 5 + 20 log10(s / tanh(s)) dB, s = sqrt(2 pi N),
// or 5 dB at zero, for dimensionless N. InvalidInputError names fresnel_number
// when non-finite or negative; NoValueError means the result is not finite.
func KurzeAndersonAttenuation[T Float](fresnelNumber T) (T, error) {
	if err := checkNonNegative("fresnel_number", fresnelNumber); err != nil {
		return 0, err
	}
	if fresnelNumber <= 0 {
		return 5, nil
	}
	s := sqrt(T(2*T(math.Pi)) * fresnelNumber)
	return value(5 + T(20*log10(s/tanh(s))))
}
