# Excel XLL for outdoor sound

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#perl) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#matlab) | [C# and .NET (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#csharp) | [Excel (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb)

The XLL is an Excel add-in file. It gives Excel 25 functions to estimate how much sound reaches a place outdoors: air absorption, barriers, ground, reflection, ray bending and spreading. Each function is a cell formula. The names start with `OUTDOORSOUND.`. The add-in is not signed and not published.

Use 64-bit Excel for Windows. If you use the Office.js add-in, do not load the XLL too: the two use the same names `OUTDOORSOUND.<ID>`, so load only one. The XLL runs on the Windows desktop only, needs no web server and is faster on large sheets.

## Install

These steps are for the owner of the computer.

1. Build the file (see Technical notes). The output is `target/xll/ricemath_outdoorsound.xll`.
2. Copy the file to a trusted folder.
3. The add-in is never signed (owner decision D55). Right-click the file, choose Properties, tick Unblock, then choose OK.
4. In Excel, choose File > Options > Add-ins. In the Manage box choose Excel Add-ins, then Go, then Browse. Choose the file.
5. Windows SmartScreen or Excel can show a warning for an unsigned add-in. Read the warning, then continue only if you trust the file.

The build has no signing step and no certificate placeholder.

## Quick start

Type these formulas in a cell. The values are checked by the test harness.

<!-- expected output of the XLL harness example -->
```text
OUTDOORSOUND.SATURATION_PRESSURE_RATIO(293.15) = 0.0230607495976
OUTDOORSOUND.FRESNEL_NUMBER(0.5, 0.25) = 4
OUTDOORSOUND.DIVERGENCE_BETWEEN(1, 100) = 40
OUTDOORSOUND.SATURATION_PRESSURE_RATIO(-5) = #NUM!
```

The last line is an error case: a temperature below zero gives `#NUM!`.

## Functions

| Excel name | C function | Arguments |
| --- | --- | --- |
| `OUTDOORSOUND.SATURATION_PRESSURE_RATIO` | `rm_outdoorsound_saturation_pressure_ratio` | `temperature` |
| `OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR` | `rm_outdoorsound_molar_concentration_water_vapour` | `relativeHumidity,temperature,pressure` |
| `OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN` | `rm_outdoorsound_relaxation_frequency_oxygen` | `molarConcentration,pressure` |
| `OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN` | `rm_outdoorsound_relaxation_frequency_nitrogen` | `molarConcentration,temperature,pressure` |
| `OUTDOORSOUND.ATTENUATION_COEFFICIENT` | `rm_outdoorsound_attenuation_coefficient` | `frequency,temperature,relativeHumidity,pressure` |
| `OUTDOORSOUND.BARRIER_PATH_DIFFERENCE` | `rm_outdoorsound_barrier_path_difference` | `source,edge,receiver` |
| `OUTDOORSOUND.FRESNEL_NUMBER` | `rm_outdoorsound_fresnel_number` | `pathDifference,wavelength` |
| `OUTDOORSOUND.BARRIER_ATTENUATION` | `rm_outdoorsound_barrier_attenuation` | `pathDifference,wavelength,c2,c3,meteorologicalFactor` |
| `OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION` | `rm_outdoorsound_kurze_anderson_attenuation` | `fresnelNumber` |
| `OUTDOORSOUND.RECEIVER_LEVEL` | `rm_outdoorsound_receiver_level` | `soundPowerLevel,directivityCorrection,attenuations` |
| `OUTDOORSOUND.METEOROLOGICAL_CORRECTION` | `rm_outdoorsound_meteorological_correction` | `c0,sourceHeight,receiverHeight,distance` |
| `OUTDOORSOUND.A_WEIGHTED_LEVEL` | `rm_outdoorsound_a_weighted_level` | `bandLevels,aCorrections` |
| `OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE` | `rm_outdoorsound_ground_attenuation_alternative` | `meanHeight,distance` |
| `OUTDOORSOUND.PATH_LENGTH_DIFFERENCE` | `rm_outdoorsound_path_length_difference` | `sourceHeight,receiverHeight,distance` |
| `OUTDOORSOUND.SPECULAR_COS_ANGLE` | `rm_outdoorsound_specular_cos_angle` | `sourceHeight,receiverHeight,distance` |
| `OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION` | `rm_outdoorsound_two_ray_excess_attenuation` | `sourceHeight,receiverHeight,distance,wavenumber,reflection` |
| `OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE` | `rm_outdoorsound_delany_bazley_impedance` | `frequency,flowResistivity` |
| `OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT` | `rm_outdoorsound_plane_wave_reflection_coefficient` | `impedance,cosAngle` |
| `OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE` | `rm_outdoorsound_ray_radius_of_curvature` | `soundSpeed,gradient,launchAngle` |
| `OUTDOORSOUND.RAY_HEIGHT` | `rm_outdoorsound_ray_height` | `soundSpeed,gradient,launchAngle,distance` |
| `OUTDOORSOUND.SHADOW_ZONE_DISTANCE` | `rm_outdoorsound_shadow_zone_distance` | `sourceHeight,receiverHeight,soundSpeed,gradient` |
| `OUTDOORSOUND.POINT_SOURCE_LEVEL` | `rm_outdoorsound_point_source_level` | `soundPowerLevel,directivityFactor,distance` |
| `OUTDOORSOUND.DIVERGENCE_BETWEEN` | `rm_outdoorsound_divergence_between` | `referenceDistance,distance` |
| `OUTDOORSOUND.LINE_SOURCE_LEVEL` | `rm_outdoorsound_line_source_level` | `soundPowerLevel,distance` |
| `OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL` | `rm_outdoorsound_finite_line_source_level` | `soundPowerLevel,distance,start,end` |

