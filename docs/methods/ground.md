# Methods: ground (src/ground.rs)

Lengths in one unit chosen by the caller. hs is the source height, hr the receiver height, d the horizontal distance.

## path_length_difference

Calculates the difference `delta = r2 - r1` between the path of the ray reflected at flat ground and the direct path.

Equation: `r1 = sqrt(d^2 + (hs - hr)^2)`, `r2 = sqrt(d^2 + (hs + hr)^2)`, `delta = r2 - r1`.

Derivation: the image source lies at the height -hs, so the reflected path has the length of the line from the image to
the receiver, `r2`. The direct path is `r1`. Then `r2^2 - r1^2 = 4 hs hr`, so `delta = (r2^2 - r1^2) / (r2 + r1)
= 4 hs hr / (r1 + r2)`. The quotient form does not subtract nearly equal lengths.

Steps in the code: check hs >= 0, hr >= 0, d > 0 (in this order); compute r1 and r2 with `hypot`; return
`4 hs (hr / (r1 + r2))`. Errors: InvalidInput with the name; NoValue when the result is not finite. For hs = 0 the result is exactly 0.

## specular_cos_angle

Calculates the cosine of the angle between the reflected ray and the ground normal.

Equation: `cos(psi) = (hs + hr) / sqrt(d^2 + (hs + hr)^2)`.

Derivation: by the image source construction the reflected ray is the straight line from the image (at -hs) to the
receiver. Its vertical extent is hs + hr and its horizontal extent d, so the cosine of its angle to the vertical is the
vertical extent over the length of the line.

Steps in the code: same input checks as above; `sum = hs + hr`; return `sum / hypot(d, sum)`. Errors: InvalidInput; NoValue.

## two_ray_excess_attenuation

Calculates the level change of the sum of the direct and the ground-reflected spherical wave, relative to the direct wave,
as an attenuation in dB (positive means a lower level).

Equation: `A = -10 log10 |1 + Q (r1 / r2) exp(-i k delta)|^2`, with the wavenumber k in rad per length unit and the
caller coefficient Q (complex, from `plane_wave_reflection_coefficient` or any other source), time convention `exp(+i omega t)`.

Derivation: (1) a spherical wave from a point source has the pressure `p = exp(-i k r) / r` (up to a constant factor).
(2) By the image source construction the reflected wave is a spherical wave from the image source with the extra factor Q:
`p = exp(-i k r1) / r1 + Q exp(-i k r2) / r2`. (3) Divide by the direct wave: `1 + Q (r1 / r2) exp(-i k (r2 - r1))`.
(4) The level change is `20 log10` of the modulus, and the attenuation is its negative: `-10 log10` of the squared modulus.

Steps in the code: check hs >= 0, hr >= 0, d > 0, k > 0 and both parts of Q finite. Compute r1, r2 and
`delta = 4 hs (hr / (r1 + r2))`; `rho = r1 / r2`, `phi = k delta`; `w = rho Q exp(-i phi)` with
`wr = rho (Qr cos(phi) + Qi sin(phi))` and `wi = rho (Qi cos(phi) - Qr sin(phi))`. The squared modulus of `1 + w` is
`1 + u` with `u = 2 wr + wr^2 + wi^2`. For `u > -1/2` the code uses `-(10 / ln 10) ln_1p(u)` (no cancellation near u = 0);
else `-10 log10((1 + wr)^2 + wi^2)`. NoValue when the result is not finite (for example a total cancellation, where
the level is minus infinity). Q = 0 gives exactly 0 dB.
