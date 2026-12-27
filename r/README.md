# ricemathoutdoorsound

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

## In plain words

This package helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
You can use it in R scripts to build noise studies.
For example, you can estimate how much a pump can be heard at a nearby house.
The calculations run in a compiled C library, so they are fast.

## Install

You need R 4.0 or later, a C compiler, and Rust (`cargo`). The package calls the C library of the project, so build that library first. Run these commands in a shell, from the first line to the last, in a new folder:

```sh
git clone https://github.com/ricemath/ricemath-outdoor-sound.git
cd ricemath-outdoor-sound
cargo build --release -p ricemath-outdoor-sound-capi
PKG_CPPFLAGS="-I$PWD/capi/include" \
PKG_LIBS="$PWD/target/release/libricemath_outdoor_sound_capi.a -ldl -lpthread -lm" \
  R CMD INSTALL r
```

The two variables tell the R build where the C header and the library are. The library file ends in `.a` on Linux and macOS.

Then load it in R:

```r
library(ricemathoutdoorsound)
```

## Quick start

Units are SI: hertz, kelvin, pascal, metre and metre per second. Relative humidity is in percent.
Levels and attenuations are in decibels (dB).

```r
library(ricemathoutdoorsound)

# 20 degrees C, 50 percent relative humidity, 1 atm.
vapour <- molar_concentration_water_vapour(50, 293.15, 101325)
cat(sprintf("water vapour: %.5f percent\n", vapour))

# A point source of 100 dB at 50 m.
cat(sprintf("level: %.2f dB\n", point_source_level(100, 1, 50)))

# Source, barrier edge and receiver as c(x, y) in metres; wavelength 0.343 m.
path <- barrier_path_difference(c(0, 1), c(20, 4), c(50, 1.5))
number <- fresnel_number(path, 0.343)
cat(sprintf("barrier: %.2f dB\n", kurze_anderson_attenuation(number)))
```

```text
water vapour: 1.15304 percent
level: 55.03 dB
barrier: 15.78 dB
```

## How to read an error

A function that gets an input it cannot use stops with an R error.
The error has the class `ricemath_outdoorsound_error`. You can catch it with `tryCatch`, and R goes on.
The field `kind` tells the type of fault, the field `input` names the argument, and `status` is the code of the C library.
This program shows an error. The humidity 150 percent is not possible.

```r
library(ricemathoutdoorsound)

err <- tryCatch(molar_concentration_water_vapour(150, 293.15, 101325),
                error = function(e) e)
cat("kind:", err$kind, "\n")
cat("input:", err$input, "\n")
```

```text
kind: invalid_input
input: relative_humidity
```

Change the value that the field `input` names, and call the function again.
The function `error_kind_name` turns a status code into its name, and `rm_version` gives the version of the library.

## Functions

### saturation_pressure_ratio

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Call:** `saturation_pressure_ratio(temperature)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `temperature` (K): air temperature; finite and greater than 0.

**Result:** Saturation pressure divided by 101325 Pa, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the saturation pressure equation of ISO 9613-1.

### molar_concentration_water_vapour

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Call:** `molar_concentration_water_vapour(relative_humidity, temperature, pressure)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Water vapour molar concentration, in percent.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### relaxation_frequency_oxygen

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `relaxation_frequency_oxygen(molar_concentration, pressure)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `molar_concentration` (%): water molecule share; finite and at least 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Oxygen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### relaxation_frequency_nitrogen

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `relaxation_frequency_nitrogen(molar_concentration, temperature, pressure)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `molar_concentration` (%): water molecule share; finite and at least 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Nitrogen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### attenuation_coefficient

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Call:** `attenuation_coefficient(frequency, temperature, relative_humidity, pressure)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

## Spreading

### point_source_level

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Call:** `point_source_level(sound_power_level, directivity_factor, distance)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `sound_power_level` (dB re 1 pW): source sound power level; any finite value.
- `directivity_factor` (no unit): power ratio in the receiver direction compared with an equal source in all directions; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses spherical spreading with the supplied directivity factor.

### divergence_between

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Call:** `divergence_between(reference_distance, distance)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `reference_distance` (m): starting source-to-receiver distance; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Spreading loss in dB; negative when the new distance is smaller.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### line_source_level

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Call:** `line_source_level(sound_power_level, distance)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Adds the sound energy of an infinite line of independent point sources.

### finite_line_source_level

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Call:** `finite_line_source_level(sound_power_level, distance, start, end)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.
- `start` (m): first endpoint along the line, measured from the nearest point to the receiver; any finite value.
- `end` (m): second endpoint in the same coordinates; finite and greater than `start`.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Adds the sound energy over the segment using a stable angle difference.

## Ground reflection

### delany_bazley_impedance

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Call:** `delany_bazley_impedance(frequency, flow_resistivity)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `flow_resistivity` (Pa s/m²): resistance to air flow through the ground; finite and greater than 0.

