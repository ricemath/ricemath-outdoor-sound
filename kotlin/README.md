# Outdoor sound for Kotlin

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

Use this package to calculate outdoor sound propagation from Kotlin. It is a thin layer over the
[Java package](../java/README.md). It adds named arguments, default arguments and typed results.
It does no calculation itself: each call goes to the C library. All quantities use SI units.

The package is for the desktop and server JVM with Java 22 or later. It does not run on Android.

## Install and run

Add the Gradle dependency for version 0.1.2: `implementation("com.ricemath:ricemath-outdoor-sound:0.1.2")`.
If the registry does not have this version, build it from the source folder. Use a copy of the repository.
You need Rust, a JDK 22 or later (`javac`, `java`) and `kotlinc` with its `kotlin-stdlib.jar`.
For Linux:

1. Build the C library:

   ```sh
   cargo build --release -p ricemath-outdoor-sound-capi
   ```

2. Compile the Java classes:

   ```sh
   javac --release 22 -d target/kotlin/java java/src/main/java/com/ricemath/outdoorsound/*.java
   ```

3. Compile the Kotlin package:

   ```sh
   kotlinc -jvm-target 22 -cp target/kotlin/java -d target/kotlin/classes \
     kotlin/src/main/kotlin/com/ricemath/outdoorsound/kotlin/*.kt
   ```

4. Compile and run your program. `KOTLIN_HOME` is the folder of your Kotlin install:

   ```sh
   kotlinc -jvm-target 22 -cp target/kotlin/java:target/kotlin/classes -d target/kotlin/app Example.kt
   java --enable-native-access=ALL-UNNAMED \
     -Dricemath.outdoor-sound.lib="$PWD/target/release/libricemath_outdoor_sound_capi.so" \
     -cp target/kotlin/java:target/kotlin/classes:target/kotlin/app:$KOTLIN_HOME/lib/kotlin-stdlib.jar ExampleKt
   ```

## Example

Save this complete example as `Example.kt`:

```kotlin
import com.ricemath.outdoorsound.kotlin.Measured
import com.ricemath.outdoorsound.kotlin.OutdoorSoundException
import com.ricemath.outdoorsound.kotlin.kurzeAndersonAttenuation
import com.ricemath.outdoorsound.kotlin.pointSourceLevel
import java.util.Locale

fun main() {
    val level = pointSourceLevel(soundPowerLevel = 100.0, directivityFactor = 1.0, distance = 50.0)
    println(String.format(Locale.ROOT, "Receiver: %.3f dB", level))
    val measured = pointSourceLevel(
        soundPowerLevel = Measured(100.0, 1.0),
        directivityFactor = Measured.exact(1.0),
        distance = Measured(50.0, 0.5),
    )
    println(String.format(Locale.ROOT, "Measured: %.3f dB, standard deviation %.3f dB, warnings %s",
        measured.value, measured.stdDev, measured.warnings()))
    try {
        kurzeAndersonAttenuation(fresnelNumber = -1.0)
    } catch (error: OutdoorSoundException) {
        println("${error.kind()}: ${error.field()}")
    }
}
```

Output:

```text
Receiver: 55.029 dB
Measured: 55.029 dB, standard deviation 1.004 dB, warnings []
INVALID_INPUT: fresnel_number
```

## Read an error

A rejected calculation throws `OutdoorSoundException`, an unchecked exception.
`kind()` gives `INVALID_INPUT`, `NO_VALUE`, `NULL_POINTER`, `PANIC` or `UNKNOWN_ERROR`.
`field()` names the C input and `reason()` explains the failure.
The message of the exception has the kind, the field and the reason.
A point or a complex input with a length other than two throws `IllegalArgumentException`.

## Uncertainty

Give a `Measured(value, stdDev)` for each input to get an `UncertainResult`. Use `Measured.exact(value)`
for an input with no uncertainty. The result has `value`, `stdDev`, `note` and `gradient`.
A call with arrays and the suffix `Propagate` does the same: `values`, `stdDevs` and an optional
`correlation` matrix (the default is no correlation).

The note says more about the result. `isNearLimit()` is true when an input is near a limit of the model;
`nearLimitInput()` gives its position, and `warnings()` gives a text for you to show.
`isAvailable()` is false when the library has no value for that output. Then `value`, `stdDev`
and `gradient` throw an `OutdoorSoundException` of kind `UNAVAILABLE`. A complex result has two parts, `re` and `im`.

## Functions

Each function has a `Double` form and a `Float` form with the same name. A `Measured` form gives a result
with a standard deviation. A form with the suffix `Propagate` takes arrays. The `Float` and `Measured`
forms are on the line of their function. Lengths are in metres, temperatures in kelvin, pressures in
pascals, angles in radians and levels in decibels. The input limits are numerical checks:
you must check the range of the physical model.

