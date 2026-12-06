# ricemath-outdoor-sound

Outdoor sound propagation in Rust for `f32` and `f64`: atmospheric absorption by the equations of
ISO 9613-1 (saturation vapour pressure, molar concentration of water vapour, relaxation frequencies of
oxygen and nitrogen, attenuation coefficient); the level of a point source and of an incoherent line
source; the Delany-Bazley ground impedance and the plane-wave reflection coefficient; the two-ray ground
effect; the path difference over a thin barrier, the Fresnel number and barrier attenuations; rays and
the shadow zone of a linear sound speed profile; and the combination equations of the ISO 9613-2 method.
`no_std`, no allocation, no unsafe code, results bit-identical on every platform (all transcendental
math through `libm`).

## Status: started, nothing published

The repository is seeded: the shared API, the absorption functions, the oracle fixtures of every planned
function and the gate. The SkyBuild factory writes the other functions row by row (`PLAN.md`). Nothing
is on crates.io; the crate has `publish = false`.

Every function is checked against an mpmath oracle at 60 digits (two independent calculations that must
agree), against the Python package acoustics or numpy in float64, and by properties. Each tolerance is
measured for the stated method and is tight enough that the textbook forms fail where they overflow or
cancel (a two-ray path difference at long range, a barrier edge near the line of sight, a far line
segment, a nearly straight ray, a frequency whose square overflows `f32`).

```rust
use ricemath_outdoor_sound::attenuation_coefficient;

// 1 kHz, 20 degrees C, 50 percent relative humidity, 1 atm.
let alpha = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap(); // 0.00466 dB/m
```

Units: SI (hertz, kelvin, pascal, metre, metre per second, radian); relative humidity in percent; levels
and attenuations in decibels.

## Equations only: not a substitute for the standards

This crate implements equations. It copies no text, table or figure of a standard: every value of a
table (for example the coefficients of the barrier equation, the meteorological constant `C0`, the band
corrections) is an input that the caller takes from the standard. The equations of ISO 9613-1 and
ISO 9613-2 were not checked against the standard text in this release (`PLAN.md`, open decisions). The
results are not a substitute for the judgement of a qualified engineer.

## Functions

All 25 functions are re-exported at the crate root and work for `f32` and `f64`. The last two columns
give the largest measured error of the fixture replay (`docs/validation-report.json`) in units of
`eps * scale`, and the bound `k` that the test enforces (`PLAN.md`, point C8). The stated range is the
input range of the spec in `spec/`: outside it a function returns `Error::InvalidInput` (the name of
the argument) or `Error::NoValue`. The range of validity that a standard or a paper states was not
read: the caller checks it.

| Function | Gives | Stated range | f64 error / bound | f32 error / bound |
|---|---|---|---|---|
| `saturation_pressure_ratio` | saturation vapour pressure ratio (ISO 9613-1) | temperature, pressure finite and > 0 | 0.899 / 16 | 0.614 / 16 |
| `molar_concentration_water_vapour` | molar concentration of water vapour, percent | humidity in [0, 100] percent; temperature, pressure > 0 | 0.843 / 16 | 0.571 / 16 |
| `relaxation_frequency_oxygen` | relaxation frequency of oxygen, Hz | molar concentration >= 0; pressure > 0 | 0.338 / 16 | 0.206 / 16 |
| `relaxation_frequency_nitrogen` | relaxation frequency of nitrogen, Hz | molar concentration >= 0; temperature, pressure > 0 | 0.745 / 16 | 0.337 / 16 |
| `attenuation_coefficient` | pure-tone atmospheric attenuation, dB/m | frequency, temperature, pressure > 0; humidity in [0, 100] percent | 1.228 / 16 | 0.850 / 16 |
| `point_source_level` | level of a point source with a directivity factor | levels finite; directivity factor, distance > 0 | 0.524 / 16 | 0.448 / 16 |
| `divergence_between` | spreading difference between two distances, dB | distances finite and > 0 | 0.000 / 16 | 0.145 / 16 |
| `line_source_level` | level of an incoherent infinite line source | level finite; distance > 0 | 0.000 / 16 | 0.342 / 16 |
| `finite_line_source_level` | level of a finite line segment | start finite; end > start; distance > 0 | 0.636 / 16 | 0.495 / 16 |
| `delany_bazley_impedance` | normalized impedance of a porous ground | frequency, flow resistivity finite and > 0 | 0.359 / 16 | 0.547 / 16 |
| `plane_wave_reflection_coefficient` | plane-wave reflection coefficient of a locally reacting surface | impedance real part >= 0; cos of angle in [0, 1] | 0.463 / 16 | 0.439 / 16 |
| `path_length_difference` | reflected minus direct path over flat ground | heights >= 0; distance > 0 | 0.182 / 16 | 0.216 / 16 |
| `specular_cos_angle` | cosine of the angle of incidence of the reflected ray | heights >= 0; distance > 0 | 0.500 / 16 | 0.259 / 16 |
| `two_ray_excess_attenuation` | excess attenuation of two rays, caller reflection coefficient | heights >= 0; distance, wavenumber > 0 | 0.980 / 16 | 0.863 / 16 |
| `barrier_path_difference` | signed path difference over a thin barrier edge | points finite; receiver x > source x | 0.159 / 16 | 0.182 / 16 |
| `fresnel_number` | Fresnel number | path difference finite; wavelength > 0 | 0.000 / 16 | 0.086 / 16 |
| `barrier_attenuation` | barrier attenuation, ISO 9613-2 form, caller coefficients | wavelength, `c2`, `c3` > 0; meteorological factor in (0, 1] | 0.759 / 16 | 0.580 / 16 |
| `kurze_anderson_attenuation` | Kurze-Anderson approximation of the Maekawa curve | Fresnel number >= 0 | 0.857 / 16 | 1.473 / 16 |
| `ray_radius_of_curvature` | radius of a ray in a linear sound speed profile | sound speed > 0; gradient not 0 | 0.316 / 16 | 0.165 / 16 |
| `ray_height` | ray height at a horizontal distance | sound speed > 0; abs(launch angle) < pi/2; distance >= 0 | 0.333 / 16 | 0.272 / 16 |
| `shadow_zone_distance` | distance to the shadow zone, upward refraction | sound speed > 0; gradient < 0; heights >= 0 | 0.564 / 16 | 0.348 / 16 |
| `receiver_level` | level at the receiver (ISO 9613-2 combination) | levels, corrections finite | 0.000 / 16 | 0.100 / 16 |
| `meteorological_correction` | meteorological correction, caller `C0` | `c0`, heights >= 0; distance > 0 | 0.094 / 16 | 0.224 / 16 |
| `a_weighted_level` | A-weighted level from band levels and corrections | band levels not empty; same length corrections | 0.376 / 16 | 0.165 / 16 |
| `ground_attenuation_alternative` | alternative ground attenuation (ISO 9613-2 form) | heights >= 0; distance > 0 | 0.833 / 16 | 0.711 / 16 |

## Related crate

`ricemath-acoustics` gives decibel arithmetic, bands, frequency weightings and room acoustics. The two
crates do not depend on each other.

## Licence

MIT OR Apache-2.0. See `NOTICE` for the third-party material used to design and check it.