### `OUTDOORSOUND.SATURATION_PRESSURE_RATIO`
**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.
**Call:** `=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(temperature)`  
**Inputs:** Temperature in K. Ratio of pressures, dimensionless.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_saturation_pressure_ratio` of the C library.

### `OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR`
**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.
**Call:** `=OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR(relativeHumidity, temperature, pressure)`  
**Inputs:** Relative humidity in percent, temperature in K, pressure in Pa.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_molar_concentration_water_vapour` of the C library.

### `OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN`
**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.
**Call:** `=OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN(molarConcentration, pressure)`  
**Inputs:** Molar concentration of water vapour in percent, pressure in Pa.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_relaxation_frequency_oxygen` of the C library.

### `OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN`
**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.
**Call:** `=OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN(molarConcentration, temperature, pressure)`  
**Inputs:** Molar concentration of water vapour in percent, temperature in K, pressure in Pa.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_relaxation_frequency_nitrogen` of the C library.

### `OUTDOORSOUND.ATTENUATION_COEFFICIENT`
**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.
**Call:** `=OUTDOORSOUND.ATTENUATION_COEFFICIENT(frequency, temperature, relativeHumidity, pressure)`  
**Inputs:** Frequency in Hz, temperature in K, relative humidity in percent, pressure in Pa.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_attenuation_coefficient` of the C library.

### `OUTDOORSOUND.BARRIER_PATH_DIFFERENCE`
**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.
**Call:** `=OUTDOORSOUND.BARRIER_PATH_DIFFERENCE(source, edge, receiver)`  
**Inputs:** Source, edge and receiver are points x,y in m, each a row of 2 cells.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_barrier_path_difference` of the C library.

### `OUTDOORSOUND.FRESNEL_NUMBER`
**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.
**Call:** `=OUTDOORSOUND.FRESNEL_NUMBER(pathDifference, wavelength)`  
**Inputs:** Path difference in m, wavelength in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_fresnel_number` of the C library.

### `OUTDOORSOUND.BARRIER_ATTENUATION`
**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.
**Call:** `=OUTDOORSOUND.BARRIER_ATTENUATION(pathDifference, wavelength, c2, c3, meteorologicalFactor)`  
**Inputs:** Path difference in m, wavelength in m, c2 and c3 and the meteorological factor dimensionless.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_barrier_attenuation` of the C library.

### `OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION`
**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.
**Call:** `=OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION(fresnelNumber)`  
**Inputs:** Fresnel number, dimensionless.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_kurze_anderson_attenuation` of the C library.

### `OUTDOORSOUND.RECEIVER_LEVEL`
**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.
**Call:** `=OUTDOORSOUND.RECEIVER_LEVEL(soundPowerLevel, directivityCorrection, attenuations)`  
**Inputs:** Sound power level in dB, directivity correction in dB, attenuations in dB as one row.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_receiver_level` of the C library.

### `OUTDOORSOUND.METEOROLOGICAL_CORRECTION`
**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.
**Call:** `=OUTDOORSOUND.METEOROLOGICAL_CORRECTION(c0, sourceHeight, receiverHeight, distance)`  
**Inputs:** C0 in dB, heights in m, distance in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_meteorological_correction` of the C library.

### `OUTDOORSOUND.A_WEIGHTED_LEVEL`
**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.
**Call:** `=OUTDOORSOUND.A_WEIGHTED_LEVEL(bandLevels, aCorrections)`  
**Inputs:** Band levels in dB and A corrections in dB, each one row of equal length.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_a_weighted_level` of the C library.

### `OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE`
**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.
**Call:** `=OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE(meanHeight, distance)`  
**Inputs:** Mean height in m, distance in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_ground_attenuation_alternative` of the C library.

### `OUTDOORSOUND.PATH_LENGTH_DIFFERENCE`
**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.
**Call:** `=OUTDOORSOUND.PATH_LENGTH_DIFFERENCE(sourceHeight, receiverHeight, distance)`  
**Inputs:** Heights in m, distance in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_path_length_difference` of the C library.

