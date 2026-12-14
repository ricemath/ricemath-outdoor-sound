package outdoorsound

import "math"

// ReceiverLevel is (soundPowerLevel + directivityCorrection) - sum(attenuations) dB, summed in slice order; empty is valid.
// InvalidInputError names the first non-finite argument (attenuations for a slice element); NoValueError means a non-finite result.
func ReceiverLevel[T Float](soundPowerLevel T, directivityCorrection T, attenuations []T) (T, error) {
	if err := firstErr(checkFinite("sound_power_level", soundPowerLevel), checkFinite("directivity_correction", directivityCorrection)); err != nil {
		return 0, err
	}
	for _, a := range attenuations {
		if err := checkFinite("attenuations", a); err != nil {
			return 0, err
		}
	}
	var sum T
	for _, a := range attenuations {
		sum += a
	}
	return value((soundPowerLevel + directivityCorrection) - sum)
}

// MeteorologicalCorrection is zero for d <= 10 (hs + hr), else c0 (1 - 10 (hs + hr) / d) dB; lengths are metres.
// InvalidInputError names the first non-finite/negative c0 or height, or non-positive/non-finite distance.
// NoValueError means a non-finite result.
func MeteorologicalCorrection[T Float](c0 T, sourceHeight T, receiverHeight T, distance T) (T, error) {
	if err := firstErr(checkNonNegative("c0", c0), checkNonNegative("source_height", sourceHeight), checkNonNegative("receiver_height", receiverHeight), checkPositive("distance", distance)); err != nil {
		return 0, err
	}
	m := 10 * (sourceHeight + receiverHeight)
	if distance <= m {
		return value(T(0))
	}
	return value(c0 * (1 - m/distance))
}

// AWeightedLevel is 10 log10(sum(10^((L_j + A_j) / 10))) dB, with caller corrections and a scaled sum.
// InvalidInputError names empty/non-finite band_levels, then a_corrections for unequal lengths or non-finite values.
// NoValueError means a non-finite result.
func AWeightedLevel[T Float](bandLevels []T, aCorrections []T) (T, error) {
	if len(bandLevels) == 0 {
		return 0, invalid("band_levels", "must not be empty")
	}
	for _, level := range bandLevels {
		if err := checkFinite("band_levels", level); err != nil {
			return 0, err
		}
	}
	if len(aCorrections) != len(bandLevels) {
		return 0, invalid("a_corrections", "must match the number of band levels")
	}
	for _, correction := range aCorrections {
		if err := checkFinite("a_corrections", correction); err != nil {
			return 0, err
		}
	}
	m := T(math.Inf(-1))
	for i, level := range bandLevels {
		m = fmax(m, level+aCorrections[i])
	}
	var sum T
	for i, level := range bandLevels {
		sum += exp10((level + aCorrections[i] - m) / 10)
	}
	return value(m + T(10*log10(sum)))
}

// GroundAttenuationAlternative is max(0, 4.8 - (2 hm / d) (17 + 300 / d)) dB; lengths are metres.
// InvalidInputError names the first non-finite/negative mean_height or non-finite/non-positive distance.
// NoValueError means a non-finite result.
func GroundAttenuationAlternative[T Float](meanHeight T, distance T) (T, error) {
	if err := firstErr(checkNonNegative("mean_height", meanHeight), checkPositive("distance", distance)); err != nil {
		return 0, err
	}
	g := T(4.8) - T(((2*meanHeight)/distance)*(17+300/distance))
	if g > 0 {
		return value(g)
	}
	return value(T(0))
}
