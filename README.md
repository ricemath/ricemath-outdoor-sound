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

The release row fills this table (function, what it gives, stated range, measured agreement).

## Related crate

`ricemath-acoustics` gives decibel arithmetic, bands, frequency weightings and room acoustics. The two
crates do not depend on each other.

## Licence

MIT OR Apache-2.0. See `NOTICE` for the third-party material used to design and check it.
