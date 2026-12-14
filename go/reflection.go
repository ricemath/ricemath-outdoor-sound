package outdoorsound

// DelanyBazleyImpedance is the normalized impedance 1 + 9.08 X^-0.75 - i 11.9 X^-0.73, X = 1000 f / sigma
// (time convention exp(+i omega t)); frequency in Hz, flow resistivity in Pa s/m^2; the result is dimensionless.
// InvalidInputError names the first non-positive or non-finite of frequency and flow_resistivity.
// NoValueError means a non-finite part.
func DelanyBazleyImpedance[T Float](frequency T, flowResistivity T) (Complex[T], error) {
	if err := firstErr(checkPositive("frequency", frequency), checkPositive("flow_resistivity", flowResistivity)); err != nil {
		return Complex[T]{}, err
	}
	x := T(1000 * (frequency / flowResistivity))
	return pair(1+T(9.08*powf(x, -0.75)), -T(11.9*powf(x, -0.73)))
}

// PlaneWaveReflectionCoefficient is R = (Z cos - 1) / (Z cos + 1), computed with Smith's complex division; all values are
// dimensionless and cosAngle is measured from the surface normal.
// InvalidInputError names impedance (non-finite part or negative real part) or cos_angle (outside [0, 1]), in that order.
// NoValueError means a non-finite part.
func PlaneWaveReflectionCoefficient[T Float](impedance Complex[T], cosAngle T) (Complex[T], error) {
	if err := firstErr(checkNonNegative("impedance", impedance.Re), checkFinite("impedance", impedance.Im),
		checkClosed("cos_angle", cosAngle, 0, 1)); err != nil {
		return Complex[T]{}, err
	}
	a, b := T(impedance.Re*cosAngle), T(impedance.Im*cosAngle)
	p, c := a-1, a+1
	if abs(c) >= abs(b) {
		r := b / c
		t := c + T(b*r)
		return pair((p+T(b*r))/t, (b-T(p*r))/t)
	}
	r := c / b
	t := T(c*r) + b
	return pair((T(p*r)+b)/t, (T(b*r)-p)/t)
}

// pair checks both parts for a finite value.
func pair[T Float](re, im T) (Complex[T], error) {
	if _, err := value(re); err != nil {
		return Complex[T]{}, err
	}
	if _, err := value(im); err != nil {
		return Complex[T]{}, err
	}
	return NewComplex(re, im), nil
}