<!-- functions:begin -->

| Function | Forms | Inputs | Result |
| --- | --- | --- | --- |
| `errorKind` | Plain | `code` | The error kind. |
| `errorKindName` | Plain | `code` | The kind name. |
| `version` | Plain | none | The version text of the C library. |
| `molarConcentrationWaterVapour` | Double, Float, Measured, Propagate | `relative_humidity` (%), `temperature` (K), `pressure` (Pa) | Water vapour molar concentration, in percent. |
| `barrierPathDifference` | Double, Float, Measured, Propagate | `source` (m), `edge` (m), `receiver` (m) | Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit. |
| `fresnelNumber` | Double, Float, Measured, Propagate | `path_difference` (m), `wavelength` (m) | Signed Fresnel number, with no unit; negative values are retained. |
| `barrierAttenuation` | Double, Float, Measured, Propagate | `path_difference` (m), `wavelength` (m), `c2` (no unit), `c3` (no unit), `meteorological_factor` (no unit) | Barrier attenuation in dB; no upper limit is applied. |
| `kurzeAndersonAttenuation` | Double, Float, Measured, Propagate | `fresnel_number` (no unit) | Barrier attenuation in dB; the value at zero is 5 dB. |
| `receiverLevel` | Double, Float | `sound_power_level` (dB re 1 pW), `directivity_correction` (dB), `attenuations` (dB) | Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading. |
| `aWeightedLevel` | Double, Float | `band_levels` (dB), `a_corrections` (dB) | Combined A-weighted level in dB, with the same reference as the band levels. |
| `groundAttenuationAlternative` | Double, Float, Measured, Propagate | `mean_height` (m), `distance` (m) | Ground attenuation in dB, at least 0. |
| `pathLengthDifference` | Double, Float, Measured, Propagate | `source_height` (m), `receiver_height` (m), `distance` (m) | Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result. |
| `specularCosAngle` | Double, Float, Measured, Propagate | `source_height` (m), `receiver_height` (m), `distance` (m) | Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit. |
| `twoRayExcessAttenuation` | Double, Float, Measured, Propagate | `source_height` (m), `receiver_height` (m), `distance` (m), `wavenumber` (rad/m), `reflection` (no unit) | Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit. |
| `delanyBazleyImpedance` | Double, Float, Measured, Propagate | `frequency` (Hz), `flow_resistivity` (Pa s/m²) | Complex normalized ground impedance, with no unit. |
| `planeWaveReflectionCoefficient` | Double, Float, Measured, Propagate | `impedance` (no unit), `cos_angle` (no unit) | Complex reflection coefficient, with no unit. |
| `rayRadiusOfCurvature` | Double, Float, Measured, Propagate | `sound_speed` (m/s), `gradient` (1/s), `launch_angle` (rad) | Ray radius in m. |
| `rayHeight` | Double, Float, Measured, Propagate | `sound_speed` (m/s), `gradient` (1/s), `launch_angle` (rad), `distance` (m) | Ray height relative to the launch point in m; it can be negative. |
| `shadowZoneDistance` | Double, Float, Measured, Propagate | `source_height` (m), `receiver_height` (m), `sound_speed` (m/s), `gradient` (1/s) | Start distance of the shadow zone in m. |
| `pointSourceLevel` | Double, Float, Measured, Propagate | `sound_power_level` (dB re 1 pW), `directivity_factor` (no unit), `distance` (m) | Sound pressure level in dB re 20 micropascals. |
| `divergenceBetween` | Double, Float, Measured, Propagate | `reference_distance` (m), `distance` (m) | Spreading loss in dB; negative when the new distance is smaller. |
| `lineSourceLevel` | Double, Float, Measured, Propagate | `sound_power_level` (dB re 1 pW per m), `distance` (m) | Sound pressure level in dB re 20 micropascals. |
| `finiteLineSourceLevel` | Double, Float, Measured, Propagate | `sound_power_level` (dB re 1 pW per m), `distance` (m), `start` (m), `end` (m) | Sound pressure level in dB re 20 micropascals. |

### saturationPressureRatio

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

### molarConcentrationWaterVapour

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

### relaxationFrequencyOxygen

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

### relaxationFrequencyNitrogen

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

### attenuationCoefficient

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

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

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

### aWeightedLevel

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

### groundAttenuationAlternative

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

<!-- functions:end -->

## C coverage

Every function in the C header is a call in this package, or a line in
[not-in-this-package.tsv](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/not-in-this-package.tsv)
with its reason. A test checks this when it runs.

## Release notes

Version 0.1.2: Kotlin layer over the Java package, with named arguments, default arguments and typed results.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
