# pyrmathoutdoorsound

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
Engineers and programmers can use it to build noise tools.
For example, you can estimate how much a pump can be heard at a nearby house.
You supply the sound from the pump, the distances, and the air conditions.
You can then compare the result with a case that has a wall between the pump and the house.

You write Python. You need no knowledge of Rust. A compiled core does the calculation, and the package gives you plain Python functions.

## Install

```sh
pip install pyrmathoutdoorsound
```

The package supports CPython 3.11 and later versions.
One wheel (a ready-made package file) works for all these Python versions.
Wheels exist for these platforms:

- Linux x86_64 and aarch64 (manylinux)
- macOS x86_64 and arm64
- Windows amd64

| Platform | Package | State |
| --- | --- | --- |
| Linux, macOS and Windows with CPython 3.11 or later | wheel (abi3) | on PyPI |
| Any other system that has Rust (for example FreeBSD) | source package | build from the source |
| Free-threaded Python 3.14t | wheel (free-threaded build) | built by the workflow |

The package has no dependency. Use this import line:

```python
import pyrmathoutdoorsound as ods
```

Read the [install guide](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/python-install.md), the [wheel notes](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/python-wheels.md) and the [notes for Python users](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/python-notes.md).

## Quick start

This program gets three results. Units are SI: hertz, kelvin, pascal, metre, metre per second and radian.
Relative humidity is in percent. Levels and attenuations are in decibels (dB).

```python
import pyrmathoutdoorsound as ods

# 1 kHz, 20 degrees C, 50 percent relative humidity, 1 atm.
vapour = ods.molar_concentration_water_vapour(50.0, 293.15, 101325.0)
print(f"water vapour: {vapour:.2f} percent molar")

# A point source of 100 dB at 50 m.
print(f"level: {ods.point_source_level(100.0, 1.0, 50.0):.2f} dB")

# Source, barrier edge and receiver as (x, y) in metres; wavelength 0.343 m.
path = ods.barrier_path_difference((0.0, 1.0), (20.0, 4.0), (50.0, 1.5))
number = ods.fresnel_number(path, 0.343)
print(f"barrier: {ods.kurze_anderson_attenuation(number):.2f} dB")
```

```text
water vapour: 1.15 percent molar
level: 55.03 dB
barrier: 15.78 dB
```

This program shows an error. The humidity 150 percent is not possible.

```python
import pyrmathoutdoorsound as ods

try:
    ods.molar_concentration_water_vapour(150.0, 293.15, 101325.0)
except ods.InvalidInputError as error:
    print("error:", error.name)
    print("reason:", error.reason)
```

```text
error: relative_humidity
reason: must be in the stated closed range
```

## Functions

Each function has a double precision name and a single precision name with the suffix `_f32`. The two forms take the same arguments. The package gives equations only. You supply each value that a standard gives in a table, for example the band corrections.