**Result:** Complex normalized ground impedance, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the one-parameter Delany-Bazley ground model.

### plane_wave_reflection_coefficient

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Call:** `plane_wave_reflection_coefficient(impedance, cos_angle)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `impedance` (no unit): complex normalized surface impedance; finite real part at least 0 and any finite imaginary part.
- `cos_angle` (no unit): cosine of the incoming angle from the surface normal; finite, from 0 to 1 inclusive.

**Result:** Complex reflection coefficient, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the plane-wave impedance relation with stable complex division.

## Ground paths

### path_length_difference

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Call:** `path_length_difference(source_height, receiver_height, distance)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### specular_cos_angle

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Call:** `specular_cos_angle(source_height, receiver_height, distance)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the source and receiver heights and the reflected path length.

### two_ray_excess_attenuation

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Call:** `two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, reflection)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.
- `wavenumber` (rad/m): phase change per metre of travel; finite and greater than 0.
- `reflection` (no unit): complex reflected-wave coefficient; each part can be any finite value.

**Result:** Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

**It fails when:** An input breaks a limit above, the waves cancel exactly, or the result is not finite.

**Method:** Adds the direct and reflected complex waves using a stable path difference.

## Barriers

### barrier_path_difference

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Call:** `barrier_path_difference(source, edge, receiver)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `source` (m): source coordinates `[x, y]`; each coordinate finite.
- `edge` (m): barrier edge coordinates `[x, y]`; each coordinate finite.
- `receiver` (m): listener coordinates `[x, y]`; each finite, with receiver x greater than source x.

**Result:** Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses cross products to avoid loss of precision near the direct line.

### fresnel_number

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Call:** `fresnel_number(path_difference, wavelength)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `path_difference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.

**Result:** Signed Fresnel number, with no unit; negative values are retained.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Scales the path difference by the wavelength.

### barrier_attenuation

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Call:** `barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `path_difference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.
- `c2` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `c3` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `meteorological_factor` (no unit): caller-supplied weather factor; finite, greater than 0 and at most 1.

**Result:** Barrier attenuation in dB; no upper limit is applied.

**It fails when:** An input breaks a limit above, the logarithm input is not positive, or the result is not finite.

**Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### kurze_anderson_attenuation

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Call:** `kurze_anderson_attenuation(fresnel_number)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `fresnel_number` (no unit): extra path measure relative to the wavelength; finite and at least 0.

**Result:** Barrier attenuation in dB; the value at zero is 5 dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the Kurze-Anderson approximation with a separate zero case.

## Bent sound paths

### ray_radius_of_curvature

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Call:** `ray_radius_of_curvature(sound_speed, gradient, launch_angle)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.

**Result:** Ray radius in m.

**It fails when:** An input breaks a limit above, the gradient is zero, or the result is not finite.

**Method:** Uses the circular ray relation for a linear sound speed profile.

### ray_height

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Call:** `ray_height(sound_speed, gradient, launch_angle, distance)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.
- `distance` (m): horizontal distance from the launch point; finite and at least 0.

**Result:** Ray height relative to the launch point in m; it can be negative.

**It fails when:** An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite.

**Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### shadow_zone_distance

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Call:** `shadow_zone_distance(source_height, receiver_height, sound_speed, gradient)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.

**Result:** Start distance of the shadow zone in m.

**It fails when:** An input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite.

**Method:** Uses the limiting circular rays for a linear sound speed profile.

## Combined sound levels

### receiver_level

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Call:** `receiver_level(sound_power_level, directivity_correction, attenuations)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `sound_power_level` (dB re 1 pW): source sound power level; any finite value.
- `directivity_correction` (dB): level change in the receiver direction; any finite value.
- `attenuations` (dB): list of level losses; each entry finite, including negative values; an empty list is valid.

**Result:** Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### meteorological_correction

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Call:** `meteorological_correction(c0, source_height, receiver_height, distance)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `c0` (dB): caller-supplied weather constant; finite and at least 0.
- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Weather correction in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### a_weighted_level

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Call:** `a_weighted_level(band_levels, a_corrections)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `band_levels` (dB): nonempty list of sound levels; each entry finite.
- `a_corrections` (dB): hearing corrections in matching band order; each entry finite and list length equal to `band_levels`.

**Result:** Combined A-weighted level in dB, with the same reference as the band levels.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### ground_attenuation_alternative

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Call:** `ground_attenuation_alternative(mean_height, distance)`. Give each input as a number, or as a numeric vector where the input is a list of numbers.

**Inputs:**

- `mean_height` (m): mean sound path height above ground; finite and at least 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Ground attenuation in dB, at least 0.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

## Complex numbers

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

## Release notes

**R 0.1.1, 2026-12-17**

- The package brings the outdoor sound functions to R.
- Functions work on double precision numbers.
- A rejected input signals an error of class `ricemath_outdoorsound_error`.

## Source

The source is in the folder [r](https://github.com/ricemath/ricemath-outdoor-sound/tree/main/r).

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
