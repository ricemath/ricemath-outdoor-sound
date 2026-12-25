# Outdoor sound functions for MATLAB and Octave

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
For example, you can estimate how much a pump can be heard at a nearby house.
You call the functions as `ricemath.outdoorsound.<name>` in Octave or MATLAB.
The functions call the C library for every numeric result.

## Install

You build the package from the source tree. It is not on a public package site.
You need Rust, Octave 8 or later with `mkoctfile`, and Python 3.
Run these commands in the top folder of the source tree.

**Build with Octave.**

```sh
cargo build --release --locked --manifest-path capi/Cargo.toml
mkdir -p target/matlab
mkoctfile --mex -Icapi/include -Imatlab/generated -o target/matlab/ricemath_outdoorsound_mex.mex matlab/src/mex_core.c target/release/libricemath_outdoor_sound_capi.a -lpthread -ldl -lm
```

Then start Octave in the same folder and run these lines.

```matlab
addpath('matlab/src', 'matlab/generated', 'matlab/pkg', 'target/matlab');
tarball = build_pkg(tempname(), which('ricemath_outdoorsound_mex'));
pkg('install', tarball);
pkg('load', 'ricemath-outdoorsound');
```

**Build with MATLAB.**

The project does not test this route, because it has no MATLAB licence.
First run the `cargo` command above. Then run these lines in MATLAB.

```matlab
mex -Icapi/include -Imatlab/generated -outdir target/matlab -output ricemath_outdoorsound_mex matlab/src/mex_core.c target/release/libricemath_outdoor_sound_capi.a
addpath('matlab/src', 'matlab/generated', 'target/matlab');
```

On Windows, give the name of the library file that `cargo` wrote.

## Quick start

This script has successful calls of several functions and one error.

```matlab
% Example calls of the outdoor sound functions.
% Copyright (c) 2026 Kevin J. Rice

vapour = ricemath.outdoorsound.molar_concentration_water_vapour(50, 293.15, 101325);
fprintf('water vapour at 50 percent humidity: %.12g\n', vapour);

level = ricemath.outdoorsound.point_source_level(100, 1, [10 20]);
fprintf('point source at 10 m and 20 m: %.12g dB, %.12g dB\n', level);

number = ricemath.outdoorsound.fresnel_number(0.5, 0.25);
screen = ricemath.outdoorsound.kurze_anderson_attenuation(number);
fprintf('barrier: N = %.12g, %.12g dB\n', number, screen);

ground = ricemath.outdoorsound.delany_bazley_impedance(500, 200000);
fprintf('ground impedance: %.12g + %.12g i\n', ground.re, ground.im);

[result, err] = ricemath.outdoorsound.molar_concentration_water_vapour(-1, 293.15, 101325);
fprintf('error: %s (result is empty: %d)\n', err.message, isempty(result));
```

It prints these lines.

<!-- expected output of matlab/examples/example.m -->
```text
water vapour at 50 percent humidity: 1.15303747988
point source at 10 m and 20 m: 69.0079013598 dB, 62.9873014465 dB
barrier: N = 4, 19.0031666389 dB
ground impedance: 5.56699821661 + -6.09608136669 i
error: invalid input relative_humidity: must be in the stated closed range (result is empty: 1)
```

## Functions

