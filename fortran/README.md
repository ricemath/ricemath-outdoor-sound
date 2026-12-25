# ricemath-outdoorsound for Fortran

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
For example, you can estimate how much a pump can be heard at a nearby house.
You write Fortran. A compiled C library does the calculation.

The [source folder](https://github.com/ricemath/ricemath-outdoor-sound/tree/main/fortran) holds the Fortran package.

## Install

You need gfortran, the Fortran Package Manager (`fpm`), and Rust with `cargo` to build the C library.
These steps are for Linux.

Get the source and build the C library:

```sh
git clone https://github.com/ricemath/ricemath-outdoor-sound.git
cd ricemath-outdoor-sound
cargo build --release -p ricemath-outdoor-sound-capi
export LIBRARY_PATH="$PWD/target/release"
export LD_LIBRARY_PATH="$PWD/target/release"
```

`LIBRARY_PATH` lets the compiler find the library.
`LD_LIBRARY_PATH` lets your program find it when it runs.

To use the package in your own `fpm` project, add this to your `fpm.toml`.
Change the path to the place of your copy:

```toml
[dependencies]
ricemath_outdoorsound = { path = "../ricemath-outdoor-sound/fortran" }
```

Then write `use ricemath_outdoorsound` in your program.

## Example

A pump gives 100 dB of sound power. A listener is 50 m away.

```fortran
program traffic
    use, intrinsic :: iso_fortran_env, only: real64
    use ricemath_outdoorsound
    implicit none
    type(outdoorsound_status) :: status
    real(real64) :: level, loss_per_metre, vapour, at_listener

    ! A small source of 100 dB sound power, 50 m from the listener.
    call point_source_level(100.0_real64, 1.0_real64, 50.0_real64, level, status)
    if (.not. status%ok()) error stop 'spreading failed'
    ! Water vapour at 20 degrees Celsius, 50 percent humidity.
    call molar_concentration_water_vapour(50.0_real64, 293.15_real64, 101325.0_real64, vapour, status)
    if (.not. status%ok()) error stop 'water vapour failed'
    ! The air loss is a number that you give, here 0.005 dB per metre.
    loss_per_metre = 0.005_real64
    at_listener = level - loss_per_metre * 50.0_real64
    print '(a, f0.2, a)', 'after spreading: ', level, ' dB'
    print '(a, f0.2, a)', 'at the listener: ', at_listener, ' dB'

    ! A wrong input does not stop the program.
    call molar_concentration_water_vapour(150.0_real64, 293.15_real64, 101325.0_real64, vapour, status)
    print '(4a)', 'error in ', trim(status%field), ': ', trim(status%reason)
end program traffic
```

To run it, type this in the `fortran` folder:

```sh
fpm run --example traffic
```

The output is:

<!-- expected output of fortran/example/traffic.f90 -->
```text
after spreading: 55.03 dB
at the listener: 54.78 dB
error in relative_humidity: must be in the stated closed range
```

## How to read an error

No call stops your program. Each call has a last argument, `status`, of type `outdoorsound_status`.
Check `status%ok()` after the call. When it is false, the result argument keeps the value it had before.

- `status%kind`: `OUTDOORSOUND_INVALID_INPUT` for a wrong input, `OUTDOORSOUND_NO_VALUE` when no finite result exists. Other kinds are `OUTDOORSOUND_NULL_POINTER`, `OUTDOORSOUND_PANIC` and `OUTDOORSOUND_UNKNOWN_ERROR`.
- `status%field`: the name of the wrong input. It is blank when no single input is the cause.
- `status%reason`: a short sentence about the cause.
- `status%position`: the place of the wrong input in the argument list of the C function, counted from 1. It is 0 when unknown.
- `status%code`: the full number from the C library. Zero means success.
- `status%expected`, `status%found`, `status%index`, `status%expected_value`, `status%found_value`: more numbers about the error. Each one is set only when its flag, such as `status%has_found`, is true.

Three more functions help: `error_kind(code)` gives the kind of a code, `error_kind_name(code)` gives its name, and `version()` gives the version of the C library.

## Measured inputs and uncertainty

Plain calls do not change: the plain example above gives the same results, types and errors as before.
Each calculation also has a call of the same name that takes one `measured` value for each input, in
the order of the plain call, and an optional correlation matrix (n by n; the default is independent
inputs). A `measured` input holds `value` and `std_dev`; a `std_dev` of zero is an exact input.

```fortran
type(uncertain_result) :: res
! Plain call.
call line_source_level(100.0_real64, 50.0_real64, level, status)
! Measured call: the same inputs with a standard deviation.
call line_source_level(measured(100.0_real64, 1.0_real64), measured(50.0_real64, 0.5_real64), res, status)
print *, res%value(1), res%std_dev(1), res%gradient(1, :)
print *, note_text(res, 1)
```

`res%value`, `res%std_dev` and `res%gradient(output, input)` hold the results; a complex result has the
real part in output 1 and the imaginary part in output 2. `res%note(k)` is the note of output k, and
`note_text(res, k)` (or `note_text(note)`) gives its text: a near_limit note names the input that is
within two standard deviations of its limit. An invalid `std_dev` (negative, infinite or NaN) gives a
status of kind `OUTDOORSOUND_BAD_STD_DEV` that names `std_dev`. When no single slope exists, the call
gives kind `OUTDOORSOUND_UNAVAILABLE`. Only the real64 type has measured calls.

## Functions

Give all real numbers of one call in the same precision: `real(real64)` or `real(real32)`.
The same name works for both.
A complex value is a Fortran `complex` of that precision.
A point is an array of two numbers, `[x, y]`.
A list is a one-dimensional array.
In each call, `out` receives the result.
The package gives equations only. You supply each value that a standard gives in a table.

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

The line above lists helper functions of the Rust number type. Fortran has its own numbers and functions.

## Air absorption

### saturation_pressure_ratio

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Call:** `call saturation_pressure_ratio(temperature, out, status)`

**Inputs:**

- `temperature` (K): air temperature; finite and greater than 0.

**Result:** Saturation pressure divided by 101325 Pa, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### molar_concentration_water_vapour

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Call:** `call molar_concentration_water_vapour(relative_humidity, temperature, pressure, out, status)`

**Inputs:**

- `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Water vapour molar concentration, in percent.

**It fails when:** An input breaks a limit above, or the result is not finite.

### relaxation_frequency_oxygen

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `call relaxation_frequency_oxygen(molar_concentration, pressure, out, status)`

**Inputs:**

- `molar_concentration` (%): water molecule share; finite and at least 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Oxygen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

### relaxation_frequency_nitrogen

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `call relaxation_frequency_nitrogen(molar_concentration, temperature, pressure, out, status)`

**Inputs:**

- `molar_concentration` (%): water molecule share; finite and at least 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Nitrogen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

### attenuation_coefficient

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Call:** `call attenuation_coefficient(frequency, temperature, relative_humidity, pressure, out, status)`

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

## Spreading

### point_source_level

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Call:** `call point_source_level(sound_power_level, directivity_factor, distance, out, status)`

**Inputs:**

- `sound_power_level` (dB re 1 pW): source sound power level; any finite value.
- `directivity_factor` (no unit): power ratio in the receiver direction compared with an equal source in all directions; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

### divergence_between

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Call:** `call divergence_between(reference_distance, distance, out, status)`

**Inputs:**

- `reference_distance` (m): starting source-to-receiver distance; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Spreading loss in dB; negative when the new distance is smaller.

**It fails when:** An input breaks a limit above, or the result is not finite.

### line_source_level

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Call:** `call line_source_level(sound_power_level, distance, out, status)`

**Inputs:**

- `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

### finite_line_source_level

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Call:** `call finite_line_source_level(sound_power_level, distance, start, end, out, status)`

**Inputs:**

- `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.
- `start` (m): first endpoint along the line, measured from the nearest point to the receiver; any finite value.
- `end` (m): second endpoint in the same coordinates; finite and greater than `start`.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

## Ground reflection

### delany_bazley_impedance

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Call:** `call delany_bazley_impedance(frequency, flow_resistivity, out, status)`

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `flow_resistivity` (Pa s/m²): resistance to air flow through the ground; finite and greater than 0.

**Result:** Complex normalized ground impedance, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### plane_wave_reflection_coefficient

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Call:** `call plane_wave_reflection_coefficient(impedance, cos_angle, out, status)`

**Inputs:**

- `impedance` (no unit): complex normalized surface impedance; finite real part at least 0 and any finite imaginary part.
- `cos_angle` (no unit): cosine of the incoming angle from the surface normal; finite, from 0 to 1 inclusive.

**Result:** Complex reflection coefficient, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

## Ground paths

### path_length_difference

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Call:** `call path_length_difference(source_height, receiver_height, distance, out, status)`

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**It fails when:** An input breaks a limit above, or the result is not finite.

### specular_cos_angle

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Call:** `call specular_cos_angle(source_height, receiver_height, distance, out, status)`

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### two_ray_excess_attenuation

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Call:** `call two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection, out, status)`

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.
- `wavenumber` (rad/m): phase change per metre of travel; finite and greater than 0.
- `reflection` (no unit): complex reflected-wave coefficient; each part can be any finite value.

**Result:** Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

**It fails when:** An input breaks a limit above, the waves cancel exactly, or the result is not finite.

## Barriers

### barrier_path_difference

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Call:** `call barrier_path_difference(source, edge, receiver, out, status)`

**Inputs:**

- `source` (m): source coordinates `[x, y]`; each coordinate finite.
- `edge` (m): barrier edge coordinates `[x, y]`; each coordinate finite.
- `receiver` (m): listener coordinates `[x, y]`; each finite, with receiver x greater than source x.

**Result:** Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### fresnel_number

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Call:** `call fresnel_number(path_difference, wavelength, out, status)`

**Inputs:**

- `path_difference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.

