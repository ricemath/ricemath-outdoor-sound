# Outdoor sound for Swift

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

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

## Release notes

No release yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
