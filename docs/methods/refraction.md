# Methods: refraction (src/refraction.rs)

Model: the sound speed is linear with height, `c(z) = c0 + g z`, g in 1/s. A ray starts at height 0 with the launch angle
theta above the horizontal. Rays are arcs of circles in this model.

## ray_radius_of_curvature

Calculates the radius of the circular ray: `R = c0 / (|g| cos(theta))` (m).

Derivation: Snell's law for a stratified medium says `cos(phi) / c(z)` is constant along a ray, with phi the angle of the
ray above the horizontal; its value is `cos(theta) / c0`. For a ray element of length dl, `dz = sin(phi) dl` and
`dc = g dz`. Differentiate `cos(phi) = c cos(theta) / c0`: `-sin(phi) dphi = g cos(theta) / c0 dz = g cos(theta) / c0 sin(phi) dl`,
so `dphi / dl = -g cos(theta) / c0`, a constant. The curvature is constant, so the ray is a circle of radius `1 / |dphi / dl|`.

Steps in the code: check c0 > 0, g finite, theta finite with |theta| < pi/2; g = 0 gives NoValue (a straight ray);
return `c0 / (|g| cos(theta))`.

## ray_height

Calculates the ray height at the horizontal distance x: with `s = sin(theta)`, `c = cos(theta)`, `a = g c / c0`, `t = a x - s`,
`z = x (2 s - a x) / (c + sqrt((1 - t)(1 + t)))`.

Derivation: from the constant `dphi / dl = -a` (see above) and `dx = cos(phi) dl`: `d(sin phi) / dx = -a`, so
`sin(phi) = s - a x = -t`. Then `dz / dx = tan(phi) = -t / sqrt(1 - t^2)` (cos phi > 0). Integrating, `z = (sqrt(1 - t^2) - c) / a`,
because `sqrt(1 - t^2) = c` at x = 0. Multiply by `(sqrt(1 - t^2) + c)`: `1 - t^2 - c^2 = a x (2 s - a x)`, which gives the form
above; it does not cancel for a small gradient (a to 0 gives `z = x tan(theta)`).

Steps in the code: check c0 > 0, g finite, theta, x >= 0; compute s, c, a, t, `q = (1 - t)(1 + t)`. A negative q means the ray turns
vertical before x: NoValue. When q is zero, s is zero and `g x` exceeds `c0` (a comparison done exactly with a split product), NoValue as well.
Return `(x (2 s - a x)) / (c + sqrt(q))`.

## shadow_zone_distance

Calculates the start of the shadow zone for an upward bending (g < 0) profile, for a source at height hs and a receiver
at height hr: `H = c0 / (-g)`, `x = sqrt(hs) sqrt(2 H - hs) + sqrt(hr) sqrt(2 H - hr)`.

Derivation: the limiting ray touches the ground (height 0, c0 there) horizontally. By the result above, its radius is
`c0 / |g| = H`, and the circle is `x^2 + (z - H)^2 = H^2` about the touch point. A point of this ray at height h has the
horizontal distance `sqrt(h (2 H - h))` from the touch point, so the source is at that distance on one side and the receiver on the other. The
sum of the two distances is the distance beyond which no direct ray reaches the receiver.

Steps in the code: check hs >= 0, hr >= 0, c0 > 0, g finite; g >= 0 gives NoValue; a height at or above H gives NoValue;
return the sum with the products of square roots (no product under one root, to avoid overflow).
