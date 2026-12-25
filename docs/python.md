# Python package

The package `pyrmathoutdoorsound` gives the 25 functions of the crate to Python programs.

## Install

```sh
pip install pyrmathoutdoorsound
```

The package supports CPython 3.11 and later versions (`requires-python = ">=3.11"`).
See [the install guide](python-install.md) and [the wheel notes](python-wheels.md).
See [the notes for Python users](python-notes.md) for number types, errors and threads.

## Package contents

maturin builds the package in `python/` as one abi3 wheel for each platform.
The wheel holds the pyo3 module `pyrmathoutdoorsound._native_pyo3` and the Python files of the package.
The module calls the Rust crate directly, so the package needs no C library.

## API

Each function has a double precision name and a single precision name with the suffix `_f32`.
The names and the order of the arguments are those of the Rust functions.
You can pass each argument by position or by name. No argument has a default.

| Python functions | Arguments | Result | Meaning |
|---|---|---|---|
| `saturation_pressure_ratio`, `saturation_pressure_ratio_f32` | `temperature` | `float` | saturation vapour pressure of water divided by the reference pressure Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `molar_concentration_water_vapour`, `molar_concentration_water_vapour_f32` | `relative_humidity`, `temperature`, `pressure` | `float` | molar concentration of water vapour, in percent |
| `relaxation_frequency_oxygen`, `relaxation_frequency_oxygen_f32` | `molar_concentration`, `pressure` | `float` | relaxation frequency of oxygen, in hertz Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `relaxation_frequency_nitrogen`, `relaxation_frequency_nitrogen_f32` | `molar_concentration`, `temperature`, `pressure` | `float` | relaxation frequency of nitrogen, in hertz Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `attenuation_coefficient`, `attenuation_coefficient_f32` | `frequency`, `temperature`, `relative_humidity`, `pressure` | `float` | pure-tone atmospheric attenuation coefficient, in decibels per metre Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `point_source_level`, `point_source_level_f32` | `sound_power_level`, `directivity_factor`, `distance` | `float` | sound pressure level of a point source, in decibels |
| `divergence_between`, `divergence_between_f32` | `reference_distance`, `distance` | `float` | spreading difference between two distances, in decibels |
| `line_source_level`, `line_source_level_f32` | `sound_power_level`, `distance` | `float` | sound pressure level of an infinite incoherent line source, in decibels |
| `finite_line_source_level`, `finite_line_source_level_f32` | `sound_power_level`, `distance`, `start`, `end` | `float` | sound pressure level of a finite incoherent line segment, in decibels |
| `path_length_difference`, `path_length_difference_f32` | `source_height`, `receiver_height`, `distance` | `float` | reflected path minus the direct path over flat ground |
| `specular_cos_angle`, `specular_cos_angle_f32` | `source_height`, `receiver_height`, `distance` | `float` | cosine of the angle of incidence of the reflected ray |
| `fresnel_number`, `fresnel_number_f32` | `path_difference`, `wavelength` | `float` | Fresnel number of a path difference |
| `barrier_attenuation`, `barrier_attenuation_f32` | `path_difference`, `wavelength`, `c2`, `c3`, `meteorological_factor` | `float` | barrier attenuation in the form of ISO 9613-2, in decibels |
| `kurze_anderson_attenuation`, `kurze_anderson_attenuation_f32` | `fresnel_number` | `float` | Kurze-Anderson barrier attenuation, in decibels |
| `ray_radius_of_curvature`, `ray_radius_of_curvature_f32` | `sound_speed`, `gradient`, `launch_angle` | `float` | radius of a ray in a linear sound speed profile, in metres |
| `ray_height`, `ray_height_f32` | `sound_speed`, `gradient`, `launch_angle`, `distance` | `float` | height of a ray above its launch point, in metres |
| `shadow_zone_distance`, `shadow_zone_distance_f32` | `source_height`, `receiver_height`, `sound_speed`, `gradient` | `float` | distance to the shadow zone for upward refraction, in metres |
| `meteorological_correction`, `meteorological_correction_f32` | `c0`, `source_height`, `receiver_height`, `distance` | `float` | meteorological correction, in decibels Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `ground_attenuation_alternative`, `ground_attenuation_alternative_f32` | `mean_height`, `distance` | `float` | ground attenuation of the alternative method, in decibels |
| `delany_bazley_impedance`, `delany_bazley_impedance_f32` | `frequency`, `flow_resistivity` | `complex` | normalized Delany-Bazley impedance of porous ground |
| `plane_wave_reflection_coefficient`, `plane_wave_reflection_coefficient_f32` | `impedance`, `cos_angle` | `complex` | plane-wave reflection coefficient of a locally reacting surface |
| `two_ray_excess_attenuation`, `two_ray_excess_attenuation_f32` | `source_height`, `receiver_height`, `distance`, `wavenumber`, `reflection` | `float` | excess attenuation of a direct and a reflected ray, in decibels |
| `barrier_path_difference`, `barrier_path_difference_f32` | `source`, `edge`, `receiver` | `float` | signed path difference over a thin barrier edge |
| `receiver_level`, `receiver_level_f32` | `sound_power_level`, `directivity_correction`, `attenuations` | `float` | level at the receiver, in decibels |
| `a_weighted_level`, `a_weighted_level_f32` | `band_levels`, `a_corrections` | `float` | A-weighted level of band levels, in decibels |
A point argument (`source`, `edge`, `receiver`) is a pair `(x, y)` with `y` up.
The arguments `attenuations`, `band_levels` and `a_corrections` are iterables of numbers.
The arguments `impedance` and `reflection` are `complex` numbers. A real number is also accepted.

Other public names:

| Name | Meaning |
|---|---|
| `OutdoorSoundError` | Base class of every error |
| `InvalidInputError` | An argument is not valid. Also a `ValueError` |
| `NoValueError` | The quantity has no finite value. Also an `ArithmeticError` |
| `NearLimitWarning` | A `UserWarning`: an input is near its limit or a corner of the formula |
| `UncertainInputError` | A `TypeError`: an uncertain number is given where none is accepted (an array element) |
| `__version__` | The version of the Rust crate |

## Example

Run [python/examples/example.py](../python/examples/example.py). It prints these lines:

<!-- expected output of python/examples/example.py -->
```text
water vapour: 1.6143 percent molar
point source: 49.0079 dB
reflection: 0.7607 at -2.8335 rad
ground effect: 12.3483 dB
barrier: 10.3003 dB for N = 0.4754
shadow zone: no value: a shadow zone requires a negative gradient
```

## Tests

The tests are in `python/tests/`. They need the installed wheel.
`test_replay.py` runs every row of `tests/fixtures/` and compares the 64 bits of each result with the Rust result.
It reads the Rust results from the file that the variable `RICEMATH_OUTDOOR_SOUND_RESULTS` names.
This command writes the file:

```sh
cargo run --locked --example validation_report -- --fixture-results > fixture_results.tsv
```