### `OUTDOORSOUND.SPECULAR_COS_ANGLE`
**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.
**Call:** `=OUTDOORSOUND.SPECULAR_COS_ANGLE(sourceHeight, receiverHeight, distance)`  
**Inputs:** Heights in m, distance in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_specular_cos_angle` of the C library.

### `OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION`
**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.
**Call:** `=OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION(sourceHeight, receiverHeight, distance, wavenumber, reflection)`  
**Inputs:** Heights in m, distance in m, wavenumber in rad per m, reflection coefficient as one row re,im.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_two_ray_excess_attenuation` of the C library.

### `OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE`
**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.
**Call:** `=OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE(frequency, flowResistivity)`  
**Inputs:** Frequency in Hz, flow resistivity in Pa s per m2.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_delany_bazley_impedance` of the C library.

### `OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT`
**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.
**Call:** `=OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT(impedance, cosAngle)`  
**Inputs:** Impedance as one row re,im, cosine of the angle.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_plane_wave_reflection_coefficient` of the C library.

### `OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE`
**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.
**Call:** `=OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE(soundSpeed, gradient, launchAngle)`  
**Inputs:** Sound speed in m per s, gradient in 1 per s, launch angle in rad.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_ray_radius_of_curvature` of the C library.

### `OUTDOORSOUND.RAY_HEIGHT`
**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.
**Call:** `=OUTDOORSOUND.RAY_HEIGHT(soundSpeed, gradient, launchAngle, distance)`  
**Inputs:** Sound speed in m per s, gradient in 1 per s, launch angle in rad, distance in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_ray_height` of the C library.

### `OUTDOORSOUND.SHADOW_ZONE_DISTANCE`
**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.
**Call:** `=OUTDOORSOUND.SHADOW_ZONE_DISTANCE(sourceHeight, receiverHeight, soundSpeed, gradient)`  
**Inputs:** Heights in m, sound speed in m per s, gradient in 1 per s.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_shadow_zone_distance` of the C library.

### `OUTDOORSOUND.POINT_SOURCE_LEVEL`
**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.
**Call:** `=OUTDOORSOUND.POINT_SOURCE_LEVEL(soundPowerLevel, directivityFactor, distance)`  
**Inputs:** Sound power level in dB, directivity factor dimensionless, distance in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_point_source_level` of the C library.

### `OUTDOORSOUND.DIVERGENCE_BETWEEN`
**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.
**Call:** `=OUTDOORSOUND.DIVERGENCE_BETWEEN(referenceDistance, distance)`  
**Inputs:** Distances in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_divergence_between` of the C library.

### `OUTDOORSOUND.LINE_SOURCE_LEVEL`
**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.
**Call:** `=OUTDOORSOUND.LINE_SOURCE_LEVEL(soundPowerLevel, distance)`  
**Inputs:** Sound power level in dB per m, distance in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_line_source_level` of the C library.

### `OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL`
**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.
**Call:** `=OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL(soundPowerLevel, distance, start, end)`  
**Inputs:** Sound power level in dB per m, distance in m, start and end in m.  
**Result:** a number. **Errors:** see Errors. **Example:** use your own cell values. **Method:** calls `rm_outdoorsound_finite_line_source_level` of the C library.

## Errors

`#NUM!` is for an input outside the valid range, and for a result that is not a finite number. `#VALUE!` is for an argument of the wrong type or size, and for an integer above 2^53. The C status codes follow `docs/c-api.md`.

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

## Number types

All numbers are 64-bit floating point (double). Excel passes cells as numbers. A row of cells has no more than 64 numbers.

## Accuracy

The XLL gives the same bits as the C library. The harness replays every reference row through the UDFs under wine. The example prints 12 significant digits.

## Release notes

This is the first XLL. It is not signed and not published.

## Help

See `docs/c-api.md` for the C functions and the status codes, and the README for the other languages.

## Technical notes

**Build.** Run `tools/gate.sh`. It builds the C library for `x86_64-pc-windows-gnu`, compiles the XLL with `x86_64-w64-mingw32-gcc` and writes `target/xll/ricemath_outdoorsound.xll`.

**The declarations.** The Excel declarations (types and call-back numbers) are own text, written from the public reference. No Microsoft SDK file is in the tree or fetched. Size checks in the build pin the layout.

**Lint and tests.** The gcc flags are `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion` and more (see `tools/gate.sh`). The gate runs `clang-tidy` and `cppcheck` on the XLL and the harness. The harness `excel-xll/tests/harness.c` runs under wine in the prefix `target/xll/wine` with `WINEDLLOVERRIDES="mscoree,mshtml="`. It loads the XLL, checks the registration of every function, replays the fixtures, and compares the example above with this document (`excel-xll/tests/docs.c`). The exception syntax is `// NOLINTNEXTLINE(bugprone-suspicious-include)` for an included `.c` file.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
