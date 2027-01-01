# Outdoor sound for PHP

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library estimates how much sound reaches a place outdoors.
It calculates air loss, spreading, ground reflection, barriers and bent sound rays.
You supply air conditions, distances and the coefficients that your model needs.
Use PHP 8.2 or later with the `ffi` extension. No other PHP package is needed.

## Install and run

Use a copy of the repository. The PHP package is the folder `php/`. It calls the C library of the project.

1. Build the C library: `cargo build --release -p ricemath-outdoor-sound-capi`. This makes `target/release/libricemath_outdoor_sound_capi.so` (`.dylib` on macOS, `.dll` on Windows).
2. Copy the folder `php/` into your project. Put the C library file in `php/lib/`, or set the variable `RICEMATH_OUTDOOR_SOUND_LIB` to its full path. The loader tries the variable first, then `php/lib/`, then the system search path. When all fail, the exception lists each place that it tried.
3. Add the folder as a Composer path repository in the `composer.json` of your project:

```json
{
    "repositories": [{"type": "path", "url": "php"}],
    "require": {"ricemath/outdoor-sound": "*@dev"}
}
```

   Without Composer, use `require 'php/src/autoload.php';`.

The `ffi` extension must be on, and the setting `ffi.enable` must allow it. For the command line, the default value `preload` is enough. A web server needs `ffi.enable=1` in `php.ini`: with `preload`, `FFI::cdef` does not work in a web request, and the first call throws an exception that says so. You can also name `php/src/autoload.php` in `opcache.preload`, so that the server compiles the classes of the package once at start.

## Example

Save this complete example as `example.php` next to the file `vendor/autoload.php`:

```php
<?php

declare(strict_types=1);

require __DIR__ . '/vendor/autoload.php';

use RiceMath\OutdoorSound\Measured;
use RiceMath\OutdoorSound\OutdoorSound;
use RiceMath\OutdoorSound\OutdoorSoundException;

$level = OutdoorSound::pointSourceLevel(100.0, 1.0, 50.0);
printf("Receiver: %.3F dB\n", $level);
try {
    OutdoorSound::kurzeAndersonAttenuation(-1.0);
} catch (OutdoorSoundException $error) {
    echo $error->kind->label(), ': ', $error->field, "\n";
}
$measured = OutdoorSound::pointSourceLevelMeasured(
    new Measured(100.0, 1.0),
    Measured::exact(1.0),
    new Measured(50.0, 0.5),
);
printf("Measured: %.3F dB, standard deviation %.3F dB\n", $measured->value, $measured->stdDev());
```

Output:

```text
Receiver: 55.029 dB
INVALID_INPUT: fresnel_number
Measured: 55.029 dB, standard deviation 1.004 dB
```

## Read an error

A rejected calculation throws `OutdoorSoundException`. It extends `RuntimeException`.
`$error->kind` is a case of the enum `ErrorKind`: `InvalidInput`, `NoValue`, `NullPointer`, `Panic`, `UnknownError`, `BadStdDev`, `BadCorrelation`, `Unavailable` or `Library` (the C library did not load). `$error->kind->label()` gives the C name, for example `INVALID_INPUT`.
`$error->field` names the C input and `$error->reason` explains the failure.
`parameterPosition()` is the one-based C position, or zero when it is not known.
The message holds the kind, the field and the reason. C status numbers are never calculation results.

`$error->set` is the C presence mask. Call `hasExpected()`, `hasFound()`, `hasIndex()`, `hasExpectedValue()` and `hasFoundValue()` before you read `expected`, `found`, `index`, `expectedValue` or `foundValue`. A zero in a field that is not present has no meaning.
A list with a wrong length throws `InvalidArgumentException` before the C call.

## Uncertainty

Each calculation has a plain call that returns a number. It also has a call with the ending `Measured`, which takes `Measured` inputs, and a call with the ending `Propagate`.
A `Measured` object holds a value and a standard deviation. The standard deviation is finite and not negative. `Measured::exact(x)` has the standard deviation 0.

