# Methods: barrier (src/barrier.rs)

Geometry: points are `[x, y]`, y up, one length unit. S is the source, E the barrier edge, R the receiver.

## barrier_path_difference

Calculates the signed path difference `z = +-(|SE| + |ER| - |SR|)` over a thin barrier edge. Positive when the edge is above the line SR.

Source: Boeker and others 2008, eq. 3-34, pp. 90-91 (register: read directly) gives the path difference.

Steps in the code (the code differs in form, not in value): `u = E - S`, `v = R - E`, `a = |u|`, `b = |v|`, `d = |R - S|`,
cross product `cr = ux vy - uy vx`, dot product `dt = ux vx + uy vy`. For `dt > 0` the difference `a + b - d` is computed as
`2 cr (cr / (a b + dt)) / (a + b + d)` (no subtraction of nearly equal lengths); else as `2 (a b - dt) / (a + b + d)`.
The sign is the sign of the side of E relative to SR from `cr` (negative `cr` means above). The identity: `(a + b)^2 - d^2 = 2 (a b - dt)`
and `a b - dt = cr^2 / (a b + dt)`. Checks: all coordinates finite; `rx > sx` (else InvalidInput for `receiver`). NoValue when not finite.

## fresnel_number

Calculates `N = 2 z / lambda` (no unit) from the signed path difference z and the wavelength lambda in the same unit.

Source: Boeker and others 2008, eq. 3-36, pp. 90-91 (read directly). Steps: check z finite and lambda > 0; return `(2 z) / lambda`.
A negative number is returned unchanged. NoValue when not finite.

## barrier_attenuation

Calculates `Dz = 10 log10(3 + (C2 / lambda) C3 z Kmet)` in dB.

Source: 16. BImSchV, Anlage 2 (Schall 03), section 6, Gl. 21 (register: read directly; official text without copyright, UrhG
section 5(1)). Same form and constants as the code; C2, C3 and Kmet are caller inputs. No upper limit is applied.

Steps in the code: check z finite, lambda, C2, C3 > 0, Kmet in (0, 1] (else InvalidInput with the name). `g = (((C2 / lambda) C3) z) Kmet`;
if `3 + g > 0` return `10 log10(3 + g)`, else NoValue.

## kurze_anderson_attenuation

Calculates `5 + 20 log10(s / tanh(s))` dB with `s = sqrt(2 pi N)` for the Fresnel number N >= 0.

Source: Boeker and others 2008, eq. 3-35, pp. 90-91, and the AEDT 3e Technical Manual (FAA 2022), eq. 4-41, p. 206 (both read directly).
Difference to the sources: the manuals also have a branch for N < 0; the code does not have it and returns InvalidInput for N < 0.
Kurze and Anderson 1971 was not read (see-also in the register).

Steps: check N finite and >= 0; for N = 0 return exactly 5; else compute s, `s / tanh(s)` and the result. NoValue when not finite.
