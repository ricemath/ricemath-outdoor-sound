# pyrmathoutdoorsound

pyrmathoutdoorsound calculates how sound travels outdoors, for Python programs.
It is for engineers and programmers who model noise from a source to a receiver.
It gives atmospheric absorption by the equations of ISO 9613-1 and the combination equations of the ISO 9613-2 method.
It also gives source spreading, ground impedance and reflection, the two-ray ground effect, barriers and refraction.
A compiled Rust core does the calculation, so the results have the same bits as the Rust crate.

## Install

```sh
pip install pyrmathoutdoorsound
```

The package supports CPython 3.11 and later versions.
Each wheel is one abi3 wheel, so one wheel works for all these Python versions.
Wheels are built for these platforms:

- Linux x86_64 and aarch64 (manylinux)
- macOS x86_64 and arm64
- Windows amd64

A wheel has no runtime dependency.
Read the [install guide](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/python-install.md), the [wheel notes](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/python-wheels.md) and the [notes for Python users](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/python-notes.md).

## Example

```python
import pyrmathoutdoorsound as ods

# 1 kHz, 20 degrees C, 50 percent relative humidity, 1 atm.
alpha = ods.attenuation_coefficient(1000.0, 293.15, 50.0, 101325.0)
print(f"absorption: {alpha:.5f} dB/m")

# A point source of 100 dB at 50 m.
print(f"level: {ods.point_source_level(100.0, 1.0, 50.0):.2f} dB")

# Source, barrier edge and receiver as (x, y) in metres; wavelength 0.343 m.
path = ods.barrier_path_difference((0.0, 1.0), (20.0, 4.0), (50.0, 1.5))
number = ods.fresnel_number(path, 0.343)
print(f"barrier: {ods.kurze_anderson_attenuation(number):.2f} dB")

try:
    ods.attenuation_coefficient(1000.0, 293.15, 150.0, 101325.0)
except ods.InvalidInputError as error:
    print("error:", error.name)
```

Output:

```text
absorption: 0.00466 dB/m
level: 55.03 dB
barrier: 15.78 dB
error: relative_humidity
```

Units are SI: hertz, kelvin, pascal, metre, metre per second and radian.
Relative humidity is in percent. Levels and attenuations are in decibels.

## What you can calculate

Each of the 25 functions has a double precision name and a single precision name with the suffix `_f32`.

- Atmospheric absorption (ISO 9613-1): `attenuation_coefficient`, `saturation_pressure_ratio`,
  `molar_concentration_water_vapour`, `relaxation_frequency_oxygen` and `relaxation_frequency_nitrogen`.
- Spreading: `point_source_level`, `divergence_between`, `line_source_level` and `finite_line_source_level`.
- Ground: `delany_bazley_impedance`, `plane_wave_reflection_coefficient`, `path_length_difference`,
  `specular_cos_angle` and `two_ray_excess_attenuation`.
- Barriers: `barrier_path_difference`, `fresnel_number`, `barrier_attenuation` and `kurze_anderson_attenuation`.
- Refraction: `ray_radius_of_curvature`, `ray_height` and `shadow_zone_distance`.
- Combination (ISO 9613-2): `receiver_level`, `meteorological_correction`, `a_weighted_level` and
  `ground_attenuation_alternative`.

The package gives equations only.
You supply each value of a table of a standard, for example the band corrections.
The equations of ISO 9613-1 and ISO 9613-2 were not checked against the standard text in this release.
The results do not replace the judgement of a qualified engineer.

## Errors and number types

A number argument can be a `float` or an `int`.
A complex value is a Python `complex`, and a point is a pair `(x, y)`.
A `_f32` function calculates in single precision and returns Python numbers.

Every calculation error is an `OutdoorSoundError`:

- `InvalidInputError` is also a `ValueError`. Its field `name` is the name of the argument.
- `NoValueError` is also an `ArithmeticError`. The quantity has no finite value for the arguments.

An error has these fields: `kind`, `kind_name`, `name` and `reason`.

## Accuracy

The test fixtures compare each result with an mpmath oracle at 60 digits.
They also compare it with the Python package acoustics or numpy, where a value exists.
The largest measured error is 1.23 (`f64`) and 1.47 (`f32`) in units of `eps * scale`. The test bound is 16.
These numbers are fixture measurements, not a guarantee for each input.
The Python package replays the 1,915 fixture rows and gets the same 64 bits as the Rust core.
See [the validation report](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/validation-report.json)
and [the Python documentation](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/python.md).

## Rust core

The package calls the Rust crate [ricemath-outdoor-sound](https://crates.io/crates/ricemath-outdoor-sound).
The source is at [github.com/ricemath/ricemath-outdoor-sound](https://github.com/ricemath/ricemath-outdoor-sound).
Report a problem at [the issue tracker](https://github.com/ricemath/ricemath-outdoor-sound/issues).

## Licence

`MIT`
