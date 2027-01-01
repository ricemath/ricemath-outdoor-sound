# Methods: budget (src/budget.rs)

`meteorological_correction` is withdrawn (docs/withdrawn.txt): no method section; it returns NoValue.

## receiver_level

Calculates `L = Lw + Dc - sum(A)` in dB from the sound power level Lw, the directivity correction Dc and the attenuation terms A (a slice, may be empty).

Source: 16. BImSchV, Anlage 2 (Schall 03), section 6, Gl. 10 and 29 (register: read directly; official text without copyright).
Steps: check Lw, Dc and each A finite (the name `attenuations` for a term); add the terms in the order given; return `(Lw + Dc) - sum`. NoValue when not finite.

## a_weighted_level

Calculates `LA = 10 log10(sum_j 10^((L_j + A_j) / 10))` in dB from band levels L and caller A corrections.

Source: Commission Directive (EU) 2015/996, eq. 2.1.1 (register: read directly; CC BY 4.0).
Steps in the code: bands not empty; lengths equal; all values finite (checked in the order `band_levels`, length of `a_corrections`, `a_corrections`).
`m` is the largest `L_j + A_j`; the sum is `sum 10^((L_j + A_j - m) / 10)` and the result `m + 10 log10(sum)`. This is the same value as the
equation, without overflow at high levels. NoValue when not finite.

## ground_attenuation_alternative

Calculates `Ag = max(0, 4.8 - (2 hm / d) (17 + 300 / d))` in dB from the mean height hm and the distance d (m).

Source: 16. BImSchV, Anlage 2 (Schall 03), section 6, Gl. 14 (register: read directly; official text without copyright). Same form and constants as the code.
Steps: check hm >= 0 and d > 0; compute `4.8 - ((2 hm) / d) (17 + 300 / d)`; a negative or zero value is replaced by 0. NoValue when not finite.

## a_weighted_level_u

For `E_j = 10^((L_j + A_j)/10)` and `S = sum E_j`, differentiating
`10 log10 S` gives `dLA/dL_j = dLA/dA_j = E_j/S`: the logarithm and
exponential factors cancel. Independent uncertainties therefore give
`u(LA)^2 = sum (E_j/S)^2 (u(L_j)^2 + u(A_j)^2)`.

The nominal value comes directly from `a_weighted_level` after copying measured
values into caller work space. Slopes use a maximum-shifted energy sum in f64;
`libm::hypot` accumulates contributions without squaring large uncertainties.
The same finite-input and matching-length rules apply as for the plain call.
Short work space or a standard deviation outside the result type is unavailable.
This is first-order propagation for independent inputs; correlations are not represented.