**Result:** Signed Fresnel number, with no unit; negative values are retained.

**It fails when:** An input breaks a limit above, or the result is not finite.

### barrier_attenuation

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Call:** `call barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor, out, status)`

**Inputs:**

- `path_difference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.
- `c2` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `c3` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `meteorological_factor` (no unit): caller-supplied weather factor; finite, greater than 0 and at most 1.

**Result:** Barrier attenuation in dB; no upper limit is applied.

**It fails when:** An input breaks a limit above, the logarithm input is not positive, or the result is not finite.

### kurze_anderson_attenuation

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Call:** `call kurze_anderson_attenuation(fresnel_number, out, status)`

**Inputs:**

- `fresnel_number` (no unit): extra path measure relative to the wavelength; finite and at least 0.

**Result:** Barrier attenuation in dB; the value at zero is 5 dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

## Bent sound paths

### ray_radius_of_curvature

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Call:** `call ray_radius_of_curvature(sound_speed, gradient, launch_angle, out, status)`

**Inputs:**

- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.

**Result:** Ray radius in m.

**It fails when:** An input breaks a limit above, the gradient is zero, or the result is not finite.

### ray_height

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Call:** `call ray_height(sound_speed, gradient, launch_angle, distance, out, status)`

**Inputs:**

- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.
- `distance` (m): horizontal distance from the launch point; finite and at least 0.

**Result:** Ray height relative to the launch point in m; it can be negative.

**It fails when:** An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite.

### shadow_zone_distance

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Call:** `call shadow_zone_distance(source_height, receiver_height, sound_speed, gradient, out, status)`

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.

**Result:** Start distance of the shadow zone in m.

**It fails when:** An input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite.

## Combined sound levels

### receiver_level

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Call:** `call receiver_level(sound_power_level, directivity_correction, attenuations, out, status)`

**Inputs:**

- `sound_power_level` (dB re 1 pW): source sound power level; any finite value.
- `directivity_correction` (dB): level change in the receiver direction; any finite value.
- `attenuations` (dB): list of level losses; each entry finite, including negative values; an empty list is valid.

**Result:** Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**It fails when:** An input breaks a limit above, or the result is not finite.

### meteorological_correction

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Call:** `call meteorological_correction(c0, source_height, receiver_height, distance, out, status)`

**Inputs:**

- `c0` (dB): caller-supplied weather constant; finite and at least 0.
- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Weather correction in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

### a_weighted_level

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Call:** `call a_weighted_level(band_levels, a_corrections, out, status)`

**Inputs:**

- `band_levels` (dB): nonempty list of sound levels; each entry finite.
- `a_corrections` (dB): hearing corrections in matching band order; each entry finite and list length equal to `band_levels`.

**Result:** Combined A-weighted level in dB, with the same reference as the band levels.

**It fails when:** An input breaks a limit above, or the result is not finite.

### ground_attenuation_alternative

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Call:** `call ground_attenuation_alternative(mean_height, distance, out, status)`

**Inputs:**

- `mean_height` (m): mean sound path height above ground; finite and at least 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Ground attenuation in dB, at least 0.

**It fails when:** An input breaks a limit above, or the result is not finite.

## Release notes

**Fortran 0.1.2, 2026-12-17**

- The first Fortran package gives all 25 outdoor sound functions, in double and single precision.
- It reports each error in a status value and does not stop the program.

## Help

Report a problem or ask a question at [the issue tracker](https://github.com/ricemath/ricemath-outdoor-sound/issues).

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