| MATLAB call | C export | Arguments | Result |
|---|---|---|---|
| `ricemath.outdoorsound.saturation_pressure_ratio(temperature)` | `rm_outdoorsound_saturation_pressure_ratio`, `rm_outdoorsound_saturation_pressure_ratio_f32` | temperature | array Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `ricemath.outdoorsound.molar_concentration_water_vapour(relative_humidity, temperature, pressure)` | `rm_outdoorsound_molar_concentration_water_vapour`, `rm_outdoorsound_molar_concentration_water_vapour_f32` | relative_humidity, temperature, pressure | array |
| `ricemath.outdoorsound.relaxation_frequency_oxygen(molar_concentration, pressure)` | `rm_outdoorsound_relaxation_frequency_oxygen`, `rm_outdoorsound_relaxation_frequency_oxygen_f32` | molar_concentration, pressure | array Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `ricemath.outdoorsound.relaxation_frequency_nitrogen(molar_concentration, temperature, pressure)` | `rm_outdoorsound_relaxation_frequency_nitrogen`, `rm_outdoorsound_relaxation_frequency_nitrogen_f32` | molar_concentration, temperature, pressure | array Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `ricemath.outdoorsound.attenuation_coefficient(frequency, temperature, relative_humidity, pressure)` | `rm_outdoorsound_attenuation_coefficient`, `rm_outdoorsound_attenuation_coefficient_f32` | frequency, temperature, relative_humidity, pressure | array Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `ricemath.outdoorsound.barrier_path_difference(source, edge, receiver)` | `rm_outdoorsound_barrier_path_difference`, `rm_outdoorsound_barrier_path_difference_f32` | source, edge, receiver | array |
| `ricemath.outdoorsound.fresnel_number(path_difference, wavelength)` | `rm_outdoorsound_fresnel_number`, `rm_outdoorsound_fresnel_number_f32` | path_difference, wavelength | array |
| `ricemath.outdoorsound.barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)` | `rm_outdoorsound_barrier_attenuation`, `rm_outdoorsound_barrier_attenuation_f32` | path_difference, wavelength, c2, c3, meteorological_factor | array |
| `ricemath.outdoorsound.kurze_anderson_attenuation(fresnel_number)` | `rm_outdoorsound_kurze_anderson_attenuation`, `rm_outdoorsound_kurze_anderson_attenuation_f32` | fresnel_number | array |
| `ricemath.outdoorsound.receiver_level(sound_power_level, directivity_correction, attenuations)` | `rm_outdoorsound_receiver_level`, `rm_outdoorsound_receiver_level_f32` | sound_power_level, directivity_correction, attenuations | array |
| `ricemath.outdoorsound.meteorological_correction(c0, source_height, receiver_height, distance)` | `rm_outdoorsound_meteorological_correction`, `rm_outdoorsound_meteorological_correction_f32` | c0, source_height, receiver_height, distance | array Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `ricemath.outdoorsound.a_weighted_level(band_levels, a_corrections)` | `rm_outdoorsound_a_weighted_level`, `rm_outdoorsound_a_weighted_level_f32` | band_levels, a_corrections | array |
| `ricemath.outdoorsound.ground_attenuation_alternative(mean_height, distance)` | `rm_outdoorsound_ground_attenuation_alternative`, `rm_outdoorsound_ground_attenuation_alternative_f32` | mean_height, distance | array |
| `ricemath.outdoorsound.path_length_difference(source_height, receiver_height, distance)` | `rm_outdoorsound_path_length_difference`, `rm_outdoorsound_path_length_difference_f32` | source_height, receiver_height, distance | array |
| `ricemath.outdoorsound.specular_cos_angle(source_height, receiver_height, distance)` | `rm_outdoorsound_specular_cos_angle`, `rm_outdoorsound_specular_cos_angle_f32` | source_height, receiver_height, distance | array |
| `ricemath.outdoorsound.two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)` | `rm_outdoorsound_two_ray_excess_attenuation`, `rm_outdoorsound_two_ray_excess_attenuation_f32` | source_height, receiver_height, distance, wavenumber, reflection | array |
| `ricemath.outdoorsound.delany_bazley_impedance(frequency, flow_resistivity)` | `rm_outdoorsound_delany_bazley_impedance`, `rm_outdoorsound_delany_bazley_impedance_f32` | frequency, flow_resistivity | struct with the fields `re` and `im` |
| `ricemath.outdoorsound.plane_wave_reflection_coefficient(impedance, cos_angle)` | `rm_outdoorsound_plane_wave_reflection_coefficient`, `rm_outdoorsound_plane_wave_reflection_coefficient_f32` | impedance, cos_angle | struct with the fields `re` and `im` |
| `ricemath.outdoorsound.ray_radius_of_curvature(sound_speed, gradient, launch_angle)` | `rm_outdoorsound_ray_radius_of_curvature`, `rm_outdoorsound_ray_radius_of_curvature_f32` | sound_speed, gradient, launch_angle | array |
| `ricemath.outdoorsound.ray_height(sound_speed, gradient, launch_angle, distance)` | `rm_outdoorsound_ray_height`, `rm_outdoorsound_ray_height_f32` | sound_speed, gradient, launch_angle, distance | array |
| `ricemath.outdoorsound.shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)` | `rm_outdoorsound_shadow_zone_distance`, `rm_outdoorsound_shadow_zone_distance_f32` | source_height, receiver_height, sound_speed, gradient | array |
| `ricemath.outdoorsound.point_source_level(sound_power_level, directivity_factor, distance)` | `rm_outdoorsound_point_source_level`, `rm_outdoorsound_point_source_level_f32` | sound_power_level, directivity_factor, distance | array |
| `ricemath.outdoorsound.divergence_between(reference_distance, distance)` | `rm_outdoorsound_divergence_between`, `rm_outdoorsound_divergence_between_f32` | reference_distance, distance | array |
| `ricemath.outdoorsound.line_source_level(sound_power_level, distance)` | `rm_outdoorsound_line_source_level`, `rm_outdoorsound_line_source_level_f32` | sound_power_level, distance | array |
| `ricemath.outdoorsound.finite_line_source_level(sound_power_level, distance, start, end_)` | `rm_outdoorsound_finite_line_source_level`, `rm_outdoorsound_finite_line_source_level_f32` | sound_power_level, distance, start, end_ | array |
| `ricemath.outdoorsound.version()` | `rm_outdoorsound_version` | none | text |