- A `Measured` call returns an `UncertainResult`. Its `value` equals the result of the plain call, bit for bit. `stdDev()` is the standard deviation.
- A `Propagate` call takes the lists `$values`, `$stdDevs` and `$correlation`. `$correlation` is `null` (independent inputs) or the row-major n by n matrix. It returns an `UncertainResult` with the list `gradient`. A result with two outputs is a `ComplexUncertainResult` with `re` and `im`.
- Always read the note. `note` is not zero when the input is near a limit (`near_limit`) or when the standard deviation is not available. `noteText()` gives the words of the note.
- When the library marks a standard deviation as unavailable, `isAvailable()` is false and `stdDev()` throws an `OutdoorSoundException` of the kind `Unavailable`.
- A bad standard deviation throws the kind `BadStdDev`. A bad correlation matrix throws `BadCorrelation`.

See also [the guide](../docs/guide/numbers-with-an-uncertainty.md).

## Functions

Call the static methods of `RiceMath\OutdoorSound\OutdoorSound`.
Each calculation has a `double` form (`name`) and a `float` form (`nameF32`). The `float` form rounds each input and the result to single precision.
A `Measured` form (`nameMeasured`, `nameMeasuredF32`) and a `Propagate` form (`namePropagate`, `namePropagateF32`) exist for the calculations that have an uncertainty.
`delanyBazleyImpedance` and `planeWaveReflectionCoefficient` return a `Complex` with `re` and `im`. A complex input or a point is a list of two numbers (real then imaginary, or x then y). In a `Measured` call it is a `MeasuredComplex`.
Slices are PHP lists of numbers.
`OutdoorSound::version()`, `errorKind()`, `errorKindName()` and `noteText()` give the library version and the texts of the kinds and notes.

Lengths use metres, temperatures kelvin, pressure pascals and angles radians.
Relative humidity and molar concentration use percent. Levels and losses use decibels.
The spreading functions assume air impedance of 400 pascal seconds per metre.
The input limits are numerical checks; you must check the range of the physical model.
Supply table coefficients and limits yourself. The equations do not replace engineering judgement.

