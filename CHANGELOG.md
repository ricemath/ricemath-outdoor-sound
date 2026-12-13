# Changelog

## Unreleased

- Python package `pyrmathoutdoorsound` (`python/`): all 25 functions in `f64` and `f32` through a pyo3 module
  (abi3, CPython 3.11 or later), with the replay of every fixture row with equal bits. Version 0.1.1.
- `CITATION.cff`, `.zenodo.json` and `NOTICE` name the licence of the crate: MIT.

## 0.1.0

First release (the owner publishes; the crate has `publish = false` until then). 25 functions for `f32`
and `f64`, all re-exported at the crate root. `no_std`, no allocation, no unsafe code.

Functions by module:

- `absorption` (ISO 9613-1 equations): `saturation_pressure_ratio`, `molar_concentration_water_vapour`,
  `relaxation_frequency_oxygen`, `relaxation_frequency_nitrogen`, `attenuation_coefficient`.
- `spreading`: `point_source_level`, `divergence_between`, `line_source_level`,
  `finite_line_source_level`.
- `reflection`: `delany_bazley_impedance`, `plane_wave_reflection_coefficient`.
- `ground`: `path_length_difference`, `specular_cos_angle`, `two_ray_excess_attenuation`.
- `barrier`: `barrier_path_difference`, `fresnel_number`, `barrier_attenuation`,
  `kurze_anderson_attenuation`.
- `refraction`: `ray_radius_of_curvature`, `ray_height`, `shadow_zone_distance`.
- `budget` (ISO 9613-2 combination equations, table values from the caller): `receiver_level`,
  `meteorological_correction`, `a_weighted_level`, `ground_attenuation_alternative`.

Also in this release:

- Shared API: the sealed `Float` trait (f32, f64, libm), `Error` with the input checks, and the type
  `Complex`.
- Fixtures for all 25 functions with an mpmath oracle, an independent mpmath route and values of the
  Python package acoustics or numpy; the replay of every fixture row (f64 and f32).
- `docs/validation-report.json` and its gate step; the README table of functions with the measured
  errors.
- Gate with fixture, spec and lint checks (lint standard v1).
- Licence: MIT.
- The equations of ISO 9613-1 and ISO 9613-2 were not checked against the standard text (`PLAN.md`,
  open decisions O1 to O3).