The single precision export runs when an input is `single`.

### `saturation_pressure_ratio`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Call:**

```matlab
r = ricemath.outdoorsound.saturation_pressure_ratio(temperature)
[r, err] = ricemath.outdoorsound.saturation_pressure_ratio(temperature)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `temperature` | double or single array | K | air temperature | finite and greater than 0 |

**Result:** Saturation pressure divided by 101325 Pa, with no unit. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.saturation_pressure_ratio(293.15)
```

Printed result:

```text
r = 0.023061
```

**Method:** Uses the saturation pressure equation of ISO 9613-1.

### `molar_concentration_water_vapour`

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Call:**

```matlab
r = ricemath.outdoorsound.molar_concentration_water_vapour(relative_humidity, temperature, pressure)
[r, err] = ricemath.outdoorsound.molar_concentration_water_vapour(relative_humidity, temperature, pressure)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `relative_humidity` | double or single array | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `temperature` | double or single array | K | air temperature | finite and greater than 0 |
| `pressure` | double or single array | Pa | air pressure | finite and greater than 0 |

**Result:** Water vapour molar concentration, in percent. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.molar_concentration_water_vapour(50, 293.15, 101325)
```

Printed result:

```text
r = 1.1530
```

**Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### `relaxation_frequency_oxygen`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Call:**

```matlab
r = ricemath.outdoorsound.relaxation_frequency_oxygen(molar_concentration, pressure)
[r, err] = ricemath.outdoorsound.relaxation_frequency_oxygen(molar_concentration, pressure)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molar_concentration` | double or single array | % | water molecule share | finite and at least 0 |
| `pressure` | double or single array | Pa | air pressure | finite and greater than 0 |

**Result:** Oxygen relaxation frequency, in Hz. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.relaxation_frequency_oxygen(1, 101325)
```

Printed result:

```text
r = 2.9649e+04
```

**Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### `relaxation_frequency_nitrogen`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Call:**

```matlab
r = ricemath.outdoorsound.relaxation_frequency_nitrogen(molar_concentration, temperature, pressure)
[r, err] = ricemath.outdoorsound.relaxation_frequency_nitrogen(molar_concentration, temperature, pressure)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molar_concentration` | double or single array | % | water molecule share | finite and at least 0 |
| `temperature` | double or single array | K | air temperature | finite and greater than 0 |
| `pressure` | double or single array | Pa | air pressure | finite and greater than 0 |

**Result:** Nitrogen relaxation frequency, in Hz. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.relaxation_frequency_nitrogen(1, 293.15, 101325)
```

Printed result:

```text
r = 289
```

**Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### `attenuation_coefficient`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Call:**

