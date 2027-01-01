# Outdoor sound for Swift

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library estimates how much sound reaches a place outdoors.
It calculates air loss, spreading, ground reflection, barriers and bent sound rays.
You supply air conditions, distances and the coefficients that your model requires.
Use Swift 6 on Linux. The package has no Swift dependency.
The parts for iPhone and Mac are not in this release.

## Install and run

The package is not in a package index. Build it from the source. Use a copy of the repository.
The Swift package is in the
[swift folder](https://github.com/ricemath/ricemath-outdoor-sound/tree/main/swift).

1. Install Rust and build the C library:

   ```sh
   cargo build --release -p ricemath-outdoor-sound-capi
   ```

2. In your own package, add a path dependency on the `swift/` folder of the repository.
   In `Package.swift` of your package (use the real path):

   ```swift
   dependencies: [
       .package(name: "RiceMathOutdoorSound", path: "../ricemath-outdoor-sound/swift"),
   ],
   targets: [
       .executableTarget(
           name: "YourProgram",
           dependencies: [.product(name: "RiceMathOutdoorSound", package: "RiceMathOutdoorSound")]),
   ],
   ```

3. Build and run with the folder of the C library. The `-L` flag finds the library when you link.
   The `-rpath` flag finds it when the program runs:

   ```sh
   swift run -Xlinker -L -Xlinker "$PWD/../ricemath-outdoor-sound/target/release" \
       -Xlinker -rpath -Xlinker "$PWD/../ricemath-outdoor-sound/target/release" YourProgram
   ```

To test the package and run the example of this page, use the script of the repository:

```sh
bash swift/gate.sh
```

The script stops with status 1 and names the tool (`MISSING TOOL: swift`) when `swift` is not installed.

## Example

This complete program is `swift/Sources/RiceMathOutdoorSoundExample/main.swift`:

```swift
import Foundation
import RiceMathOutdoorSound

do {
    let level = try OutdoorSound.pointSourceLevel(
        soundPowerLevel: 100, directivityFactor: 1, distance: 50)
    print(String(format: "Receiver: %.3f dB", level))

    let measured = try OutdoorSound.pointSourceLevel(
        soundPowerLevel: Measured(value: 100, stdDev: 1),
        directivityFactor: Measured(value: 1),
        distance: Measured(value: 50, stdDev: 0.5))
    print(String(format: "Measured: %.3f dB, standard deviation %.3f dB",
                 measured.value, measured.stdDev))
    print("Note: \(measured.hasNote ? measured.noteText : "none")")

    _ = try OutdoorSound.kurzeAndersonAttenuation(fresnelNumber: -1)
} catch let error as OutdoorSoundError {
    print("\(error.kind): \(error.field)")
}
```

Output:

```text
Receiver: 55.029 dB
Measured: 55.029 dB, standard deviation 1.004 dB
Note: none
invalidInput: fresnel_number
```

## Calls

All calls are static methods of `OutdoorSound`. Each call has labels that name its inputs.
Each calculation has a `Double` form and a `Float` form with the same name.
The `Float` form returns a `Float`. Write a number with a decimal point when you mean `Float`
and give it a `Float` variable; a plain literal uses `Double`.
`delanyBazleyImpedance` and `planeWaveReflectionCoefficient` return `Complex` or `ComplexF32`
with `re` and `im`. A complex input and a point are arrays of two numbers: real part first.
A list input is an array. An array of the wrong length gives an error before the C call.
All result types are `Sendable`. The calls keep no state, so threads can call them together.

Lengths use metres, temperatures kelvin, pressures pascals and angles radians.
Humidity and molar concentration use percent. Levels and losses use decibels.
The input limits are numerical checks. You must check the range of your physical model.
Supply the table coefficients and limits yourself.

## Read an error

A call that the C library refuses throws `OutdoorSoundError`. It has these values:

- `kind`: `invalidInput`, `noValue`, `nullPointer`, `panic`, `unknownError`, `badStdDev`,
  `badCorrelation` or `unavailable`.
- `field`: the name of the C input that caused the error.
- `reason`: a sentence that explains the error.
- `parameterPosition`: the one-based C position of the input, or zero when unknown.
- `expected`, `found`, `index`, `expectedValue` and `foundValue`: numbers that the library
  sets only for some errors. Each is `nil` when the library did not set it.

Use `OutdoorSound.errorKind(_:)` and `OutdoorSound.errorKindName(_:)` to read a raw C code.

## Uncertainty

Each calculation with an uncertain form also has a call that takes `Measured` inputs.
A `Measured` has a `value` and a `stdDev` (a standard deviation, not negative; the default is 0).
The call returns an `Uncertain` with `value`, `stdDev` and `note`.
`value` is the same number that the plain call gives. `stdDev` is the standard deviation of the result.

Always read the note. `hasNote` is true when the note is not zero. `noteText` gives the text.
A note means that an input is near a limit of the calculation, or that the standard deviation
is not available. Then the standard deviation is less reliable or has no meaning.

A complex result is an `UncertainComplex` with `re` and `im`.
Each of these calculations also has a call with the name ending `Propagate`. It takes the arrays
`values` and `stdDevs`, and an optional `correlation` (a row-major square matrix; `nil` means
independent inputs). It returns `values` (one `Uncertain`, or two for a complex result)
and the `gradient` (one row for each output, one column for each input).
A bad standard deviation gives the kind `badStdDev`. A bad matrix gives `badCorrelation`.
The `Float` forms use `MeasuredF32` and `UncertainF32`. See also
[the guide](../docs/guide/numbers-with-an-uncertainty.md).

## Functions

Each line of the table is one calculation. The `Forms` column shows the calls that exist:
`Double`, `Float`, `Measured` (also in `Float`) and `Propagate` (also in `Float`).
A function that the library has withdrawn still has its calls; see the note in its section.
The library has no `bulk` or `batch` call at this time.

<!-- functions:begin -->

| Function | Inputs | Result | Forms |
| --- | --- | --- | --- |
| `saturationPressureRatio` (withdrawn) | temperature (K) | Saturation pressure divided by 101325 Pa, with no unit | Double, Float, Measured, Propagate |
| `molarConcentrationWaterVapour` | relativeHumidity (%), temperature (K), pressure (Pa) | Water vapour molar concentration, in percent | Double, Float, Measured, Propagate |
| `relaxationFrequencyOxygen` (withdrawn) | molarConcentration (%), pressure (Pa) | Oxygen relaxation frequency, in Hz | Double, Float, Measured, Propagate |
| `relaxationFrequencyNitrogen` (withdrawn) | molarConcentration (%), temperature (K), pressure (Pa) | Nitrogen relaxation frequency, in Hz | Double, Float, Measured, Propagate |
| `attenuationCoefficient` (withdrawn) | frequency (Hz), temperature (K), relativeHumidity (%), pressure (Pa) | Air attenuation in dB/m; multiply by the path length in m to get loss in dB | Double, Float, Measured, Propagate |
| `barrierPathDifference` | source (m), edge (m), receiver (m) | Signed extra path length in m; positive above the direct line, negative below it | Double, Float, Measured, Propagate |
| `fresnelNumber` | pathDifference (m), wavelength (m) | Signed Fresnel number, with no unit; negative values are retained | Double, Float, Measured, Propagate |
| `barrierAttenuation` | pathDifference (m), wavelength (m), c2 (no unit), c3 (no unit), meteorologicalFactor (no unit) | Barrier attenuation in dB; no upper limit is applied | Double, Float, Measured, Propagate |
| `kurzeAndersonAttenuation` | fresnelNumber (no unit) | Barrier attenuation in dB; the value at zero is 5 dB | Double, Float, Measured, Propagate |
| `receiverLevel` | soundPowerLevel (dB re 1 pW), directivityCorrection (dB), attenuations (dB) | Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading | Double, Float |
| `meteorologicalCorrection` (withdrawn) | c0 (dB), sourceHeight (m), receiverHeight (m), distance (m) | Weather correction in dB | Double, Float, Measured, Propagate |
| `aWeightedLevel` | bandLevels (dB), aCorrections (dB) | Combined A-weighted level in dB, with the same reference as the band levels | Double, Float |
| `groundAttenuationAlternative` | meanHeight (m), distance (m) | Ground attenuation in dB, at least 0 | Double, Float, Measured, Propagate |
| `pathLengthDifference` | sourceHeight (m), receiverHeight (m), distance (m) | Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result | Double, Float, Measured, Propagate |
| `specularCosAngle` | sourceHeight (m), receiverHeight (m), distance (m) | Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit | Double, Float, Measured, Propagate |
| `twoRayExcessAttenuation` | sourceHeight (m), receiverHeight (m), distance (m), wavenumber (rad/m), reflection (no unit) | Attenuation relative to the direct path alone, in dB; negative values mean an increase | Double, Float, Measured, Propagate |
| `delanyBazleyImpedance` | frequency (Hz), flowResistivity (Pa s/m²) | Complex normalized ground impedance, with no unit | Double, Float, Measured, Propagate |
| `planeWaveReflectionCoefficient` | impedance (no unit), cosAngle (no unit) | Complex reflection coefficient, with no unit | Double, Float, Measured, Propagate |
| `rayRadiusOfCurvature` | soundSpeed (m/s), gradient (1/s), launchAngle (rad) | Ray radius in m | Double, Float, Measured, Propagate |
| `rayHeight` | soundSpeed (m/s), gradient (1/s), launchAngle (rad), distance (m) | Ray height relative to the launch point in m; it can be negative | Double, Float, Measured, Propagate |
| `shadowZoneDistance` | sourceHeight (m), receiverHeight (m), soundSpeed (m/s), gradient (1/s) | Start distance of the shadow zone in m | Double, Float, Measured, Propagate |
| `pointSourceLevel` | soundPowerLevel (dB re 1 pW), directivityFactor (no unit), distance (m) | Sound pressure level in dB re 20 micropascals | Double, Float, Measured, Propagate |
| `divergenceBetween` | referenceDistance (m), distance (m) | Spreading loss in dB; negative when the new distance is smaller | Double, Float, Measured, Propagate |
| `lineSourceLevel` | soundPowerLevel (dB re 1 pW per m), distance (m) | Sound pressure level in dB re 20 micropascals | Double, Float, Measured, Propagate |
| `finiteLineSourceLevel` | soundPowerLevel (dB re 1 pW per m), distance (m), start (m), end (m) | Sound pressure level in dB re 20 micropascals | Double, Float, Measured, Propagate |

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

### barrierPathDifference

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

### fresnelNumber

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

### barrierAttenuation

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

### kurzeAndersonAttenuation

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

### receiverLevel

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

### meteorologicalCorrection

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

### aWeightedLevel

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

### groundAttenuationAlternative

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

### pathLengthDifference

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

### specularCosAngle

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

### twoRayExcessAttenuation

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

### delanyBazleyImpedance

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

### planeWaveReflectionCoefficient

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

### rayRadiusOfCurvature

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

### rayHeight

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

### shadowZoneDistance

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

### pointSourceLevel

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

### divergenceBetween

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

### lineSourceLevel

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

### finiteLineSourceLevel

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

<!-- functions:end -->

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

## Release notes

This is the first version of the Swift package. It covers all the calculations of the C library for Swift 6 on Linux.
The parts for iPhone and Mac are not in this release.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
