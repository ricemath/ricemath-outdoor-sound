# Outdoor sound for C# and .NET

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library estimates how much sound reaches a place outdoors.
It calculates air loss, spreading, ground reflection, barriers and bent sound rays.
You supply air conditions, distances and the coefficients required by your model.
Use .NET 10 or later. No other package is needed.

## Install and run

Add the NuGet package. It holds the C library, so you install nothing else:

```sh
dotnet add package RiceMath.OutdoorSound
```

The package holds the C library in `runtimes/<rid>/native/` for these platforms:
linux-x64, linux-arm64, osx-x64, osx-arm64 and win-x64.
The package has no library for win-arm64, because the release workflow does not build that platform.
On that platform, build the C library yourself and set `RICEMATH_OUTDOOR_SOUND_LIB`.

To use the C# source and build the C library from source, install Rust and run:

```sh
cargo build --release -p ricemath-outdoor-sound-capi
```

Then reference the project in your own project file:

```xml
<ItemGroup>
  <ProjectReference Include="csharp/src/RiceMath.OutdoorSound.csproj" />
</ItemGroup>
```

The assembly loads the C library in this order:

1. The file named by the environment variable `RICEMATH_OUTDOOR_SOUND_LIB`.
2. The library of the package, in `runtimes/<rid>/native/` or beside the assembly.
3. The system library search.

The file is `libricemath_outdoor_sound_capi.so` on Linux,
`libricemath_outdoor_sound_capi.dylib` on macOS, or `ricemath_outdoor_sound_capi.dll` on Windows.
When no library loads, a `DllNotFoundException` names the variable and the expected file name.

## Example

This complete program prints a sound level and then shows a rejected input:

```csharp
using System.Globalization;
using RiceMath.OutdoorSound;

double level = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0);
Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Receiver: {level:F3} dB"));
try
{
    OutdoorSound.PointSourceLevel(100.0, 1.0, 0.0);
}
catch (OutdoorSoundException error)
{
    Console.WriteLine($"{error.Kind}: {error.Field}");
}
```

Output:

```text
Receiver: 55.029 dB
InvalidInput: distance
```

The same assembly works from F#:

```fsharp
open RiceMath.OutdoorSound

let level = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0)
printfn "Receiver: %.3f dB" level
```

And from Visual Basic:

```vb
Imports RiceMath.OutdoorSound

Module Example
    Sub Main()
        Dim level As Double = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0)
        Console.WriteLine("Receiver: " & level.ToString("F3", Globalization.CultureInfo.InvariantCulture) & " dB")
    End Sub
End Module
```

## Read an error

A rejected calculation throws `OutdoorSoundException`.
`Kind` is an `ErrorKind`: `InvalidInput`, `NoValue`, `NullPointer`, `Panic`, `UnknownError`, `BadStdDev`, `BadCorrelation` or `Unavailable`.
`Field` names the C input and `Reason` explains the failure.
`ParameterPosition` is its one-based C position, or zero when unknown.
The message holds the kind, the field and the reason. A C status number never reaches you.

`PresenceMask` is the C detail presence mask. Check `HasExpected`, `HasFound`, `HasIndex`,
`HasExpectedValue` and `HasFoundValue` before you read `Expected`, `Found`, `Index`,
`ExpectedValue` or `FoundValue`. A zero in an absent field carries no meaning.
A point or complex input whose span does not hold two values throws `ArgumentException` before the C call.

## Functions

Call the static methods of `RiceMath.OutdoorSound.OutdoorSound`.
Each calculation has a `double` form and a `float` overload with the same name.
A whole-number literal such as `100` picks the `float` form; write `100.0` for `double`.
Slices are `ReadOnlySpan<double>` or `ReadOnlySpan<float>`; an array converts to a span.
A point is a span of two values. A complex input is a span of the real part then the imaginary part.
`DelanyBazleyImpedance` and `PlaneWaveReflectionCoefficient` return `Complex` or `ComplexF32`,
`readonly record struct` values with `Re` and `Im`.
Calls can run at the same time on many threads.

Lengths use metres, temperatures kelvin, pressure pascals and angles radians.
Relative humidity and molar concentration use percent. Levels and losses use decibels.
The spreading functions assume air impedance of 400 pascal seconds per metre.
A passive ground impedance has a negative imaginary part.
The input limits are numerical checks; you must check the physical model's range.
Supply table coefficients and limits yourself. The equations do not replace engineering judgement.

### SaturationPressureRatio

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Inputs:**

- `temperature` (K): air temperature; finite and greater than 0.

**Result:** Saturation pressure divided by 101325 Pa, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### MolarConcentrationWaterVapour

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Inputs:**