```matlab
r = ricemath.outdoorsound.attenuation_coefficient(frequency, temperature, relative_humidity, pressure)
[r, err] = ricemath.outdoorsound.attenuation_coefficient(frequency, temperature, relative_humidity, pressure)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | double or single array | Hz | sound frequency | finite and greater than 0 |
| `temperature` | double or single array | K | air temperature | finite and greater than 0 |
| `relative_humidity` | double or single array | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `pressure` | double or single array | Pa | air pressure | finite and greater than 0 |

**Result:** Air attenuation in dB/m; multiply by the path length in m to get loss in dB. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.attenuation_coefficient(1000, 293.15, 50, 101325)
```

Printed result:

```text
r = 4.6647e-03
```

**Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

### `barrier_path_difference`

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Call:**

```matlab
r = ricemath.outdoorsound.barrier_path_difference(source, edge, receiver)
[r, err] = ricemath.outdoorsound.barrier_path_difference(source, edge, receiver)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source` | two numbers | m | source coordinates `[x, y]` | each coordinate finite |
| `edge` | two numbers | m | barrier edge coordinates `[x, y]` | each coordinate finite |
| `receiver` | two numbers | m | listener coordinates `[x, y]` | each finite, with receiver x greater than source x |

**Result:** Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.barrier_path_difference([0 1], [10 4], [20 1.5])
```

Printed result:

```text
r = 0.7418
```

**Method:** Uses cross products to avoid loss of precision near the direct line.

### `fresnel_number`

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Call:**

```matlab
r = ricemath.outdoorsound.fresnel_number(path_difference, wavelength)
[r, err] = ricemath.outdoorsound.fresnel_number(path_difference, wavelength)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `path_difference` | double or single array | m | signed extra path length | any finite value |
| `wavelength` | double or single array | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |

**Result:** Signed Fresnel number, with no unit; negative values are retained. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.fresnel_number(0.5, 0.25)
```

Printed result:

```text
r = 4
```

**Method:** Scales the path difference by the wavelength.

### `barrier_attenuation`

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Call:**

```matlab
r = ricemath.outdoorsound.barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)
[r, err] = ricemath.outdoorsound.barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `path_difference` | double or single array | m | signed extra path length | any finite value |
| `wavelength` | double or single array | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `c2` | double or single array | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `c3` | double or single array | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `meteorological_factor` | double or single array | no unit | caller-supplied weather factor | finite, greater than 0 and at most 1 |

**Result:** Barrier attenuation in dB; no upper limit is applied. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.barrier_attenuation(0.5, 0.343, 20, 1, 1)
```

Printed result:

```text
r = 15.072
```

**Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### `kurze_anderson_attenuation`

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Call:**

```matlab
r = ricemath.outdoorsound.kurze_anderson_attenuation(fresnel_number)
[r, err] = ricemath.outdoorsound.kurze_anderson_attenuation(fresnel_number)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `fresnel_number` | double or single array | no unit | extra path measure relative to the wavelength | finite and at least 0 |

**Result:** Barrier attenuation in dB; the value at zero is 5 dB. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.kurze_anderson_attenuation(4)
```

Printed result:

```text
r = 19.003
```

**Method:** Uses the Kurze-Anderson approximation with a separate zero case.

### `receiver_level`

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Call:**

```matlab
r = ricemath.outdoorsound.receiver_level(sound_power_level, directivity_correction, attenuations)
[r, err] = ricemath.outdoorsound.receiver_level(sound_power_level, directivity_correction, attenuations)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | double or single array | dB re 1 pW | source sound power level | any finite value |
| `directivity_correction` | double or single array | dB | level change in the receiver direction | any finite value |
| `attenuations` | vector | dB | list of level losses; each entry finite, including negative values | an empty list is valid |

