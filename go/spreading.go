package outdoorsound

import "math"

// PointSourceLevel is Lw + 10 log10(Q / (4 pi)) - 20 log10(r), in dB (power re 1 pW, pressure re 20 micropascal).
// sound_power_level is finite; directivity_factor and distance (metres) are finite and above 0.
// InvalidInputError names the first invalid input in argument order; NoValueError means a non-finite result.
func PointSourceLevel[T Float](soundPowerLevel T, directivityFactor T, distance T) (T, error) {
	if err := checkFinite("sound_power_level", soundPowerLevel); err != nil {
		return 0, err
	}
	if err := checkPositive("directivity_factor", directivityFactor); err != nil {
		return 0, err
	}
	if err := checkPositive("distance", distance); err != nil {
		return 0, err
	}
	fourPi := T(T(math.Pi) * 4)
	head := T(soundPowerLevel + T(10*log10(T(directivityFactor/fourPi))))
	return value(T(head - T(20*log10(distance))))
}

// DivergenceBetween is 20 log10(distance / reference_distance), in dB; both distances (metres) are finite and above 0.
// The logarithms of the separate distances are used when the ratio overflows or underflows.
// InvalidInputError names the first invalid input in argument order; NoValueError means a non-finite result.
func DivergenceBetween[T Float](referenceDistance T, distance T) (T, error) {
	if err := checkPositive("reference_distance", referenceDistance); err != nil {
		return 0, err
	}
	if err := checkPositive("distance", distance); err != nil {
		return 0, err
	}
	ratio := T(distance / referenceDistance)
	var logarithm T
	if isFinite(ratio) && float64(ratio) >= minPositive[T]() {
		logarithm = log10(ratio)
	} else {
		logarithm = T(log10(distance) - log10(referenceDistance))
	}
	return value(T(20 * logarithm))
}

// minPositive is the smallest positive normal value of T.
func minPositive[T Float]() float64 {
	if is32[T]() {
		return 1.1754943508222875e-38
	}
	return 2.2250738585072014e-308
}

// LineSourceLevel is Lw' - 10 log10(4 d), in dB re 20 micropascal, for an incoherent infinite line.
// sound_power_level (dB per metre) is finite; distance (metres) is finite and above 0.
// InvalidInputError names the first invalid input in argument order; NoValueError means a non-finite result.
func LineSourceLevel[T Float](soundPowerLevel T, distance T) (T, error) {
	if err := checkFinite("sound_power_level", soundPowerLevel); err != nil {
		return 0, err
	}
	if err := checkPositive("distance", distance); err != nil {
		return 0, err
	}
	log104 := T(2 * math.Ln2 / math.Ln10)
	return value(T(soundPowerLevel - T(10*T(log10(distance)+log104))))
}

// FiniteLineSourceLevel is Lw' + 10 log10(dth / (4 pi d)), in dB, with dth = atan2(end - start, d + start (end / d)).
// sound_power_level, start and end are finite, distance (metres) is finite and above 0, and end is above start.
// InvalidInputError names the first invalid of sound_power_level, distance, start and end (end must be above start);
// NoValueError means a non-finite result.
func FiniteLineSourceLevel[T Float](soundPowerLevel T, distance T, start T, end T) (T, error) {
	if err := checkFinite("sound_power_level", soundPowerLevel); err != nil {
		return 0, err
	}
	if err := checkPositive("distance", distance); err != nil {
		return 0, err
	}
	if err := checkFinite("start", start); err != nil {
		return 0, err
	}
	if err := checkFinite("end", end); err != nil {
		return 0, err
	}
	if end <= start {
		return 0, invalid("end", "must be greater than start")
	}
	fourPi := T(T(math.Pi) * 4)
	angle := atan2(T(end-start), T(distance+T(start*T(end/distance))))
	head := T(soundPowerLevel + T(10*log10(T(angle/fourPi))))
	return value(T(head - T(10*log10(distance))))
}
