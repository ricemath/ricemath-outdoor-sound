# Methods: spreading (src/spreading.rs)

Levels are in dB. Power levels are re 1 pW, pressure levels re 20 micropascal. The step "air impedance 400 rayl" in
the code comments turns a power level into a pressure level with the constant -11 dB (see below).

## point_source_level

Calculates the pressure level at distance r from a point source of power level Lw and directivity factor Q.

Equation: `Lp = Lw + 10 log10(Q / (4 pi)) - 20 log10(r)` (dB; Lw in dB, Q without unit, r in metres).

Derivation from stated starting equations. (1) A source of power W radiates intensity `I = W Q / (4 pi r^2)` at distance r
in free space (energy spread over a sphere, scaled by the directivity factor). (2) For a plane or far spherical wave,
`I = p^2 / (rho c)`, and `rho c` is 400 rayl for the reference conditions. (3) `Lw = 10 log10(W / 1e-12)` and
`Lp = 10 log10(p^2 / (20e-6)^2)`. With `1e-12 / (400 (20e-6)^2) = 1` the two references cancel, so `Lp = 10 log10(I / 1e-12)`
= `Lw + 10 log10(Q / (4 pi r^2))` = the equation above.

Steps in the code: check Lw finite, Q > 0, r > 0 (in this order); compute `(Lw + 10 log10(Q / (4 pi))) - 20 log10(r)`;
a result that is not finite gives NoValue. Errors: InvalidInput with the name of the input; NoValue.

## divergence_between

Calculates the level drop when the distance changes from r0 to r: `20 log10(r / r0)` dB.

Derivation: from the point source equation above, `Lp(r) - Lp(r0) = -20 log10(r) + 20 log10(r0)`, so the drop from r0 to r is
`20 log10(r / r0)`.

Steps in the code: check r0 > 0, r > 0. The ratio r / r0 is used when it is finite and at least the smallest positive
number of the type; else the difference `log10(r) - log10(r0)` is used, so that the ratio cannot overflow or underflow.
Errors: InvalidInput, NoValue.

## line_source_level

Calculates the pressure level at the perpendicular distance d from an infinite line of incoherent sources with power
level Lw' per metre: `Lp = Lw' - 10 log10(4 d)`.

Derivation: (1) a length element dy of the line has power W' dy and, as a point source with Q = 1 at the distance
`r = sqrt(d^2 + y^2)`, gives the intensity `W' dy / (4 pi r^2)`. (2) The sources are incoherent, so the intensities add:
`I = W' / (4 pi) * integral(dy / (d^2 + y^2))` over y from -infinity to +infinity. The integral is `pi / d`, so
`I = W' / (4 d)`. (3) With the references of the point source derivation, `Lp = Lw' - 10 log10(4 d)`.

Steps in the code: check Lw' finite and d > 0; compute `Lw' - 10 (log10(d) + log10(4))`. Errors: InvalidInput, NoValue.

## finite_line_source_level

Calculates the pressure level beside a straight segment of incoherent sources from position `start` to `end` along the
line (measured from the perpendicular foot), at the perpendicular distance d: `Lp = Lw' + 10 log10(dth / (4 pi d))`
with `dth = atan(end / d) - atan(start / d)`.

Derivation: as for the infinite line, but the integral runs from start to end:
`integral(dy / (d^2 + y^2)) = (1 / d) (atan(end / d) - atan(start / d))`, so `I = W' dth / (4 pi d)`, and the equation follows.

Steps in the code: check Lw', start and end finite, d > 0, and `end > start` (else InvalidInput for `end`). The angle
`dth` is `atan2(end - start, d + start * (end / d))`, which is the difference of the two arctangents without
cancellation (the identity `atan a - atan b = atan2(a - b, 1 + a b)` with a = end / d, b = start / d, scaled by d).
Then `Lw' + 10 log10(dth / (4 pi)) - 10 log10(d)`. As the segment grows to both sides dth tends to pi and the result
tends to the infinite line level. Errors: InvalidInput, NoValue.