**Result:** Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.receiver_level(100, 0, [31 2 1.5])
```

Printed result:

```text
r = 65.500
```

**Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### `meteorological_correction`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Call:**

```matlab
r = ricemath.outdoorsound.meteorological_correction(c0, source_height, receiver_height, distance)
[r, err] = ricemath.outdoorsound.meteorological_correction(c0, source_height, receiver_height, distance)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `c0` | double or single array | dB | caller-supplied weather constant | finite and at least 0 |
| `source_height` | double or single array | m | source height above ground | finite and at least 0 |
| `receiver_height` | double or single array | m | receiver height above ground | finite and at least 0 |
| `distance` | double or single array | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** Weather correction in dB. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.meteorological_correction(2, 1.5, 1.5, 500)
```

Printed result:

```text
r = 1.8800
```

**Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### `a_weighted_level`

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Call:**

```matlab
r = ricemath.outdoorsound.a_weighted_level(band_levels, a_corrections)
[r, err] = ricemath.outdoorsound.a_weighted_level(band_levels, a_corrections)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `band_levels` | vector | dB | nonempty list of sound levels | each entry finite |
| `a_corrections` | vector | dB | hearing corrections in matching band order | each entry finite and list length equal to `band_levels` |

**Result:** Combined A-weighted level in dB, with the same reference as the band levels. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.a_weighted_level([70 68 65], [-16.1 -8.6 -3.2])
```

Printed result:

```text
r = 64.200
```

**Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### `ground_attenuation_alternative`

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Call:**

```matlab
r = ricemath.outdoorsound.ground_attenuation_alternative(mean_height, distance)
[r, err] = ricemath.outdoorsound.ground_attenuation_alternative(mean_height, distance)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mean_height` | double or single array | m | mean sound path height above ground | finite and at least 0 |
| `distance` | double or single array | m | distance from the source | finite and greater than 0 |

**Result:** Ground attenuation in dB, at least 0. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.ground_attenuation_alternative(1.5, 100)
```

Printed result:

```text
r = 4.2000
```

**Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

### `path_length_difference`

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Call:**

```matlab
r = ricemath.outdoorsound.path_length_difference(source_height, receiver_height, distance)
[r, err] = ricemath.outdoorsound.path_length_difference(source_height, receiver_height, distance)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | double or single array | m | source height above ground | finite and at least 0 |
| `receiver_height` | double or single array | m | receiver height above ground | finite and at least 0 |
| `distance` | double or single array | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.path_length_difference(1.5, 1.5, 20)
```

Printed result:

```text
r = 0.2237
```

**Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### `specular_cos_angle`

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Call:**

```matlab
r = ricemath.outdoorsound.specular_cos_angle(source_height, receiver_height, distance)
[r, err] = ricemath.outdoorsound.specular_cos_angle(source_height, receiver_height, distance)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | double or single array | m | source height above ground | finite and at least 0 |
| `receiver_height` | double or single array | m | receiver height above ground | finite and at least 0 |
| `distance` | double or single array | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.specular_cos_angle(1.5, 1.5, 20)
```

Printed result:

```text
r = 0.1483
```

**Method:** Uses the source and receiver heights and the reflected path length.

### `two_ray_excess_attenuation`

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Call:**

```matlab
r = ricemath.outdoorsound.two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)
[r, err] = ricemath.outdoorsound.two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | double or single array | m | source height above ground | finite and at least 0 |
| `receiver_height` | double or single array | m | receiver height above ground | finite and at least 0 |
| `distance` | double or single array | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `wavenumber` | double or single array | rad/m | phase change per metre of travel | finite and greater than 0 |
| `reflection` | two numbers | no unit | complex reflected-wave coefficient | each part can be any finite value |

**Result:** Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.two_ray_excess_attenuation(1.5, 1.5, 20, 18.3, [0.8 -0.1])
```

Printed result:

```text
r = 0.5532
```

**Method:** Adds the direct and reflected complex waves using a stable path difference.

### `delany_bazley_impedance`

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Call:**

```matlab
r = ricemath.outdoorsound.delany_bazley_impedance(frequency, flow_resistivity)
[r, err] = ricemath.outdoorsound.delany_bazley_impedance(frequency, flow_resistivity)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | double or single array | Hz | sound frequency | finite and greater than 0 |
| `flow_resistivity` | double or single array | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |

**Result:** Complex normalized ground impedance, with no unit. The result is a struct with the fields `re` and `im`. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.delany_bazley_impedance(500, 200000)
```