<!-- generated: functions begin -->
| Calls | Inputs | Result |
| --- | --- | --- |
| `saturationPressureRatio`, `saturationPressureRatioF32`, `saturationPressureRatioPropagate`, `saturationPressureRatioPropagateF32`, `saturationPressureRatioMeasured`, `saturationPressureRatioMeasuredF32` | `temperature` (K) | Saturation pressure divided by 101325 Pa, with no unit. |
| `molarConcentrationWaterVapour`, `molarConcentrationWaterVapourF32`, `molarConcentrationWaterVapourPropagate`, `molarConcentrationWaterVapourPropagateF32`, `molarConcentrationWaterVapourMeasured`, `molarConcentrationWaterVapourMeasuredF32` | `relativeHumidity` (%), `temperature` (K), `pressure` (Pa) | Water vapour molar concentration, in percent. |
| `relaxationFrequencyOxygen`, `relaxationFrequencyOxygenF32`, `relaxationFrequencyOxygenPropagate`, `relaxationFrequencyOxygenPropagateF32`, `relaxationFrequencyOxygenMeasured`, `relaxationFrequencyOxygenMeasuredF32` | `molarConcentration` (%), `pressure` (Pa) | Oxygen relaxation frequency, in Hz. |
| `relaxationFrequencyNitrogen`, `relaxationFrequencyNitrogenF32`, `relaxationFrequencyNitrogenPropagate`, `relaxationFrequencyNitrogenPropagateF32`, `relaxationFrequencyNitrogenMeasured`, `relaxationFrequencyNitrogenMeasuredF32` | `molarConcentration` (%), `temperature` (K), `pressure` (Pa) | Nitrogen relaxation frequency, in Hz. |
| `attenuationCoefficient`, `attenuationCoefficientF32`, `attenuationCoefficientPropagate`, `attenuationCoefficientPropagateF32`, `attenuationCoefficientMeasured`, `attenuationCoefficientMeasuredF32` | `frequency` (Hz), `temperature` (K), `relativeHumidity` (%), `pressure` (Pa) | Air attenuation in dB/m; multiply by the path length in m to get loss in dB. |
| `barrierPathDifference`, `barrierPathDifferenceF32`, `barrierPathDifferencePropagate`, `barrierPathDifferencePropagateF32`, `barrierPathDifferenceMeasured`, `barrierPathDifferenceMeasuredF32` | `source` (m), `edge` (m), `receiver` (m) | Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit. |
| `fresnelNumber`, `fresnelNumberF32`, `fresnelNumberPropagate`, `fresnelNumberPropagateF32`, `fresnelNumberMeasured`, `fresnelNumberMeasuredF32` | `pathDifference` (m), `wavelength` (m) | Signed Fresnel number, with no unit; negative values are retained. |
| `barrierAttenuation`, `barrierAttenuationF32`, `barrierAttenuationPropagate`, `barrierAttenuationPropagateF32`, `barrierAttenuationMeasured`, `barrierAttenuationMeasuredF32` | `pathDifference` (m), `wavelength` (m), `c2` (no unit), `c3` (no unit), `meteorologicalFactor` (no unit) | Barrier attenuation in dB; no upper limit is applied. |
| `kurzeAndersonAttenuation`, `kurzeAndersonAttenuationF32`, `kurzeAndersonAttenuationPropagate`, `kurzeAndersonAttenuationPropagateF32`, `kurzeAndersonAttenuationMeasured`, `kurzeAndersonAttenuationMeasuredF32` | `fresnelNumber` (no unit) | Barrier attenuation in dB; the value at zero is 5 dB. |
| `receiverLevel`, `receiverLevelF32` | `soundPowerLevel` (dB re 1 pW), `directivityCorrection` (dB), `attenuations` (dB) | Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading. |
| `meteorologicalCorrection`, `meteorologicalCorrectionF32`, `meteorologicalCorrectionPropagate`, `meteorologicalCorrectionPropagateF32`, `meteorologicalCorrectionMeasured`, `meteorologicalCorrectionMeasuredF32` | `c0` (dB), `sourceHeight` (m), `receiverHeight` (m), `distance` (m) | Weather correction in dB. |
| `aWeightedLevel`, `aWeightedLevelF32` | `bandLevels` (dB), `aCorrections` (dB) | Combined A-weighted level in dB, with the same reference as the band levels. |
| `groundAttenuationAlternative`, `groundAttenuationAlternativeF32`, `groundAttenuationAlternativePropagate`, `groundAttenuationAlternativePropagateF32`, `groundAttenuationAlternativeMeasured`, `groundAttenuationAlternativeMeasuredF32` | `meanHeight` (m), `distance` (m) | Ground attenuation in dB, at least 0. |
| `pathLengthDifference`, `pathLengthDifferenceF32`, `pathLengthDifferencePropagate`, `pathLengthDifferencePropagateF32`, `pathLengthDifferenceMeasured`, `pathLengthDifferenceMeasuredF32` | `sourceHeight` (m), `receiverHeight` (m), `distance` (m) | Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result. |
| `specularCosAngle`, `specularCosAngleF32`, `specularCosAnglePropagate`, `specularCosAnglePropagateF32`, `specularCosAngleMeasured`, `specularCosAngleMeasuredF32` | `sourceHeight` (m), `receiverHeight` (m), `distance` (m) | Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit. |
| `twoRayExcessAttenuation`, `twoRayExcessAttenuationF32`, `twoRayExcessAttenuationPropagate`, `twoRayExcessAttenuationPropagateF32`, `twoRayExcessAttenuationMeasured`, `twoRayExcessAttenuationMeasuredF32` | `sourceHeight` (m), `receiverHeight` (m), `distance` (m), `wavenumber` (rad/m), `reflection` (no unit) | Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit. |
| `delanyBazleyImpedance`, `delanyBazleyImpedanceF32`, `delanyBazleyImpedancePropagate`, `delanyBazleyImpedancePropagateF32`, `delanyBazleyImpedanceMeasured`, `delanyBazleyImpedanceMeasuredF32` | `frequency` (Hz), `flowResistivity` (Pa s/m²) | Complex normalized ground impedance, with no unit. |
| `planeWaveReflectionCoefficient`, `planeWaveReflectionCoefficientF32`, `planeWaveReflectionCoefficientPropagate`, `planeWaveReflectionCoefficientPropagateF32`, `planeWaveReflectionCoefficientMeasured`, `planeWaveReflectionCoefficientMeasuredF32` | `impedance` (no unit), `cosAngle` (no unit) | Complex reflection coefficient, with no unit. |
| `rayRadiusOfCurvature`, `rayRadiusOfCurvatureF32`, `rayRadiusOfCurvaturePropagate`, `rayRadiusOfCurvaturePropagateF32`, `rayRadiusOfCurvatureMeasured`, `rayRadiusOfCurvatureMeasuredF32` | `soundSpeed` (m/s), `gradient` (1/s), `launchAngle` (rad) | Ray radius in m. |
| `rayHeight`, `rayHeightF32`, `rayHeightPropagate`, `rayHeightPropagateF32`, `rayHeightMeasured`, `rayHeightMeasuredF32` | `soundSpeed` (m/s), `gradient` (1/s), `launchAngle` (rad), `distance` (m) | Ray height relative to the launch point in m; it can be negative. |
| `shadowZoneDistance`, `shadowZoneDistanceF32`, `shadowZoneDistancePropagate`, `shadowZoneDistancePropagateF32`, `shadowZoneDistanceMeasured`, `shadowZoneDistanceMeasuredF32` | `sourceHeight` (m), `receiverHeight` (m), `soundSpeed` (m/s), `gradient` (1/s) | Start distance of the shadow zone in m. |
| `pointSourceLevel`, `pointSourceLevelF32`, `pointSourceLevelPropagate`, `pointSourceLevelPropagateF32`, `pointSourceLevelMeasured`, `pointSourceLevelMeasuredF32` | `soundPowerLevel` (dB re 1 pW), `directivityFactor` (no unit), `distance` (m) | Sound pressure level in dB re 20 micropascals. |
| `divergenceBetween`, `divergenceBetweenF32`, `divergenceBetweenPropagate`, `divergenceBetweenPropagateF32`, `divergenceBetweenMeasured`, `divergenceBetweenMeasuredF32` | `referenceDistance` (m), `distance` (m) | Spreading loss in dB; negative when the new distance is smaller. |
| `lineSourceLevel`, `lineSourceLevelF32`, `lineSourceLevelPropagate`, `lineSourceLevelPropagateF32`, `lineSourceLevelMeasured`, `lineSourceLevelMeasuredF32` | `soundPowerLevel` (dB re 1 pW per m), `distance` (m) | Sound pressure level in dB re 20 micropascals. |
| `finiteLineSourceLevel`, `finiteLineSourceLevelF32`, `finiteLineSourceLevelPropagate`, `finiteLineSourceLevelPropagateF32`, `finiteLineSourceLevelMeasured`, `finiteLineSourceLevelMeasuredF32` | `soundPowerLevel` (dB re 1 pW per m), `distance` (m), `start` (m), `end` (m) | Sound pressure level in dB re 20 micropascals. |
| `errorKind` | none | Extract the low-byte error kind. |
| `errorKindName` | none | Return a static, zero-terminated kind name. |
| `version` | none | Return the static, zero-terminated core version. |
| `noteText` | none | Static text of an encoded note. |
| `rm_outdoorsound_molar_concentration_water_vapour_ratio` | `relativeHumidity`, `temperature`, `pressure` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_molar_concentration_water_vapour_i64` | `relativeHumidity`, `temperature`, `pressure` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_fresnel_number_ratio` | `pathDifference`, `wavelength` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_fresnel_number_i64` | `pathDifference`, `wavelength` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_barrier_attenuation_ratio` | `pathDifference`, `wavelength`, `c2`, `c3`, `meteorologicalFactor` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_barrier_attenuation_i64` | `pathDifference`, `wavelength`, `c2`, `c3`, `meteorologicalFactor` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_kurze_anderson_attenuation_ratio` | `fresnelNumber` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_kurze_anderson_attenuation_i64` | `fresnelNumber` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_ground_attenuation_alternative_ratio` | `meanHeight`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_ground_attenuation_alternative_i64` | `meanHeight`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_path_length_difference_ratio` | `sourceHeight`, `receiverHeight`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_path_length_difference_i64` | `sourceHeight`, `receiverHeight`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_specular_cos_angle_ratio` | `sourceHeight`, `receiverHeight`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_specular_cos_angle_i64` | `sourceHeight`, `receiverHeight`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_two_ray_excess_attenuation_ratio` | `sourceHeight`, `receiverHeight`, `distance`, `wavenumber`, `reflection` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_two_ray_excess_attenuation_i64` | `sourceHeight`, `receiverHeight`, `distance`, `wavenumber`, `reflection` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_delany_bazley_impedance_ratio` | `frequency`, `flowResistivity` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_delany_bazley_impedance_i64` | `frequency`, `flowResistivity` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_plane_wave_reflection_coefficient_ratio` | `impedance`, `cosAngle` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_plane_wave_reflection_coefficient_i64` | `impedance`, `cosAngle` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_ray_radius_of_curvature_ratio` | `soundSpeed`, `gradient`, `launchAngle` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_ray_radius_of_curvature_i64` | `soundSpeed`, `gradient`, `launchAngle` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_ray_height_ratio` | `soundSpeed`, `gradient`, `launchAngle`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_ray_height_i64` | `soundSpeed`, `gradient`, `launchAngle`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_shadow_zone_distance_ratio` | `sourceHeight`, `receiverHeight`, `soundSpeed`, `gradient` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_shadow_zone_distance_i64` | `sourceHeight`, `receiverHeight`, `soundSpeed`, `gradient` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_point_source_level_ratio` | `soundPowerLevel`, `directivityFactor`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_point_source_level_i64` | `soundPowerLevel`, `directivityFactor`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_divergence_between_ratio` | `referenceDistance`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_divergence_between_i64` | `referenceDistance`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_line_source_level_ratio` | `soundPowerLevel`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_line_source_level_i64` | `soundPowerLevel`, `distance` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_finite_line_source_level_ratio` | `soundPowerLevel`, `distance`, `start`, `end` | Not in this package: the forms of this language come with its own task |
| `rm_outdoorsound_finite_line_source_level_i64` | `soundPowerLevel`, `distance`, `start`, `end` | Not in this package: the forms of this language come with its own task |

### saturationPressureRatio

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

### molarConcentrationWaterVapour

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

### relaxationFrequencyOxygen

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

### relaxationFrequencyNitrogen

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

### attenuationCoefficient

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

### pointSourceLevel

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

### divergenceBetween

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

### lineSourceLevel

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

### finiteLineSourceLevel

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

### delanyBazleyImpedance

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

### planeWaveReflectionCoefficient

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

### pathLengthDifference

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

### specularCosAngle

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

### twoRayExcessAttenuation

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

### barrierPathDifference

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

### fresnelNumber

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

### barrierAttenuation

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

### kurzeAndersonAttenuation

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

### rayRadiusOfCurvature

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

### rayHeight

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

### shadowZoneDistance

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

### receiverLevel

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

### meteorologicalCorrection

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

### aWeightedLevel

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

### groundAttenuationAlternative

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

Not in this language: new from_f64 to_f64 abs min max sqrt exp exp_m1 ln ln_1p log10 exp10 powf sin cos tanh atan2 hypot is_nan is_finite
<!-- generated: functions end -->

## Release notes

No release yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
