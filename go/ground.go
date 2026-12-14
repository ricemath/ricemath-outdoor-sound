package outdoorsound

// PathLengthDifference is r2 - r1 = 4 hs (hr / (r1 + r2)) over flat ground, in the length unit of the inputs,
// with r1 = hypot(d, hs - hr) and r2 = hypot(d, hs + hr); no cancellation.
// InvalidInputError names the first invalid of source_height, receiver_height (finite, at least 0) and distance (finite, above 0).
// NoValueError means a non-finite result.
func PathLengthDifference[T Float](sourceHeight T, receiverHeight T, distance T) (T, error) {
	if err := checkHeights(sourceHeight, receiverHeight, distance); err != nil {
		return 0, err
	}
	return value(pathDelta(sourceHeight, receiverHeight, distance))
}

// SpecularCosAngle is the dimensionless (hs + hr) / hypot(d, hs + hr), the cosine of the specular angle from the ground normal.
// InvalidInputError names the first invalid of source_height, receiver_height (finite, at least 0) and distance (finite, above 0).
// NoValueError means a non-finite result.
func SpecularCosAngle[T Float](sourceHeight T, receiverHeight T, distance T) (T, error) {
	if err := checkHeights(sourceHeight, receiverHeight, distance); err != nil {
		return 0, err
	}
	sum := sourceHeight + receiverHeight
	return value(sum / hypot(distance, sum))
}

// TwoRayExcessAttenuation is -10 log10 |1 + Q (r1/r2) exp(-i k delta)|^2 in dB, with the stable path difference delta;
// positive means a level below the direct ray. Q is dimensionless (time convention exp(+i omega t)), k in radians per length unit.
// InvalidInputError names the first invalid of source_height, receiver_height, distance, wavenumber, or reflection (a non-finite part).
// NoValueError means an exact interference null or a non-finite result.
func TwoRayExcessAttenuation[T Float](sourceHeight T, receiverHeight T, distance T, wavenumber T, reflection Complex[T]) (T, error) {
	if err := firstErr(checkHeights(sourceHeight, receiverHeight, distance), checkPositive("wavenumber", wavenumber),
		checkFinite("reflection", reflection.Re), checkFinite("reflection", reflection.Im)); err != nil {
		return 0, err
	}
	r1 := hypot(distance, sourceHeight-receiverHeight)
	r2 := hypot(distance, sourceHeight+receiverHeight)
	phi := T(wavenumber * pathDelta(sourceHeight, receiverHeight, distance))
	rho := r1 / r2
	c, s := cos(phi), sin(phi)
	wr := T(rho * T(T(reflection.Re*c)+T(reflection.Im*s)))
	wi := T(rho * T(T(reflection.Im*c)-T(reflection.Re*s)))
	u := T(2*wr) + T(T(wr*wr)+T(wi*wi))
	if u > -0.5 {
		return value(-T(T(fromF64[T](10)/fromF64[T](ln10)) * ln1p(u)))
	}
	m := T(T((1+wr)*(1+wr)) + T(wi*wi))
	return value(-10 * log10(m))
}

// ln10 is the natural logarithm of 10.
const ln10 = 2.302585092994046

func checkHeights[T Float](sourceHeight, receiverHeight, distance T) error {
	return firstErr(checkNonNegative("source_height", sourceHeight), checkNonNegative("receiver_height", receiverHeight),
		checkPositive("distance", distance))
}

func pathDelta[T Float](hs, hr, d T) T {
	r1 := hypot(d, hs-hr)
	r2 := hypot(d, hs+hr)
	return T(T(4*hs) * (hr / (r1 + r2)))
}
