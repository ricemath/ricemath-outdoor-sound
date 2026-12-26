# Methods: reflection (src/reflection.rs)

## delany_bazley_impedance

Calculates the normalized surface impedance of a fibrous absorbent material from the frequency f (Hz) and the flow
resistivity sigma (Pa s / m^2).

Equation as coded: `x = 1000 f / sigma`, `Z = 1 + 9.08 x^(-0.75) - i 11.9 x^(-0.73)`, time convention `exp(+i omega t)`.

Source: the model is a fit of measured data of Delany and Bazley (1970). The paper was not read, so the work has
`read: none` and `locator: "missing"` in the register, and the function is in docs/missing-citations.txt. Fitted
coefficients cannot be derived. The valid range of the fit is not enforced.

Steps in the code: check f > 0, sigma > 0; compute x, the two powers with `powf`, and return the pair; a part that
is not finite gives NoValue.

## plane_wave_reflection_coefficient

Calculates the reflection coefficient of a plane wave at a locally reacting surface of normalized impedance Z for the
angle psi from the normal, with `c = cos(psi)`: `R = (Z c - 1) / (Z c + 1)`.

Derivation: (1) A locally reacting surface has a ratio of pressure to the normal particle velocity, `Z rho c0`, that
depends on the local state only. (2) The incident wave has the pressure `exp(-i k (x sin psi - z cos psi))` and the reflected wave
`R exp(-i k (x sin psi + z cos psi))`, z being the height above the surface. (3) The normal particle velocity follows
from the momentum equation: its z part is `-(c / (rho c0)) (incident - reflected)` at z = 0, with the sign for the
direction of the normal into the surface. (4) The boundary condition `p = Z rho c0 u` at z = 0 gives
`1 + R = Z c (1 - R)`, so `R = (Z c - 1) / (Z c + 1)`.

Steps in the code: check Re(Z) >= 0, Im(Z) finite, c in [0, 1]. With `a = Re(Z) c`, `b = Im(Z) c`, `p = a - 1`, `q = a + 1`,
the complex division `(p + i b) / (q + i b)` is done by Smith's method: when `|q| >= |b|`, `r = b / q`,
`t = q + b r`, result `((p + b r) / t, (b - p r) / t)`; else `r = q / b`, `t = q r + b`, result `((p r + b) / t, (b r - p) / t)`.
This avoids overflow of the denominator. A part that is not finite gives NoValue.