- `relativeHumidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Water vapour molar concentration, in percent.

**It fails when:** An input breaks a limit above, or the result is not finite.

### RelaxationFrequencyOxygen

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Inputs:**

- `molarConcentration` (%): water molecule share; finite and at least 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Oxygen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

### RelaxationFrequencyNitrogen

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Inputs:**

- `molarConcentration` (%): water molecule share; finite and at least 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Nitrogen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

### AttenuationCoefficient

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `relativeHumidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

### PointSourceLevel

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Inputs:**

- `soundPowerLevel` (dB re 1 pW): source sound power level; any finite value.
- `directivityFactor` (no unit): power ratio in the receiver direction compared with an equal source in all directions; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

### DivergenceBetween

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Inputs:**

- `referenceDistance` (m): starting source-to-receiver distance; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Spreading loss in dB; negative when the new distance is smaller.

**It fails when:** An input breaks a limit above, or the result is not finite.

### LineSourceLevel

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Inputs:**

- `soundPowerLevel` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

### FiniteLineSourceLevel

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Inputs:**

- `soundPowerLevel` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.
- `start` (m): first endpoint along the line, measured from the nearest point to the receiver; any finite value.
- `end` (m): second endpoint in the same coordinates; finite and greater than `start`.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

### DelanyBazleyImpedance

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `flowResistivity` (Pa s/m²): resistance to air flow through the ground; finite and greater than 0.

**Result:** Complex normalized ground impedance, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### PlaneWaveReflectionCoefficient

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Inputs:**

- `impedance` (no unit): complex normalized surface impedance; finite real part at least 0 and any finite imaginary part.
- `cosAngle` (no unit): cosine of the incoming angle from the surface normal; finite, from 0 to 1 inclusive.

**Result:** Complex reflection coefficient, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### PathLengthDifference

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Inputs:**

- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**It fails when:** An input breaks a limit above, or the result is not finite.

### SpecularCosAngle

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Inputs:**

- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### TwoRayExcessAttenuation

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Inputs:**

- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.
- `wavenumber` (rad/m): phase change per metre of travel; finite and greater than 0.
- `reflection` (no unit): complex reflected-wave coefficient; each part can be any finite value.

**Result:** Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

**It fails when:** An input breaks a limit above, the waves cancel exactly, or the result is not finite.

### BarrierPathDifference

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Inputs:**

- `source` (m): source coordinates `[x, y]`; each coordinate finite.
- `edge` (m): barrier edge coordinates `[x, y]`; each coordinate finite.
- `receiver` (m): listener coordinates `[x, y]`; each finite, with receiver x greater than source x.

**Result:** Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### FresnelNumber

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Inputs:**

- `pathDifference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.

**Result:** Signed Fresnel number, with no unit; negative values are retained.

**It fails when:** An input breaks a limit above, or the result is not finite.

### BarrierAttenuation

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Inputs:**

- `pathDifference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.
- `c2` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `c3` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `meteorologicalFactor` (no unit): caller-supplied weather factor; finite, greater than 0 and at most 1.

**Result:** Barrier attenuation in dB; no upper limit is applied.

**It fails when:** An input breaks a limit above, the logarithm input is not positive, or the result is not finite.

### KurzeAndersonAttenuation

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Inputs:**

- `fresnelNumber` (no unit): extra path measure relative to the wavelength; finite and at least 0.

**Result:** Barrier attenuation in dB; the value at zero is 5 dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

### RayRadiusOfCurvature

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Inputs:**

- `soundSpeed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launchAngle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.

**Result:** Ray radius in m.

**It fails when:** An input breaks a limit above, the gradient is zero, or the result is not finite.

### RayHeight

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Inputs:**

- `soundSpeed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launchAngle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.
- `distance` (m): horizontal distance from the launch point; finite and at least 0.

**Result:** Ray height relative to the launch point in m; it can be negative.

**It fails when:** An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite.

### ShadowZoneDistance

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Inputs:**

- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `soundSpeed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.

**Result:** Start distance of the shadow zone in m.

**It fails when:** An input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite.

### ReceiverLevel

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Inputs:**

- `soundPowerLevel` (dB re 1 pW): source sound power level; any finite value.
- `directivityCorrection` (dB): level change in the receiver direction; any finite value.
- `attenuations` (dB): list of level losses; each entry finite, including negative values; an empty list is valid.

**Result:** Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**It fails when:** An input breaks a limit above, or the result is not finite.

### MeteorologicalCorrection

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Inputs:**

- `c0` (dB): caller-supplied weather constant; finite and at least 0.
- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Weather correction in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

### AWeightedLevel

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Inputs:**

- `bandLevels` (dB): nonempty list of sound levels; each entry finite.
- `aCorrections` (dB): hearing corrections in matching band order; each entry finite and list length equal to `band_levels`.

**Result:** Combined A-weighted level in dB, with the same reference as the band levels.

**It fails when:** An input breaks a limit above, or the result is not finite.

### GroundAttenuationAlternative

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Inputs:**

- `meanHeight` (m): mean sound path height above ground; finite and at least 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Ground attenuation in dB, at least 0.

**It fails when:** An input breaks a limit above, or the result is not finite.

### Version

**In plain words:** Tells you which version of the core library is loaded.

**Result:** The version text of the loaded C library.

### ErrorKindName

**In plain words:** Gives the name that the C library uses for an error kind.

**Inputs:**

- `kind` (no unit): an `ErrorKind` value.

**Result:** The kind name as text, for example `INVALID_INPUT`.

## C coverage and exclusions

Every C function has a C# method, except the function below.
The header declares no callback or solver function, so this API needs no callback interface.

Excluded C function: `rm_outdoorsound_error_kind` — it takes a raw status code, and a status code never reaches the caller; the `Kind` property of the exception gives the kind as an `ErrorKind`.

The Rust float trait and its constructor have no corresponding C functions:

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

Use the numeric operations of .NET for those Rust float trait operations.

## Numbers with an uncertainty

You can give a call a measured number for each input: a value and its standard deviation.
The method has the same name as the plain method. The plain call does not change.
Each real argument becomes a `Measured`; `Measured.Exact(x)` is an exact input.
The inputs are independent. For linked inputs, call the method with the ending `Propagate`.
It takes spans of values and standard deviations and a correlation matrix.

```csharp
using System.Globalization;
using RiceMath.OutdoorSound;

double plain = OutdoorSound.FresnelNumber(0.5, 0.25);
Console.WriteLine(string.Create(CultureInfo.InvariantCulture, $"Plain: {plain:F6}"));
var result = OutdoorSound.FresnelNumber(new Measured(0.5, 0.01), Measured.Exact(0.25));
Console.WriteLine(string.Create(CultureInfo.InvariantCulture,
    $"Uncertain: {result.Value:F6} +/- {result.StdDev:F6}"));
foreach (string warning in result.Warnings)
{
    Console.WriteLine(warning);
}
```

Output:

```text
Plain: 4.000000
Uncertain: 4.000000 +/- 0.080000
```

`Value` has the bits of the plain result. `Gradient` holds the partial derivatives.
A `near_limit` warning means that the input, plus or minus 2 standard deviations, leaves its range.
You get the full result and `Warnings` names the input; `ToString` shows it. It is not a failure.
Plain calls do not change: same signature, result and error messages.
A standard deviation that is negative, infinite or NaN throws `OutdoorSoundException` with kind
`BadStdDev` and the field `std_dev`. Other new kinds are `BadCorrelation` and `Unavailable`.
When an output is unavailable at a jump of the formula, read it with `IsAvailable` first;
`Value` and `StdDev` of an unavailable output throw `OutdoorSoundException` with the reason.
A call with one output that is unavailable throws at once.

## Release notes

Version 0.1.2: C# bindings for all 25 calculations in both precisions and the C queries.
Includes structured errors, span arguments and complex result records.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under MIT OR Apache-2.0: [MIT](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT) or Apache-2.0.

<!-- user-page -->

## C number forms pending this language

The C ratio and integer forms will be added by a separate task for this language.

Excluded C function: `rm_outdoorsound_barrier_attenuation_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_barrier_attenuation_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_delany_bazley_impedance_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_delany_bazley_impedance_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_divergence_between_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_divergence_between_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_finite_line_source_level_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_finite_line_source_level_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_fresnel_number_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_fresnel_number_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_ground_attenuation_alternative_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_ground_attenuation_alternative_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_kurze_anderson_attenuation_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_kurze_anderson_attenuation_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_line_source_level_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_line_source_level_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_molar_concentration_water_vapour_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_molar_concentration_water_vapour_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_path_length_difference_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_path_length_difference_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_plane_wave_reflection_coefficient_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_plane_wave_reflection_coefficient_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_point_source_level_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_point_source_level_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_ray_height_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_ray_height_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_ray_radius_of_curvature_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_ray_radius_of_curvature_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_shadow_zone_distance_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_shadow_zone_distance_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_specular_cos_angle_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_specular_cos_angle_ratio` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_two_ray_excess_attenuation_i64` — the forms of this language come with its own task.

Excluded C function: `rm_outdoorsound_two_ray_excess_attenuation_ratio` — the forms of this language come with its own task.
