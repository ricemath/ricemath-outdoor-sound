# Outdoor sound for Java

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library estimates how much sound reaches a place outdoors.
It calculates air loss, spreading, ground reflection, barriers and bent sound rays.
You supply air conditions, distances and the coefficients required by your model.
Use Java 22 or later. No JNI or extra Java package is needed.

## Install and run

Add the Maven dependency for version 0.1.2:

```xml
<dependency>
  <groupId>com.ricemath</groupId>
  <artifactId>ricemath-outdoor-sound</artifactId>
  <version>0.1.2</version>
</dependency>
```

For Gradle: `implementation("com.ricemath:ricemath-outdoor-sound:0.1.2")`.
If the registry does not have this version, build it from the source. Use a copy of the repository. The Java source is in the
[Java directory](https://github.com/ricemath/ricemath-outdoor-sound/tree/main/java).
For Linux:

1. Install Rust and build the C library:

   ```sh
   cargo build --release -p ricemath-outdoor-sound-capi
   ```

2. Compile the Java classes:

   ```sh
   javac --release 22 -d target/java/classes java/src/main/java/com/ricemath/outdoorsound/*.java
   ```

3. Make a jar:

   ```sh
   jar --create --file target/java/ricemath-outdoor-sound.jar -C target/java/classes .
   ```

4. Run your program with the jar on the class path. Set the system property `ricemath.outdoor-sound.lib` to the full path of the C library (or set the environment variable `RICEMATH_OUTDOOR_SOUND_LIB`):

   ```sh
   java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$PWD/target/release/libricemath_outdoor_sound_capi.so" -cp target/java/ricemath-outdoor-sound.jar:. YourProgram
   ```

To run the example of this page from the classes:

```sh
javac --release 22 -cp target/java/classes -d target/java/classes java/src/test/java/com/ricemath/outdoorsound/Example.java
java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$PWD/target/release/libricemath_outdoor_sound_capi.so" -cp target/java/classes com.ricemath.outdoorsound.Example
```

When the package is on Maven Central, this command installs it:

```xml
<dependency>
  <groupId>com.ricemath</groupId>
  <artifactId>ricemath-outdoor-sound</artifactId>
  <version>0.1.2</version>
</dependency>
```

For Gradle:

```groovy
implementation 'com.ricemath:ricemath-outdoor-sound:0.1.2'
```

The jar from the package includes Linux x86_64 and aarch64,
macOS x86_64 and aarch64, and Windows x86_64. No separate C installation is needed
on these platforms. Windows aarch64 is not bundled.
Run with `--enable-native-access=ALL-UNNAMED`.

The loader checks, in order:

1. The file named by `-Dricemath.outdoor-sound.lib=/absolute/path/to/library`.
2. The file named by `RICEMATH_OUTDOOR_SOUND_LIB`.
3. A resource at `/native/<os>-<arch>/<file>` in the jar or class path.
4. `java.library.path`, then the operating system library search path.

`<os>` is `linux`, `macos` or `windows`; `<arch>` is `x86_64` or `aarch64` (Java aliases `amd64` and `arm64` are normalized).
The file is `libricemath_outdoor_sound_capi.so` on Linux,
`libricemath_outdoor_sound_capi.dylib` on macOS, or `ricemath_outdoor_sound_capi.dll` on Windows.
A selected property or environment file that cannot load raises `UnsatisfiedLinkError`.
The message names the platform, property and expected file.
A packed library is extracted into a private temporary directory. A shutdown hook unloads it
and removes the file and directory when the process exits normally.

## Example

Save this complete example as `Example.java` in package `com.ricemath.outdoorsound`:

```java
package com.ricemath.outdoorsound;

import java.util.Locale;

public final class Example {
    private Example() { }

    public static void main(String[] args) {
        double level = OutdoorSound.pointSourceLevel(100.0, 1.0, 50.0);
        System.out.printf(Locale.ROOT, "Receiver: %.3f dB%n", level);
        try {
            OutdoorSound.kurzeAndersonAttenuation(-1.0);
        } catch (OutdoorSoundException error) {
            System.out.println(error.kind() + ": " + error.field());
        }
    }
}
```

Output:

```text
Receiver: 55.029 dB
INVALID_INPUT: fresnel_number
```

## Read an error

A rejected calculation throws `OutdoorSoundException`, an unchecked exception.
`kind()` gives `INVALID_INPUT`, `NO_VALUE`, `NULL_POINTER`, `PANIC` or `UNKNOWN_ERROR`.
`field()` names the C input and `reason()` explains the failure.
`parameterPosition()` is its one-based C position, or zero when unknown.
The exception message includes the kind, field and reason. C status numbers are not calculation results.

`set()` is the C detail presence mask. Check `hasExpected()`, `hasFound()`, `hasIndex()`,
`hasExpectedValue()` and `hasFoundValue()` before reading `expected()`, `found()`, `index()`,
`expectedValue()` or `foundValue()`. Counts and indices retain unsigned C bits in a Java `long`.
A zero in an absent field carries no meaning.
Java null arrays raise `NullPointerException`; points and complex inputs with a length other than two
raise `IllegalArgumentException` before entering C.

## Uncertainty

Plain calls do not change: `double` and `float` methods give the same bits as before.
Each scoped method also has an overload of the same name that takes `Measured` inputs, so you can
call both forms side by side. The plain call returns a number; the measured call returns an
`UncertainResult` with `value()` (the same bits as the plain call), `stdDev()` and `gradient()`.

| Plain call | Measured call |
| --- | --- |
| `double level = OutdoorSound.pointSourceLevel(100.0, 1.0, 50.0);` | `UncertainResult level = OutdoorSound.pointSourceLevel(new Measured(100.0, 1.0), Measured.exact(1.0), new Measured(50.0, 0.5));` |
| `level` is a `double`. | `level.value()` equals the plain result; `level.stdDev()` is the standard deviation. |

The complete program is `java/src/test/java/com/ricemath/outdoorsound/MeasuredExample.java`. Output:

```text
Plain: 55.029 dB
Measured: 55.029 dB, standard deviation 1.004 dB
```

A measured call can throw `OutdoorSoundException` with the input or output named. Near a corner or
input limit it returns the result with a near_limit warning in `warnings()`.

`Measured(value, stdDev)` holds a value and a standard deviation (finite, not negative; `Measured.exact(x)` has 0).
Each scoped function has a method ending in `Propagate`, for example
`pointSourceLevelPropagate(double[] values, double[] stdDevs, double[] correlation)`. `correlation` is `null`
(independent inputs) or the row-major n by n matrix. The method returns an `UncertainResult` with `value()`,
`stdDev()` and `gradient()` (a `ComplexUncertainResult` for two outputs). When the C library marks an output
unavailable, `isAvailable()` is false and reading it throws `OutdoorSoundException` with kind `UNAVAILABLE`.
A bad standard deviation or correlation matrix gives the kinds `BAD_STD_DEV` and `BAD_CORRELATION`.

See also [the guide](../docs/guide/numbers-with-an-uncertainty.md).

## Functions

Import `com.ricemath.outdoorsound.OutdoorSound` and call its static methods.
Each calculation has a `double` form and a `float` overload with the same name.
Use `f` literals and `float[]` for the float overload. Returned scalars use the input precision.
`delanyBazleyImpedance` and `planeWaveReflectionCoefficient` return `Complex` or `ComplexF32` records,
with `re()` and `im()` components. Complex inputs are arrays of real then imaginary components.
Points are arrays of two coordinates. Slices are `double[]` or `float[]`; no native pointer is required.
Each call copies arrays into its own confined arena, then releases all call memory.
Calls can run concurrently. Do not change an input array while a call copies it.

Lengths use metres, temperatures kelvin, pressure pascals and angles radians.
Relative humidity and molar concentration use percent. Levels and losses use decibels.
The spreading functions assume air impedance of 400 pascal seconds per metre.
A passive ground impedance has a negative imaginary part.
The input limits are numerical checks; you must check the physical model's range.
The ISO equations have not been checked against the standard text.
Supply table coefficients and limits yourself. The equations do not replace engineering judgement.

### saturationPressureRatio

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Inputs:**

- `temperature` (K): air temperature; finite and greater than 0.

**Result:** Saturation pressure divided by 101325 Pa, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### molarConcentrationWaterVapour

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Inputs:**

- `relativeHumidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Water vapour molar concentration, in percent.

**It fails when:** An input breaks a limit above, or the result is not finite.

### relaxationFrequencyOxygen

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Inputs:**

- `molarConcentration` (%): water molecule share; finite and at least 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Oxygen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

### relaxationFrequencyNitrogen

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Inputs:**

- `molarConcentration` (%): water molecule share; finite and at least 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Nitrogen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

### attenuationCoefficient

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `relativeHumidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

### pointSourceLevel

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Inputs:**

- `soundPowerLevel` (dB re 1 pW): source sound power level; any finite value.
- `directivityFactor` (no unit): power ratio in the receiver direction compared with an equal source in all directions; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

### divergenceBetween

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Inputs:**

- `referenceDistance` (m): starting source-to-receiver distance; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Spreading loss in dB; negative when the new distance is smaller.

**It fails when:** An input breaks a limit above, or the result is not finite.

### lineSourceLevel

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Inputs:**

- `soundPowerLevel` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

### finiteLineSourceLevel

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Inputs:**

- `soundPowerLevel` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.
- `start` (m): first endpoint along the line, measured from the nearest point to the receiver; any finite value.
- `end` (m): second endpoint in the same coordinates; finite and greater than `start`.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

### delanyBazleyImpedance

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `flowResistivity` (Pa s/m²): resistance to air flow through the ground; finite and greater than 0.

**Result:** Complex normalized ground impedance, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### planeWaveReflectionCoefficient

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Inputs:**

- `impedance` (no unit): complex normalized surface impedance; finite real part at least 0 and any finite imaginary part.
- `cosAngle` (no unit): cosine of the incoming angle from the surface normal; finite, from 0 to 1 inclusive.

**Result:** Complex reflection coefficient, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### pathLengthDifference

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Inputs:**

- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**It fails when:** An input breaks a limit above, or the result is not finite.

### specularCosAngle

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Inputs:**

- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### twoRayExcessAttenuation

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Inputs:**

- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.
- `wavenumber` (rad/m): phase change per metre of travel; finite and greater than 0.
- `reflection` (no unit): complex reflected-wave coefficient; each part can be any finite value.

**Result:** Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

**It fails when:** An input breaks a limit above, the waves cancel exactly, or the result is not finite.

### barrierPathDifference

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Inputs:**

- `source` (m): source coordinates `[x, y]`; each coordinate finite.
- `edge` (m): barrier edge coordinates `[x, y]`; each coordinate finite.
- `receiver` (m): listener coordinates `[x, y]`; each finite, with receiver x greater than source x.

**Result:** Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

### fresnelNumber

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Inputs:**

- `pathDifference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.

**Result:** Signed Fresnel number, with no unit; negative values are retained.

**It fails when:** An input breaks a limit above, or the result is not finite.

### barrierAttenuation

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Inputs:**

- `pathDifference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.
- `c2` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `c3` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `meteorologicalFactor` (no unit): caller-supplied weather factor; finite, greater than 0 and at most 1.

**Result:** Barrier attenuation in dB; no upper limit is applied.

**It fails when:** An input breaks a limit above, the logarithm input is not positive, or the result is not finite.

### kurzeAndersonAttenuation

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Inputs:**

- `fresnelNumber` (no unit): extra path measure relative to the wavelength; finite and at least 0.

**Result:** Barrier attenuation in dB; the value at zero is 5 dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

### rayRadiusOfCurvature

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Inputs:**

- `soundSpeed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launchAngle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.

**Result:** Ray radius in m.

**It fails when:** An input breaks a limit above, the gradient is zero, or the result is not finite.

### rayHeight

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Inputs:**

- `soundSpeed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launchAngle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.
- `distance` (m): horizontal distance from the launch point; finite and at least 0.

**Result:** Ray height relative to the launch point in m; it can be negative.

**It fails when:** An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite.

### shadowZoneDistance

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Inputs:**

- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `soundSpeed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.

**Result:** Start distance of the shadow zone in m.

**It fails when:** An input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite.

### receiverLevel

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Inputs:**

- `soundPowerLevel` (dB re 1 pW): source sound power level; any finite value.
- `directivityCorrection` (dB): level change in the receiver direction; any finite value.
- `attenuations` (dB): list of level losses; each entry finite, including negative values; an empty list is valid.

**Result:** Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**It fails when:** An input breaks a limit above, or the result is not finite.

### meteorologicalCorrection

Withdrawn: see [WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Inputs:**

- `c0` (dB): caller-supplied weather constant; finite and at least 0.
- `sourceHeight` (m): source height above ground; finite and at least 0.
- `receiverHeight` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Weather correction in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

### aWeightedLevel

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Inputs:**

- `bandLevels` (dB): nonempty list of sound levels; each entry finite.
- `aCorrections` (dB): hearing corrections in matching band order; each entry finite and list length equal to `bandLevels`.

**Result:** Combined A-weighted level in dB, with the same reference as the band levels.

**It fails when:** An input breaks a limit above, or the result is not finite.

### groundAttenuationAlternative

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Inputs:**

- `meanHeight` (m): mean sound path height above ground; finite and at least 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Ground attenuation in dB, at least 0.

**It fails when:** An input breaks a limit above, or the result is not finite.

### errorKind

**Inputs:** `code`, an encoded C status, as an `int`.

**Result:** An `OutdoorSoundException.Kind` enum. Unknown kinds give `UNKNOWN_ERROR`.

### errorKindName

**Inputs:** `code`, an encoded C status, as an `int`.

**Result:** The C kind name as a Java string.

### version

**Inputs:** None.

**Result:** The loaded C library version as a Java string.

## C coverage and exclusions

The plain and single precision C functions are callable. The ratio and integer forms
are excluded below; the forms of this language come with its own task.
The header declares no callback or solver function, so this API needs no callback interface.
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

The Rust float trait and its constructor have no corresponding C functions:

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

Use Java numeric operations for those Rust float trait operations.

## Release notes

Version 0.1.2: Java 22 bindings for all 25 calculations in both precisions and the three C queries.
Includes structured errors, array arguments and complex result records.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
