package outdoorsound

// Atmospheric absorption of sound by the equations of ISO 9613-1, the Go side of
// src/absorption.rs. Units: frequency in hertz, temperature in kelvin, pressure in pascal,
// relative humidity and molar concentration in percent; the attenuation coefficient is in
// decibels per metre. With tau = T / T0:
//
//	psat / pr = 10^C,   C = -6.8346 (T01 / T)^1.261 + 4.6151
//	h   = hr (psat / pr) / (pa / pr)
//	frO = (pa / pr) (24 + 4.04e4 h (0.02 + h) / (0.391 + h))
//	frN = (pa / pr) tau^(-1/2) (9 + 280 h exp(-4.170 (tau^(-1/3) - 1)))
//
// The functions compute outside the range of validity of the standard: the caller checks it.

const (
	// ReferencePressure is the reference pressure pr in pascal.
	ReferencePressure = 101325.0
	// ReferenceTemperature is the reference temperature T0 in kelvin.
	ReferenceTemperature = 293.15
	// TriplePointTemperature is the triple-point isotherm temperature T01 in kelvin.
	TriplePointTemperature = 273.16
)

// firstErr is the first error that is not nil; the checks are made in argument order.
func firstErr(errs ...error) error {
	for _, e := range errs {
		if e != nil {
			return e
		}
	}
	return nil
}

// saturation is psat / pr.
func saturation[T Float](temperature T) T {
	p := powf(fromF64[T](TriplePointTemperature)/temperature, fromF64[T](1.261))
	c := fromF64[T](4.6151) - T(fromF64[T](6.8346)*p)
	return exp10(c)
}

// molar is h in percent.
func molar[T Float](relativeHumidity, temperature, pressure T) T {
	return T(relativeHumidity*saturation(temperature)) * (fromF64[T](ReferencePressure) / pressure)
}

// oxygen is frO in hertz.
func oxygen[T Float](h, pressure T) T {
	q := T(fromF64[T](40400.0)*h) * ((fromF64[T](0.02) + h) / (fromF64[T](0.391) + h))
	return (pressure / fromF64[T](ReferencePressure)) * (fromF64[T](24.0) + q)
}

// nitrogen is frN in hertz.
func nitrogen[T Float](h, temperature, pressure T) T {
	tau := temperature / fromF64[T](ReferenceTemperature)
	e := exp(fromF64[T](-4.17) * (powf(tau, fromF64[T](-1.0/3.0)) - 1))
	s := fromF64[T](9.0) + T(T(fromF64[T](280.0)*h)*e)
	return T((pressure/fromF64[T](ReferencePressure))*s) / sqrt(tau)
}

// debye is x f^2 / (fr + f^2 / fr) without overflow.
func debye[T Float](x, fr, f T) T {
	r := f / fr
	if r >= 1 {
		u := 1 / r
		return T(x*fr) / (1 + T(u*u))
	}
	return T(T(x*f)*r) / (1 + T(r*r))
}

// SaturationPressureRatio is psat / pr = 10^C with C = -6.8346 (T01 / T)^1.261 + 4.6151,
// the saturation vapour pressure of water over the reference pressure, at the temperature
// in kelvin. Unit: none.
//
// Errors: InvalidInputError "temperature" when it is not finite and greater than 0;
// NoValueError when the result is not finite.
func SaturationPressureRatio[T Float](temperature T) (T, error) {
	if err := checkPositive("temperature", temperature); err != nil {
		return 0, err
	}
	return value(saturation(temperature))
}

// MolarConcentrationWaterVapour is h = hr (psat / pr) / (pa / pr) in percent, from the
// relative humidity in percent, the temperature in kelvin and the pressure in pascal.
//
// Errors: InvalidInputError "relative_humidity" (not in [0, 100]), "temperature" or
// "pressure" (not finite and greater than 0); NoValueError when the result is not finite.
func MolarConcentrationWaterVapour[T Float](relativeHumidity T, temperature T, pressure T) (T, error) {
	if err := checkClosed("relative_humidity", relativeHumidity, 0, 100); err != nil {
		return 0, err
	}
	if err := firstErr(checkPositive("temperature", temperature), checkPositive("pressure", pressure)); err != nil {
		return 0, err
	}
	return value(molar(relativeHumidity, temperature, pressure))
}

// RelaxationFrequencyOxygen is frO = (pa / pr) (24 + 4.04e4 h (0.02 + h) / (0.391 + h)) in
// hertz, from the molar concentration in percent and the pressure in pascal.
//
// Errors: InvalidInputError "molar_concentration" (not finite and at least 0) or "pressure"
// (not finite and greater than 0); NoValueError when the result is not finite.
func RelaxationFrequencyOxygen[T Float](molarConcentration T, pressure T) (T, error) {
	if err := checkNonNegative("molar_concentration", molarConcentration); err != nil {
		return 0, err
	}
	if err := checkPositive("pressure", pressure); err != nil {
		return 0, err
	}
	return value(oxygen(molarConcentration, pressure))
}

// RelaxationFrequencyNitrogen is frN = (pa / pr) tau^(-1/2) (9 + 280 h exp(-4.170
// (tau^(-1/3) - 1))) in hertz, from the molar concentration in percent, the temperature in
// kelvin and the pressure in pascal.
//
// Errors: InvalidInputError "molar_concentration" (not finite and at least 0),
// "temperature" or "pressure" (not finite and greater than 0); NoValueError when the result
// is not finite.
func RelaxationFrequencyNitrogen[T Float](molarConcentration T, temperature T, pressure T) (T, error) {
	if err := checkNonNegative("molar_concentration", molarConcentration); err != nil {
		return 0, err
	}
	if err := firstErr(checkPositive("temperature", temperature), checkPositive("pressure", pressure)); err != nil {
		return 0, err
	}
	return value(nitrogen(molarConcentration, temperature, pressure))
}

// AttenuationCoefficient is the pure-tone attenuation coefficient alpha of atmospheric
// absorption in decibels per metre (formula in the file comment and src/absorption.rs), at
// the frequency in hertz, the temperature in kelvin, the relative humidity in percent and the
// pressure in pascal. The attenuation over a path of d metres is alpha d.
//
// Errors: InvalidInputError "frequency", "temperature" (not finite and greater than 0),
// "relative_humidity" (not in [0, 100]) or "pressure" (not finite and greater than 0);
// NoValueError when the result is not finite.
func AttenuationCoefficient[T Float](frequency T, temperature T, relativeHumidity T, pressure T) (T, error) {
	if err := checkPositive("frequency", frequency); err != nil {
		return 0, err
	}
	if err := firstErr(checkPositive("temperature", temperature), checkClosed("relative_humidity", relativeHumidity, 0, 100),
		checkPositive("pressure", pressure)); err != nil {
		return 0, err
	}
	h := molar(relativeHumidity, temperature, pressure)
	fro, frn := oxygen(h, pressure), nitrogen(h, temperature, pressure)
	tau := temperature / fromF64[T](ReferenceTemperature)
	classical := T(T(fromF64[T](1.84e-11)*(fromF64[T](ReferencePressure)/pressure)) * sqrt(tau))
	xo := fromF64[T](0.01275) * exp(fromF64[T](-2239.1)/temperature)
	xn := fromF64[T](0.1068) * exp(fromF64[T](-3352.0)/temperature)
	relax := powf(tau, fromF64[T](-2.5)) * (debye(xo, fro, frequency) + debye(xn, frn, frequency))
	return value(fromF64[T](8.686) * (T(frequency*(frequency*classical)) + relax))
}