Printed result:

```text
r =

  scalar structure containing the fields:

    re = 5.5670
    im = -6.0961
```

**Method:** Uses the one-parameter Delany-Bazley ground model.

### `plane_wave_reflection_coefficient`

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Call:**

```matlab
r = ricemath.outdoorsound.plane_wave_reflection_coefficient(impedance, cos_angle)
[r, err] = ricemath.outdoorsound.plane_wave_reflection_coefficient(impedance, cos_angle)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `impedance` | two numbers | no unit | complex normalized surface impedance | finite real part at least 0 and any finite imaginary part |
| `cos_angle` | double or single array | no unit | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |

**Result:** Complex reflection coefficient, with no unit. The result is a struct with the fields `re` and `im`. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.plane_wave_reflection_coefficient([10 5], 0.5)
```

Printed result:

```text
r =

  scalar structure containing the fields:

    re = 0.7160
    im = 0.1183
```

**Method:** Uses the plane-wave impedance relation with stable complex division.

### `ray_radius_of_curvature`

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Call:**

```matlab
r = ricemath.outdoorsound.ray_radius_of_curvature(sound_speed, gradient, launch_angle)
[r, err] = ricemath.outdoorsound.ray_radius_of_curvature(sound_speed, gradient, launch_angle)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_speed` | double or single array | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | double or single array | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | double or single array | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |

**Result:** Ray radius in m. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.ray_radius_of_curvature(340, 0.1, 0.1)
```

Printed result:

```text
r = 3417.1
```

**Method:** Uses the circular ray relation for a linear sound speed profile.

### `ray_height`

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Call:**

```matlab
r = ricemath.outdoorsound.ray_height(sound_speed, gradient, launch_angle, distance)
[r, err] = ricemath.outdoorsound.ray_height(sound_speed, gradient, launch_angle, distance)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_speed` | double or single array | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | double or single array | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | double or single array | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `distance` | double or single array | m | horizontal distance from the launch point | finite and at least 0 |

**Result:** Ray height relative to the launch point in m; it can be negative. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.ray_height(340, 0.1, 0.1, 100)
```

Printed result:

```text
r = 8.5521
```

**Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### `shadow_zone_distance`

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Call:**

```matlab
r = ricemath.outdoorsound.shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)
[r, err] = ricemath.outdoorsound.shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | double or single array | m | source height above ground | finite and at least 0 |
| `receiver_height` | double or single array | m | receiver height above ground | finite and at least 0 |
| `sound_speed` | double or single array | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | double or single array | 1/s | change in sound speed per metre of height | any finite value |

**Result:** Start distance of the shadow zone in m. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.shadow_zone_distance(1.5, 1.5, 340, -0.1)
```

Printed result:

```text
r = 201.97
```

**Method:** Uses the limiting circular rays for a linear sound speed profile.

### `point_source_level`

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Call:**

```matlab
r = ricemath.outdoorsound.point_source_level(sound_power_level, directivity_factor, distance)
[r, err] = ricemath.outdoorsound.point_source_level(sound_power_level, directivity_factor, distance)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | double or single array | dB re 1 pW | source sound power level | any finite value |
| `directivity_factor` | double or single array | no unit | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| `distance` | double or single array | m | distance from the source | finite and greater than 0 |

**Result:** Sound pressure level in dB re 20 micropascals. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.point_source_level(100, 1, 10)
```

Printed result:

```text
r = 69.008
```

**Method:** Uses spherical spreading with the supplied directivity factor.

### `divergence_between`

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Call:**

```matlab
r = ricemath.outdoorsound.divergence_between(reference_distance, distance)
[r, err] = ricemath.outdoorsound.divergence_between(reference_distance, distance)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `reference_distance` | double or single array | m | starting source-to-receiver distance | finite and greater than 0 |
| `distance` | double or single array | m | distance from the source | finite and greater than 0 |

**Result:** Spreading loss in dB; negative when the new distance is smaller. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.divergence_between(10, 20)
```

Printed result:

```text
r = 6.0206
```

**Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### `line_source_level`

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Call:**