**Air absorption:** [`saturation_pressure_ratio`](#saturation_pressure_ratio) ([withdrawn](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md)), [`molar_concentration_water_vapour`](#molar_concentration_water_vapour), [`relaxation_frequency_oxygen`](#relaxation_frequency_oxygen) ([withdrawn](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md)), [`relaxation_frequency_nitrogen`](#relaxation_frequency_nitrogen) ([withdrawn](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md)), [`attenuation_coefficient`](#attenuation_coefficient) ([withdrawn](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md))

**Spreading:** [`point_source_level`](#point_source_level), [`divergence_between`](#divergence_between), [`line_source_level`](#line_source_level), [`finite_line_source_level`](#finite_line_source_level)

**Ground reflection:** [`delany_bazley_impedance`](#delany_bazley_impedance), [`plane_wave_reflection_coefficient`](#plane_wave_reflection_coefficient)

**Ground paths:** [`path_length_difference`](#path_length_difference), [`specular_cos_angle`](#specular_cos_angle), [`two_ray_excess_attenuation`](#two_ray_excess_attenuation)

**Barriers:** [`barrier_path_difference`](#barrier_path_difference), [`fresnel_number`](#fresnel_number), [`barrier_attenuation`](#barrier_attenuation), [`kurze_anderson_attenuation`](#kurze_anderson_attenuation)

**Bent sound paths:** [`ray_radius_of_curvature`](#ray_radius_of_curvature), [`ray_height`](#ray_height), [`shadow_zone_distance`](#shadow_zone_distance)

**Combined sound levels:** [`receiver_level`](#receiver_level), [`meteorological_correction`](#meteorological_correction) ([withdrawn](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md)), [`a_weighted_level`](#a_weighted_level), [`ground_attenuation_alternative`](#ground_attenuation_alternative)

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

The line above lists helper functions of the Rust number trait. Python has its own numbers and the `math` module, so the package does not repeat them.

### `saturation_pressure_ratio`

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

- **In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

- **Call:** `ods.saturation_pressure_ratio(temperature: float) -> float`. The single precision form is `ods.saturation_pressure_ratio_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `temperature` | `float` | K | air temperature | finite and greater than 0 |

- **Result:** `float`. Saturation pressure divided by 101325 Pa, with no unit.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

This function is withdrawn, so there is no example. See [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md). Use a function that stays, for example `ods.kurze_anderson_attenuation`.

- **Method:** Uses the saturation pressure equation of ISO 9613-1.

### `molar_concentration_water_vapour`

- **In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

- **Call:** `ods.molar_concentration_water_vapour(relative_humidity: float, temperature: float, pressure: float) -> float`. The single precision form is `ods.molar_concentration_water_vapour_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `relative_humidity` | `float` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `temperature` | `float` | K | air temperature | finite and greater than 0 |
| `pressure` | `float` | Pa | air pressure | finite and greater than 0 |

- **Result:** `float`. Water vapour molar concentration, in percent.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.molar_concentration_water_vapour(50.0, 293.15, 101325.0)
print(f"{value:.4f}")
```

```text
1.1530
```

- **Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### `relaxation_frequency_oxygen`

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

- **In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

- **Call:** `ods.relaxation_frequency_oxygen(molar_concentration: float, pressure: float) -> float`. The single precision form is `ods.relaxation_frequency_oxygen_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molar_concentration` | `float` | % | water molecule share | finite and at least 0 |
| `pressure` | `float` | Pa | air pressure | finite and greater than 0 |

- **Result:** `float`. Oxygen relaxation frequency, in Hz.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

This function is withdrawn, so there is no example. See [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md). Use a function that stays, for example `ods.kurze_anderson_attenuation`.

- **Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### `relaxation_frequency_nitrogen`

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

- **In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

- **Call:** `ods.relaxation_frequency_nitrogen(molar_concentration: float, temperature: float, pressure: float) -> float`. The single precision form is `ods.relaxation_frequency_nitrogen_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molar_concentration` | `float` | % | water molecule share | finite and at least 0 |
| `temperature` | `float` | K | air temperature | finite and greater than 0 |
| `pressure` | `float` | Pa | air pressure | finite and greater than 0 |

- **Result:** `float`. Nitrogen relaxation frequency, in Hz.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

This function is withdrawn, so there is no example. See [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md). Use a function that stays, for example `ods.kurze_anderson_attenuation`.

- **Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### `attenuation_coefficient`

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

- **In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

- **Call:** `ods.attenuation_coefficient(frequency: float, temperature: float, relative_humidity: float, pressure: float) -> float`. The single precision form is `ods.attenuation_coefficient_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | `float` | Hz | sound frequency | finite and greater than 0 |
| `temperature` | `float` | K | air temperature | finite and greater than 0 |
| `relative_humidity` | `float` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `pressure` | `float` | Pa | air pressure | finite and greater than 0 |

- **Result:** `float`. Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

This function is withdrawn, so there is no example. See [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md). Use a function that stays, for example `ods.kurze_anderson_attenuation`.

- **Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

### `point_source_level`

- **In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

- **Call:** `ods.point_source_level(sound_power_level: float, directivity_factor: float, distance: float) -> float`. The single precision form is `ods.point_source_level_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_power_level` | `float` | dB re 1 pW | source sound power level | any finite value |
| `directivity_factor` | `float` | no unit | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| `distance` | `float` | m | distance from the source | finite and greater than 0 |

- **Result:** `float`. Sound pressure level in dB re 20 micropascals.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.point_source_level(100.0, 1.0, 50.0)
print(f"{value:.2f}")
```

```text
55.03
```

- **Method:** Uses spherical spreading with the supplied directivity factor.

### `divergence_between`

- **In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

- **Call:** `ods.divergence_between(reference_distance: float, distance: float) -> float`. The single precision form is `ods.divergence_between_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `reference_distance` | `float` | m | starting source-to-receiver distance | finite and greater than 0 |
| `distance` | `float` | m | distance from the source | finite and greater than 0 |

- **Result:** `float`. Spreading loss in dB; negative when the new distance is smaller.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.divergence_between(10.0, 20.0)
print(f"{value:.2f}")
```

```text
6.02
```

- **Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### `line_source_level`

- **In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

- **Call:** `ods.line_source_level(sound_power_level: float, distance: float) -> float`. The single precision form is `ods.line_source_level_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_power_level` | `float` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `float` | m | perpendicular distance to the line | finite and greater than 0 |

- **Result:** `float`. Sound pressure level in dB re 20 micropascals.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.line_source_level(80.0, 25.0)
print(f"{value:.2f}")
```

```text
60.00
```

- **Method:** Adds the sound energy of an infinite line of independent point sources.

### `finite_line_source_level`

- **In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

- **Call:** `ods.finite_line_source_level(sound_power_level: float, distance: float, start: float, end: float) -> float`. The single precision form is `ods.finite_line_source_level_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_power_level` | `float` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `float` | m | perpendicular distance to the line | finite and greater than 0 |
| `start` | `float` | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| `end` | `float` | m | second endpoint in the same coordinates | finite and greater than `start` |

- **Result:** `float`. Sound pressure level in dB re 20 micropascals.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.finite_line_source_level(80.0, 25.0, -50.0, 100.0)
print(f"{value:.2f}")
```

```text
58.89
```

- **Method:** Adds the sound energy over the segment using a stable angle difference.

### `delany_bazley_impedance`

- **In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

- **Call:** `ods.delany_bazley_impedance(frequency: float, flow_resistivity: float) -> complex`. The single precision form is `ods.delany_bazley_impedance_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | `float` | Hz | sound frequency | finite and greater than 0 |
| `flow_resistivity` | `float` | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |

- **Result:** `complex`. Complex normalized ground impedance, with no unit.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

z = ods.delany_bazley_impedance(1000.0, 200000.0)
print(f"{z.real:.4f} {z.imag:+.4f}j")
```

```text
3.7156 -3.6754j
```

- **Method:** Uses the one-parameter Delany-Bazley ground model.

### `plane_wave_reflection_coefficient`

- **In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

- **Call:** `ods.plane_wave_reflection_coefficient(impedance: complex, cos_angle: float) -> complex`. The single precision form is `ods.plane_wave_reflection_coefficient_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `impedance` | `complex` | no unit | complex normalized surface impedance | finite real part at least 0 and any finite imaginary part |
| `cos_angle` | `float` | no unit | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |

- **Result:** `complex`. Complex reflection coefficient, with no unit.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

z = ods.plane_wave_reflection_coefficient(complex(2.0, 1.0), 0.5)
print(f"{z.real:.4f} {z.imag:+.4f}j")
```

```text
0.0588 +0.2353j
```

- **Method:** Uses the plane-wave impedance relation with stable complex division.

### `path_length_difference`

- **In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

- **Call:** `ods.path_length_difference(source_height: float, receiver_height: float, distance: float) -> float`. The single precision form is `ods.path_length_difference_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source_height` | `float` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `float` | m | receiver height above ground | finite and at least 0 |
| `distance` | `float` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** `float`. Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.path_length_difference(2.0, 1.5, 50.0)
print(f"{value:.5f}")
```

```text
0.11985
```

- **Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### `specular_cos_angle`

- **In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

- **Call:** `ods.specular_cos_angle(source_height: float, receiver_height: float, distance: float) -> float`. The single precision form is `ods.specular_cos_angle_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source_height` | `float` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `float` | m | receiver height above ground | finite and at least 0 |
| `distance` | `float` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** `float`. Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.specular_cos_angle(2.0, 1.5, 50.0)
print(f"{value:.5f}")
```

```text
0.06983
```

- **Method:** Uses the source and receiver heights and the reflected path length.

### `two_ray_excess_attenuation`

- **In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

- **Call:** `ods.two_ray_excess_attenuation(source_height: float, receiver_height: float, distance: float, wavenumber: float, reflection: complex) -> float`. The single precision form is `ods.two_ray_excess_attenuation_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source_height` | `float` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `float` | m | receiver height above ground | finite and at least 0 |
| `distance` | `float` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `wavenumber` | `float` | rad/m | phase change per metre of travel | finite and greater than 0 |
| `reflection` | `complex` | no unit | complex reflected-wave coefficient | each part can be any finite value |

- **Result:** `float`. Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the waves cancel exactly, or the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.two_ray_excess_attenuation(2.0, 1.5, 50.0, 18.3, complex(-0.9, 0.1))
print(f"{value:.2f}")
```

```text
-4.81
```

- **Method:** Adds the direct and reflected complex waves using a stable path difference.

### `barrier_path_difference`

- **In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

- **Call:** `ods.barrier_path_difference(source: _Point, edge: _Point, receiver: _Point) -> float`. The single precision form is `ods.barrier_path_difference_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source` | point `(x, y)` | m | source coordinates `[x, y]` | each coordinate finite |
| `edge` | point `(x, y)` | m | barrier edge coordinates `[x, y]` | each coordinate finite |
| `receiver` | point `(x, y)` | m | listener coordinates `[x, y]` | each finite, with receiver x greater than source x |

- **Result:** `float`. Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.barrier_path_difference((0.0, 1.0), (20.0, 4.0), (50.0, 1.5))
print(f"{value:.4f}")
```

```text
0.3252
```

- **Method:** Uses cross products to avoid loss of precision near the direct line.

### `fresnel_number`

- **In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

- **Call:** `ods.fresnel_number(path_difference: float, wavelength: float) -> float`. The single precision form is `ods.fresnel_number_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `path_difference` | `float` | m | signed extra path length | any finite value |
| `wavelength` | `float` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |

- **Result:** `float`. Signed Fresnel number, with no unit; negative values are retained.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.fresnel_number(0.5, 0.343)
print(f"{value:.3f}")
```

```text
2.915
```

- **Method:** Scales the path difference by the wavelength.

### `barrier_attenuation`

- **In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

- **Call:** `ods.barrier_attenuation(path_difference: float, wavelength: float, c2: float, c3: float, meteorological_factor: float) -> float`. The single precision form is `ods.barrier_attenuation_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `path_difference` | `float` | m | signed extra path length | any finite value |
| `wavelength` | `float` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `c2` | `float` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `c3` | `float` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `meteorological_factor` | `float` | no unit | caller-supplied weather factor | finite, greater than 0 and at most 1 |

- **Result:** `float`. Barrier attenuation in dB; no upper limit is applied.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the logarithm input is not positive, or the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.barrier_attenuation(0.5, 0.343, 20.0, 1.0, 0.9)
print(f"{value:.2f}")
```

```text
14.66
```

- **Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### `kurze_anderson_attenuation`

- **In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

- **Call:** `ods.kurze_anderson_attenuation(fresnel_number: float) -> float`. The single precision form is `ods.kurze_anderson_attenuation_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `fresnel_number` | `float` | no unit | extra path measure relative to the wavelength | finite and at least 0 |

- **Result:** `float`. Barrier attenuation in dB; the value at zero is 5 dB.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.kurze_anderson_attenuation(1.5)
print(f"{value:.2f}")
```

```text
14.78
```

- **Method:** Uses the Kurze-Anderson approximation with a separate zero case.

### `ray_radius_of_curvature`

- **In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

- **Call:** `ods.ray_radius_of_curvature(sound_speed: float, gradient: float, launch_angle: float) -> float`. The single precision form is `ods.ray_radius_of_curvature_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_speed` | `float` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `float` | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | `float` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |

- **Result:** `float`. Ray radius in m.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the gradient is zero, or the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.ray_radius_of_curvature(340.0, -0.1, 0.05)
print(f"{value:.1f}")
```

```text
3404.3
```

- **Method:** Uses the circular ray relation for a linear sound speed profile.

### `ray_height`

- **In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

- **Call:** `ods.ray_height(sound_speed: float, gradient: float, launch_angle: float, distance: float) -> float`. The single precision form is `ods.ray_height_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_speed` | `float` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `float` | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | `float` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `distance` | `float` | m | horizontal distance from the launch point | finite and at least 0 |

- **Result:** `float`. Ray height relative to the launch point in m; it can be negative.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the ray turns vertical before the chosen distance, or the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.ray_height(340.0, 0.1, 0.05, 500.0)
print(f"{value:.3f}")
```

```text
-11.764
```

- **Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### `shadow_zone_distance`

- **In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

- **Call:** `ods.shadow_zone_distance(source_height: float, receiver_height: float, sound_speed: float, gradient: float) -> float`. The single precision form is `ods.shadow_zone_distance_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source_height` | `float` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `float` | m | receiver height above ground | finite and at least 0 |
| `sound_speed` | `float` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `float` | 1/s | change in sound speed per metre of height | any finite value |

- **Result:** `float`. Start distance of the shadow zone in m.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.shadow_zone_distance(2.0, 1.5, 340.0, -0.1)
print(f"{value:.1f}")
```

```text
217.6
```

- **Method:** Uses the limiting circular rays for a linear sound speed profile.

### `receiver_level`

- **In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

- **Call:** `ods.receiver_level(sound_power_level: float, directivity_correction: float, attenuations: Iterable[float]) -> float`. The single precision form is `ods.receiver_level_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_power_level` | `float` | dB re 1 pW | source sound power level | any finite value |
| `directivity_correction` | `float` | dB | level change in the receiver direction | any finite value |
| `attenuations` | list of `float` | dB | list of level losses | each entry finite, including negative values; an empty list is valid |

- **Result:** `float`. Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.receiver_level(100.0, 0.0, [34.0, 0.3, 3.0, 1.5])
print(f"{value:.1f}")
```

```text
61.2
```

- **Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### `meteorological_correction`

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

- **In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

- **Call:** `ods.meteorological_correction(c0: float, source_height: float, receiver_height: float, distance: float) -> float`. The single precision form is `ods.meteorological_correction_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `c0` | `float` | dB | caller-supplied weather constant | finite and at least 0 |
| `source_height` | `float` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `float` | m | receiver height above ground | finite and at least 0 |
| `distance` | `float` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** `float`. Weather correction in dB.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

This function is withdrawn, so there is no example. See [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md). Use a function that stays, for example `ods.kurze_anderson_attenuation`.

- **Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### `a_weighted_level`

- **In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

- **Call:** `ods.a_weighted_level(band_levels: Iterable[float], a_corrections: Iterable[float]) -> float`. The single precision form is `ods.a_weighted_level_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `band_levels` | list of `float` | dB | nonempty list of sound levels | each entry finite |
| `a_corrections` | list of `float` | dB | hearing corrections in matching band order | each entry finite and list length equal to `band_levels` |

- **Result:** `float`. Combined A-weighted level in dB, with the same reference as the band levels.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.a_weighted_level([70.0, 65.0, 60.0], [-16.1, -8.6, -3.2])
print(f"{value:.2f}")
```

```text
60.65
```

- **Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### `ground_attenuation_alternative`

- **In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

- **Call:** `ods.ground_attenuation_alternative(mean_height: float, distance: float) -> float`. The single precision form is `ods.ground_attenuation_alternative_f32`, with the same arguments.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mean_height` | `float` | m | mean sound path height above ground | finite and at least 0 |
| `distance` | `float` | m | distance from the source | finite and greater than 0 |

- **Result:** `float`. Ground attenuation in dB, at least 0.

- **Errors:**

  - `InvalidInputError` (also a `ValueError`): an input breaks a limit in the table. The field `name` gives the argument. Change that value.
  - `NoValueError` (also an `ArithmeticError`): no finite result exists, because the result is not finite. Change the inputs so that the result exists.

- **Example:**

```python
import pyrmathoutdoorsound as ods

value = ods.ground_attenuation_alternative(2.0, 100.0)
print(f"{value:.2f}")
```

```text
4.00
```

- **Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

## Errors

Every calculation error is an `OutdoorSoundError`. Two classes exist:

- `InvalidInputError` is also a `ValueError`. An input is outside its limits. The field `name` is the name of the argument.
- `NoValueError` is also an `ArithmeticError`. The quantity has no finite value for these arguments.

An error has these fields:

- `kind`: a number, 1 for an invalid input and 2 for no value.
- `kind_name`: the text `invalid_input` or `no_value`.
- `name`: the name of the argument that is wrong. It is empty when no single argument is the cause.
- `reason`: a short sentence about the cause.

```python
import pyrmathoutdoorsound as ods

try:
    ods.ray_radius_of_curvature(340.0, 0.0, 0.1)
except ods.OutdoorSoundError as error:
    print(type(error).__name__)
    print(error.kind, error.kind_name)
    print(error.name == "")
    print(error.reason)
```

```text
NoValueError
2 no_value
True
a straight ray has no finite radius
```

For more about the package, read [the Python documentation](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/python.md). If you know how far each input can be wrong, read [numbers with an uncertainty](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/guide/numbers-with-an-uncertainty.md).

## Number types

One name serves all forms. The function looks at the types of its number arguments:

- All `float`: the normal form. The result is the same as before.
- An `int` or a `fractions.Fraction` and no `float`: the ratio form. A function that is a fixed sum, product or quotient of its inputs gives an exact `Fraction`. The other functions round each input to a `float` and give a `float` or `complex`.
- A `float` beside an `int`: the normal form. Each `int` must fit a `float` without rounding, so an `int` above 2**53 is an `InvalidInputError`.
- `numpy.float32` in all arguments: the single-precision form (the same as the `_f32` function). The package does not import numpy.
- `bool` is not a number here and raises a `TypeError`. A denominator of 0 raises an `InvalidInputError`.

```python
from fractions import Fraction
import pyrmathoutdoorsound as ods

print(ods.fresnel_number(1.0, 3.0))
print(ods.fresnel_number(1, 3))
print(ods.fresnel_number(Fraction(1, 4), Fraction(1, 2)))
print(ods.point_source_level(90, 1, 10))
```

```text
0.6666666666666666
2/3
1
59.00790135977904
```

```python
import numpy as np
import pyrmathoutdoorsound as ods

print(ods.point_source_level(np.float32(90), np.float32(1), np.float32(10)))
```

```text
59.007904052734375
```

These functions have no integer or ratio form, so they take `float` only: `saturation_pressure_ratio`, `relaxation_frequency_oxygen`, `relaxation_frequency_nitrogen`, `attenuation_coefficient` and `meteorological_correction` (withdrawn), and `barrier_path_difference` (its arguments are point arrays). Their `_f32` forms exist.

## Accuracy

The test data compare each result with a high precision calculation (60 digits).
They also compare it with the Python package acoustics or numpy, where a value exists.
The largest measured error is 1.23 (`f64`) and 1.47 (`f32`) in units of `eps * scale`. The test bound is 16.
These numbers come from the tests. They are not a guarantee for each input.
The Python package replays the 1,915 test rows and gets the same 64 bits as the Rust core.
The equations of ISO 9613-1 and ISO 9613-2 were not checked against the standard text in this release.
The results do not replace the judgement of a qualified engineer.
See [the validation report](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/validation-report.json).

## Release notes

**Python 0.1.1, 2026-12-13**

- The package brings all 25 outdoor sound functions to Python.
- Use double precision by default, or choose single precision with the `_f32` name.
- The package supports CPython 3.11 and later.

**Rust core 0.1.1, 2026-12-08**

- The 25-function API did not change.

**Rust core 0.1.0, 2026-12-08**

- The first release gave the 25 functions in these groups: air absorption, spreading, ground reflection, ground paths, barriers, bent sound paths and combined levels.
- The library supplies equations, without text or tables from standards.

Read [the full change log](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/CHANGELOG.d/_frame.md).

## Help

Report a problem or ask a question at [the issue tracker](https://github.com/ricemath/ricemath-outdoor-sound/issues).

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
