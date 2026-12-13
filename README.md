# ricemath-outdoor-sound

This crate calculates how sound travels outdoors, for Rust programs that use `f32` or `f64`.
It is for engineers and programmers who model noise from a source to a receiver.
It gives atmospheric absorption by the equations of ISO 9613-1 and the combination equations of the ISO 9613-2 method.
It also gives source spreading, ground impedance and reflection, the two-ray ground effect, barriers and refraction.

- `no_std` (turn off the default feature `std`).
- No allocation and no unsafe code.
- Generic over `f32` and `f64`.
- The same bits on every platform: all transcendental math goes through `libm`.
- One dependency: `libm`.

## Install

```sh
cargo add ricemath-outdoor-sound
```

Or add this line to the `[dependencies]` table of your `Cargo.toml`:

```toml
ricemath-outdoor-sound = "0.1"
```

For `no_std`, use `ricemath-outdoor-sound = { version = "0.1", default-features = false }`.

## Example

```rust
use ricemath_outdoor_sound::attenuation_coefficient;

// 1 kHz, 20 degrees C, 50 percent relative humidity, 1 atm.
let alpha = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap(); // 0.00466 dB/m
```

Units are SI: hertz, kelvin, pascal, metre, metre per second and radian.
Relative humidity is in percent. Levels and attenuations are in decibels.

## What you can calculate

Each module has its own page in the API documentation. The crate root re-exports all 25 functions.

- `absorption`: the saturation vapour pressure, the molar concentration of water vapour, the relaxation
  frequencies of oxygen and nitrogen, and the attenuation coefficient (ISO 9613-1).
- `spreading`: the level of a point source, of an incoherent infinite line source and of a finite line segment.
- `reflection`: the Delany-Bazley ground impedance and the plane-wave reflection coefficient.
- `ground`: the path difference and the excess attenuation of the two-ray ground effect.
- `barrier`: the path difference over a thin barrier, the Fresnel number and two barrier attenuations.
- `refraction`: the rays of a linear sound speed profile and the distance to the shadow zone.
- `budget`: the combination equations of the ISO 9613-2 method.

## Functions

All 25 functions work for `f32` and `f64`.
The "Stated range" column gives the input range of the spec of each function.
Outside this range, a function returns `Error::InvalidInput` (with the name of the argument) or `Error::NoValue`.
The crate does not check the range of validity that a standard or a paper states. The caller checks it.

The last two columns give the largest measured error of the fixture replay (`docs/validation-report.json` in the repository), in units of `eps * scale`.
Each column also gives the bound `k` that the test enforces.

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

## Accuracy and validation

Each function is checked in three ways:

- Against an mpmath oracle at 60 digits. Two independent calculations must agree.
- Against the Python package acoustics or numpy in float64.
- By properties.

The tolerance of each function is measured for the method that it uses.
Each tolerance is tight. The textbook forms fail where they overflow or cancel.
Examples are a two-ray path difference at long range, a barrier edge near the line of sight, a far line segment,
a nearly straight ray, and a frequency whose square overflows `f32`.

## Related crate

`ricemath-acoustics` gives decibel arithmetic, bands, frequency weightings and room acoustics.
The two crates do not depend on each other.

## Other languages

### Python

The repository of this crate also contains the Python package `pyrmathoutdoorsound` over the Rust core.
It gives all 25 functions in double and single precision.
Status: complete, not yet published. See [docs/python.md](docs/python.md).

## Citations and licence

This crate implements equations only. It copies no text, table or figure of a standard.
The caller takes each value of a table from the standard.
Examples are the coefficients of the barrier equation, the meteorological constant `C0` and the band corrections.
The equations of ISO 9613-1 and ISO 9613-2 were not checked against the standard text in this release.
The results do not replace the judgement of a qualified engineer.

The licence is MIT. See `LICENSE-MIT`.
`NOTICE` lists the third-party material used to design and check the crate. `CITATION.cff` tells how to cite it.