```matlab
r = ricemath.outdoorsound.line_source_level(sound_power_level, distance)
[r, err] = ricemath.outdoorsound.line_source_level(sound_power_level, distance)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | double or single array | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | double or single array | m | perpendicular distance to the line | finite and greater than 0 |

**Result:** Sound pressure level in dB re 20 micropascals. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.line_source_level(100, 10)
```

Printed result:

```text
r = 83.979
```

**Method:** Adds the sound energy of an infinite line of independent point sources.

### `finite_line_source_level`

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Call:**

```matlab
r = ricemath.outdoorsound.finite_line_source_level(sound_power_level, distance, start, end_)
[r, err] = ricemath.outdoorsound.finite_line_source_level(sound_power_level, distance, start, end_)
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | double or single array | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | double or single array | m | perpendicular distance to the line | finite and greater than 0 |
| `start` | double or single array | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| `end` | double or single array | m | second endpoint in the same coordinates | finite and greater than `start` |

**Result:** Sound pressure level in dB re 20 micropascals. The result is `double`, or `single` if an input is `single`.

**Errors:**

| Exception | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input breaks a limit in the table, or has a wrong size or type. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

**Example:**

```matlab
r = ricemath.outdoorsound.finite_line_source_level(100, 10, -5, 5)
```

Printed result:

```text
r = 78.680
```

**Method:** Adds the sound energy over the segment using a stable angle difference.

### `version`

**In plain words:** Tells you the version text of the library that your program uses.

**Call:**

```matlab
r = ricemath.outdoorsound.version()
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| none | | | | |

**Result:** Returns the version as a character row.

**Errors:**

This function has no error.

**Example:**

```matlab
r = ricemath.outdoorsound.version()
```

Printed result:

```text
r = 0.1.2
```

**Method:** Reads the version text from the C library.

## Errors

Each function has two forms.

- `r = f(...)` stops with an error. The identifier is `ricemath:outdoorsound:<kind name>`.
- `[r, err] = f(...)` does not stop for an error of the C library. `r` is `[]` and `err` is a struct. On success, `err` is `[]`.

The struct has `status`, `kind_name` and `message`. It can also have `field`, `expected`, `found`,
`index`, `expected_value` and `found_value`.

| Identifier | Cause | Fix |
|---|---|---|
| `ricemath:outdoorsound:invalid_input` | An input is not permitted. | Change the input that the message names. |
| `ricemath:outdoorsound:no_value` | The inputs give no finite result. | Use inputs that give a finite result. |

## Number types

Inputs are real `double`, `single` or `logical` arrays.
If one input is `single`, the calculation uses single precision and gives `single`.
Arrays of the same size are calculated element by element. A scalar is used for all elements.
Vector and two-number arguments are not expanded.

## Accuracy

The results have the same bits as the results of the Rust library for the same inputs.
The accuracy of a model is limited by its physical assumptions.

## Release notes

Version 0.1.1: first MATLAB and Octave functions.

## Help

Type `help ricemath.outdoorsound.point_source_level` to read the text of a function.
Report a problem at <https://github.com/ricemath/ricemath-outdoor-sound/issues>.

## Technical notes

The names on the next line are number operations of the Rust library. They have no MATLAB function.

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

**Bits.** The wrappers pass each value to the C library without MATLAB arithmetic.

**Lint.** Run `mh_style matlab` and `mh_lint matlab` (miss_hit). The folder `matlab/generated/` is excluded.
The C gateway is `matlab/src/mex_core.c`.

**Generated files.** Run `python3 -I tools/matlab/gen_mex.py --check` to find a changed wrapper.

**Tests.** Build the MEX file, then run the tests. The replay test reads the Rust results.

```sh
cargo run --locked --manifest-path wasm/Cargo.toml --example fixture_results > target/matlab/results.tsv
RICEMATH_OUTDOOR_SOUND_RESULTS=target/matlab/results.tsv octave --norc --quiet --eval "addpath('matlab/src','matlab/generated','matlab/tests','target/matlab'); exit(run_tests() > 0)"
```

**Lint exceptions.** In a MATLAB file, write `% mh:ignore_style` at the end of the line, with the reason.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->

