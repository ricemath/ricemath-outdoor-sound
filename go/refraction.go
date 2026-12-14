package outdoorsound

import "math"

// RayRadiusOfCurvature is the circular ray radius c0 / (|g| cos(theta)), in metres.
// sound_speed is finite and above 0 (m/s), gradient is finite (1/s), launch_angle is finite in radians with |theta| < pi/2.
// InvalidInputError names the first invalid input in argument order; NoValueError means a zero gradient or a non-finite result.
func RayRadiusOfCurvature[T Float](soundSpeed T, gradient T, launchAngle T) (T, error) {
	if err := checkPositive("sound_speed", soundSpeed); err != nil {
		return 0, err
	}
	if err := checkFinite("gradient", gradient); err != nil {
		return 0, err
	}
	if err := checkLaunchAngle(launchAngle); err != nil {
		return 0, err
	}
	if gradient == 0 {
		return 0, noValue("a straight ray has no finite radius")
	}
	return value(T(soundSpeed / T(abs(gradient)*cos(launchAngle))))
}

// RayHeight is the ray height above its launch point, in metres: with s = sin(theta), c = cos(theta), a = g c / c0,
// t = a x - s, the height is x (2 s - a x) / (c + sqrt((1 - t)(1 + t))).
// InvalidInputError names the first invalid of sound_speed (above 0), gradient (finite), launch_angle (|theta| < pi/2)
// and distance (at least 0); NoValueError means the ray turns vertical before the distance, or a non-finite result.
func RayHeight[T Float](soundSpeed T, gradient T, launchAngle T, distance T) (T, error) {
	if err := checkPositive("sound_speed", soundSpeed); err != nil {
		return 0, err
	}
	if err := checkFinite("gradient", gradient); err != nil {
		return 0, err
	}
	if err := checkLaunchAngle(launchAngle); err != nil {
		return 0, err
	}
	if err := checkNonNegative("distance", distance); err != nil {
		return 0, err
	}
	s, c := sin(launchAngle), cos(launchAngle)
	a := T(T(gradient*c) / soundSpeed)
	t := T(T(a*distance) - s)
	q := T(T(1-t) * T(1+t))
	if q < 0 || (q == 0 && s == 0 && exceedsRadius(abs(gradient), distance, soundSpeed)) {
		return 0, noValue("the ray turns vertical before the distance")
	}
	num := T(distance * T(T(2*s)-T(a*distance)))
	return value(T(num / T(c+sqrt(q))))
}

// exceedsRadius compares the exact product g x with c0 when the discriminant rounds to zero.
func exceedsRadius[T Float](gradient, distance, speed T) bool {
	g, ge := normalized(gradient)
	x, xe := normalized(distance)
	c, ce := normalized(speed)
	exponent := ge + xe
	if exponent > ce {
		return true
	}
	if exponent < ce-1 {
		return false
	}
	if exponent < ce {
		c = T(c * 2)
	}
	product := T(g * x)
	if product != c {
		return product > c
	}
	splitter := T(134217729.0)
	if is32[T]() {
		splitter = T(4097.0)
	}
	gh, gl := split(g, splitter)
	xh, xl := split(x, splitter)
	r := T(T(T(T(gh*xh)-product)+T(gh*xl))+T(gl*xh)) + T(gl*xl)
	return r > 0
}

// split gives the high part and the low part of v (Veltkamp split).
func split[T Float](v, splitter T) (T, T) {
	s := T(splitter * v)
	h := T(s - T(s-v))
	return h, T(v - h)
}

// normalized gives the significand in [1, 2) and the binary exponent of a positive finite value.
func normalized[T Float](v T) (T, int) {
	e := 0
	for v >= 2 {
		v = T(v * 0.5)
		e++
	}
	for v < 1 {
		v = T(v * 2)
		e--
	}
	return v, e
}

// ShadowZoneDistance is the start of the shadow zone for upward refraction, in metres:
// sqrt(hs) sqrt(2 H - hs) + sqrt(hr) sqrt(2 H - hr), H = c0 / (-g).
// InvalidInputError names the first invalid of source_height, receiver_height (at least 0), sound_speed (above 0)
// and gradient (finite); NoValueError means a gradient of 0 or more, a height at or above H, or a non-finite result.
func ShadowZoneDistance[T Float](sourceHeight T, receiverHeight T, soundSpeed T, gradient T) (T, error) {
	if err := checkNonNegative("source_height", sourceHeight); err != nil {
		return 0, err
	}
	if err := checkNonNegative("receiver_height", receiverHeight); err != nil {
		return 0, err
	}
	if err := checkPositive("sound_speed", soundSpeed); err != nil {
		return 0, err
	}
	if err := checkFinite("gradient", gradient); err != nil {
		return 0, err
	}
	if gradient >= 0 {
		return 0, noValue("a shadow zone requires a negative gradient")
	}
	hh := T(soundSpeed / -gradient)
	if sourceHeight >= hh || receiverHeight >= hh {
		return 0, noValue("heights must be below the zero sound speed height")
	}
	first := T(sqrt(sourceHeight) * sqrt(T(T(2*hh)-sourceHeight)))
	second := T(sqrt(receiverHeight) * sqrt(T(T(2*hh)-receiverHeight)))
	return value(T(first + second))
}

// checkLaunchAngle checks that the angle is finite with |angle| < pi/2, using the pi of T.
func checkLaunchAngle[T Float](angle T) error {
	if err := checkFinite("launch_angle", angle); err != nil {
		return err
	}
	if abs(angle) >= T(T(math.Pi)*0.5) {
		return invalid("launch_angle", "absolute value must be less than pi/2")
	}
	return nil
}
