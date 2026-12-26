# Methods: absorption (src/absorption.rs)

The functions `saturation_pressure_ratio`, `relaxation_frequency_oxygen`, `relaxation_frequency_nitrogen` and
`attenuation_coefficient` are withdrawn (docs/withdrawn.txt): they have no method section here and always return NoValue.

## molar_concentration_water_vapour

Calculates the molar concentration of water vapour h in percent from the relative humidity hr (percent), the
temperature T (K) and the pressure p (Pa).

Equation: `h = hr (psat / pr) (pr / p)`, where `psat / pr` is the saturation vapour pressure over the reference pressure
at T and `pr` is the reference pressure (101 325 Pa in the code).

Source: the relation is published in Rickley and Fleming 1998, eq. 4 (register: read directly). This repository does not copy
its text.

Steps in the code: check hr in [0, 100], T > 0, p > 0 (in this order); compute `(hr * saturation(T)) * (pr / p)` with the
internal helper `saturation`, which is the helper of the withdrawn saturation function; a result that is not finite gives NoValue.
Errors: InvalidInput with the name; NoValue. The range of validity of the published relation is not enforced.
