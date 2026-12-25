# Estimate outdoor sound with ricemath-outdoor-sound for Ada

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
The Ada package is a native Ada 2022 port. It has no other dependency.

## Install

The crate is not in the Alire index yet. Until then, build it from a copy of this repository.

With Alire, add the crate from the copy. Use the crate name of `ada/alire.toml` and the path of the copy:

```sh
alr with ricemath_outdoor_sound --use=<path of the copy>/ada
```

Without Alire, add the project file `ada/ricemath_outdoor_sound.gpr` to your own project and build with `gprbuild`:

```ada
with "ricemath_outdoor_sound.gpr";
```

## Use

Each group of functions is a generic package. Instantiate it with a float type and the
matching instance of `Ricemath_Outdoor_Sound.Numerics`. Use `Float` with `Single`,
or `Long_Float` with `Double`. The examples use these instances:

```ada
package Air is new Ricemath_Outdoor_Sound.Absorption (Long_Float, Double);
package Spread is new Ricemath_Outdoor_Sound.Spreading (Long_Float, Double);
package Surface is new Ricemath_Outdoor_Sound.Reflection (Long_Float, Double);
package Ground_Path is new Ricemath_Outdoor_Sound.Ground (Long_Float, Double);
package Wall is new Ricemath_Outdoor_Sound.Barrier (Long_Float, Double);
package Ray is new Ricemath_Outdoor_Sound.Refraction (Long_Float, Double);
package Level is new Ricemath_Outdoor_Sound.Budget (Long_Float, Double);
```

Units are SI: Hz, K, Pa, m, m/s, 1/s and radians. Humidity is in percent.
Complex values have the fields `Re` and `Im`. Points are `[x, y]` in metres.

## Errors

Each function returns a result record. Check `Kind` before you read `Value`.
`Kind` is `Success`, `Invalid_Input` or `No_Value`. Otherwise `Fault` holds the cause.
`Display (Fault)` gives the text, such as `invalid input temperature: must be greater than 0`.

## Example

This program calls three functions, one function with an uncertainty and one error case. A test keeps this page equal to it.

<!-- code of ada/examples/example.adb -->

```ada
with Ada.Long_Float_Text_IO;
with Ada.Strings.Fixed;
with Ricemath_Outdoor_Sound.Absorption;
with Ricemath_Outdoor_Sound.Spreading;

package body Example is
   use Ricemath_Outdoor_Sound;
   package Air is new Absorption (Long_Float, Double);
   package Spread is new Spreading (Long_Float, Double);

   function Image (Item : Long_Float) return String;
   function Image (Item : Long_Float) return String is
      Text : String (1 .. 15);
   begin
      Ada.Long_Float_Text_IO.Put (Text, Item, Aft => 9, Exp => 2);
      return Ada.Strings.Fixed.Trim (Text, Ada.Strings.Left);
   end Image;

   function Image (Item : Double.Result) return String;
   function Image (Item : Double.Result) return String is
   begin
      if Item.Kind /= Success then
         return Display (Item.Fault);
      end if;
      return Image (Item.Value);
   end Image;

   function Output return String is
      Ratio : constant Double.Result := Air.Saturation_Pressure_Ratio (293.15);
      Loss  : constant Double.Result :=
        Air.Attenuation_Coefficient (1000.0, 293.15, 50.0, 101_325.0);
      Level : constant Double.Result :=
        Spread.Point_Source_Level (100.0, 2.0, 50.0);
      Unc   : constant Spread.U.Measured_Result :=
        Spread.Point_Source_Level ((100.0, 1.0), (2.0, 0.1), (50.0, 0.5));
      Bad   : constant Double.Result := Air.Saturation_Pressure_Ratio (0.0);
   begin
      return
        "Saturation pressure ratio: "
        & Image (Ratio)
        & ASCII.LF
        & "Air loss in dB/m: "
        & Image (Loss)
        & ASCII.LF
        & "Level in dB: "
        & Image (Level)
        & ASCII.LF
        & "Std dev of level in dB: "
        & (if Unc.Kind = Success then Image (Unc.Std_Dev) else "failed")
        & ASCII.LF
        & "Error: "
        & Image (Bad)
        & ASCII.LF;
   end Output;
end Example;
```

<!-- expected output of ada/examples/example_main.adb -->

```text
Saturation pressure ratio: 2.306074960E-2
Air loss in dB/m: 4.664731874E-3
Level in dB: 5.803880123E+1
Std dev of level in dB: 1.026984611E+0
Error: invalid input temperature: must be greater than 0
```

## Uncertain numbers

Some functions accept a number with an uncertainty. A `Measured` holds a `Value` and a `Std_Dev`
(`Exact (X)` has a `Std_Dev` of 0). A call with `Measured` arguments has the same name as the plain
call. Every function that has an uncertainty form in the C library has a `Measured` overload in Ada:
`Absorption.Saturation_Pressure_Ratio`, `Molar_Concentration_Water_Vapour`, `Relaxation_Frequency_Oxygen`,
`Relaxation_Frequency_Nitrogen` and `Attenuation_Coefficient`; `Spreading.Point_Source_Level`,
`Divergence_Between`, `Line_Source_Level` and `Finite_Line_Source_Level`; `Reflection.Delany_Bazley_Impedance` and `Plane_Wave_Reflection_Coefficient`; `Ground.Path_Length_Difference`,
`Specular_Cos_Angle` and `Two_Ray_Excess_Attenuation`; `Barrier.Path_Difference` (the C name is
`barrier_path_difference`), `Fresnel_Number`, `Attenuation` (the C name is `barrier_attenuation`) and
`Kurze_Anderson_Attenuation`; `Refraction.Ray_Radius_Of_Curvature`, `Ray_Height` and `Shadow_Zone_Distance`;
`Budget.Meteorological_Correction` and `Ground_Attenuation_Alternative`. `Receiver_Level` and
`A_Weighted_Level` take arrays and have no uncertainty form in C. A test of the gate
(`tests/ada_uncertainty_gate.rs`) fails when a function of the C header has no Ada form.
The program of the Example section shows one plain call and one call with an uncertainty; the gate builds
and runs it.

```ada
package Spread is new Spreading (Long_Float, Double);
--  Plain call:
Level : constant Double.Result := Spread.Point_Source_Level (100.0, 2.0, 50.0);
--  Measured call, the same function with a Std_Dev for each input:
Result : constant Spread.U.Measured_Result :=
  Spread.Point_Source_Level ((100.0, 1.0), (2.0, 0.1), (50.0, 0.5));
```

The result has `Value`, `Std_Dev`, the `Gradient` of the output for each input in argument order and a
`Remark` (the note). `Image (Result.Remark)` is empty, or it reads `near_limit: distance` when two
`Std_Dev` of an input reach the end of its range. Pass a correlation matrix as the last argument
(`Identity (N)` by default). A negative or non-finite `Std_Dev` gives an `Invalid_Input` result that
names `std_dev`. Reading `Value` of a failed result raises `Constraint_Error`.

Plain calls do not change: their signatures, result types, bits and errors are the same as before.

## Functions

### Saturation_Pressure_Ratio

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

- **Call:** `R : constant Double.Result := Air.Saturation_Pressure_Ratio (293.15);`
- **Inputs:** `temperature` (K): air temperature; finite and greater than 0.
- **Result:** Saturation pressure divided by 101325 Pa, with no unit.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Molar_Concentration_Water_Vapour
**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

- **Call:** `R : constant Double.Result := Air.Molar_Concentration_Water_Vapour (50.0, 293.15, 101_325.0);`
- **Inputs:** `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive. `temperature` (K): air temperature; finite and greater than 0. `pressure` (Pa): air pressure; finite and greater than 0.
- **Result:** Water vapour molar concentration, in percent.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Relaxation_Frequency_Oxygen

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

- **Call:** `R : constant Double.Result := Air.Relaxation_Frequency_Oxygen (1.0, 101_325.0);`
- **Inputs:** `molar_concentration` (%): water molecule share; finite and at least 0. `pressure` (Pa): air pressure; finite and greater than 0.
- **Result:** Oxygen relaxation frequency, in Hz.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Relaxation_Frequency_Nitrogen

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

- **Call:** `R : constant Double.Result := Air.Relaxation_Frequency_Nitrogen (1.0, 293.15, 101_325.0);`
- **Inputs:** `molar_concentration` (%): water molecule share; finite and at least 0. `temperature` (K): air temperature; finite and greater than 0. `pressure` (Pa): air pressure; finite and greater than 0.
- **Result:** Nitrogen relaxation frequency, in Hz.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Attenuation_Coefficient

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

- **Call:** `R : constant Double.Result := Air.Attenuation_Coefficient (1000.0, 293.15, 50.0, 101_325.0);`
- **Inputs:** `frequency` (Hz): sound frequency; finite and greater than 0. `temperature` (K): air temperature; finite and greater than 0. `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive. `pressure` (Pa): air pressure; finite and greater than 0.
- **Result:** Air attenuation in dB/m; multiply by the path length in m to get loss in dB.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Point_Source_Level
**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

- **Call:** `R : constant Double.Result := Spread.Point_Source_Level (100.0, 2.0, 50.0);`
- **Inputs:** `sound_power_level` (dB re 1 pW): source sound power level; any finite value. `directivity_factor` (no unit): power ratio in the receiver direction compared with an equal source in all directions; finite and greater than 0. `distance` (m): distance from the source; finite and greater than 0.
- **Result:** Sound pressure level in dB re 20 micropascals.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Divergence_Between
**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

- **Call:** `R : constant Double.Result := Spread.Divergence_Between (10.0, 50.0);`
- **Inputs:** `reference_distance` (m): starting source-to-receiver distance; finite and greater than 0. `distance` (m): distance from the source; finite and greater than 0.
- **Result:** Spreading loss in dB; negative when the new distance is smaller.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Line_Source_Level
**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

- **Call:** `R : constant Double.Result := Spread.Line_Source_Level (100.0, 50.0);`
- **Inputs:** `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value. `distance` (m): perpendicular distance to the line; finite and greater than 0.
- **Result:** Sound pressure level in dB re 20 micropascals.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Finite_Line_Source_Level
**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

- **Call:** `R : constant Double.Result := Spread.Finite_Line_Source_Level (100.0, 50.0, -20.0, 20.0);`
- **Inputs:** `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value. `distance` (m): perpendicular distance to the line; finite and greater than 0. `start` (m): first endpoint along the line, measured from the nearest point to the receiver; any finite value. `end` (m): second endpoint in the same coordinates; finite and greater than `start`.
- **Result:** Sound pressure level in dB re 20 micropascals.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Delany_Bazley_Impedance
**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

- **Call:** `R : constant Double.Complex_Result := Surface.Delany_Bazley_Impedance (1000.0, 20_000.0);`
- **Inputs:** `frequency` (Hz): sound frequency; finite and greater than 0. `flow_resistivity` (Pa s/m²): resistance to air flow through the ground; finite and greater than 0.
- **Result:** Complex normalized ground impedance, with no unit.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Plane_Wave_Reflection_Coefficient
**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

- **Call:** `R : constant Double.Complex_Result := Surface.Plane_Wave_Reflection_Coefficient ((Re => 5.0, Im => -2.0), 0.5);`
- **Inputs:** `impedance` (no unit): complex normalized surface impedance; finite real part at least 0 and any finite imaginary part. `cos_angle` (no unit): cosine of the incoming angle from the surface normal; finite, from 0 to 1 inclusive.
- **Result:** Complex reflection coefficient, with no unit.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Path_Length_Difference
**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

- **Call:** `R : constant Double.Result := Ground_Path.Path_Length_Difference (2.0, 1.5, 50.0);`
- **Inputs:** `source_height` (m): source height above ground; finite and at least 0. `receiver_height` (m): receiver height above ground; finite and at least 0. `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.
- **Result:** Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Specular_Cos_Angle
**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

- **Call:** `R : constant Double.Result := Ground_Path.Specular_Cos_Angle (2.0, 1.5, 50.0);`
- **Inputs:** `source_height` (m): source height above ground; finite and at least 0. `receiver_height` (m): receiver height above ground; finite and at least 0. `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.
- **Result:** Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Two_Ray_Excess_Attenuation
**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

- **Call:** `R : constant Double.Result := Ground_Path.Two_Ray_Excess_Attenuation (2.0, 1.5, 50.0, 18.5, (Re => 0.8, Im => -0.1));`
- **Inputs:** `source_height` (m): source height above ground; finite and at least 0. `receiver_height` (m): receiver height above ground; finite and at least 0. `distance` (m): horizontal source-to-receiver distance; finite and greater than 0. `wavenumber` (rad/m): phase change per metre of travel; finite and greater than 0. `reflection` (no unit): complex reflected-wave coefficient; each part can be any finite value.
- **Result:** Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.
- **Fails when:** An input breaks a limit above, the waves cancel exactly, or the result is not finite.

### Barrier_Path_Difference
**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

- **Call:** `R : constant Double.Result := Wall.Path_Difference ([0.0, 2.0], [10.0, 5.0], [30.0, 1.5]);`
- **Inputs:** `source` (m): source coordinates `[x, y]`; each coordinate finite. `edge` (m): barrier edge coordinates `[x, y]`; each coordinate finite. `receiver` (m): listener coordinates `[x, y]`; each finite, with receiver x greater than source x.
- **Result:** Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Fresnel_Number
**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

- **Call:** `R : constant Double.Result := Wall.Fresnel_Number (0.5, 0.34);`
- **Inputs:** `path_difference` (m): signed extra path length; any finite value. `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.
- **Result:** Signed Fresnel number, with no unit; negative values are retained.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Barrier_Attenuation
**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

- **Call:** `R : constant Double.Result := Wall.Attenuation (0.5, 0.34, 20.0, 1.0, 1.0);`
- **Inputs:** `path_difference` (m): signed extra path length; any finite value. `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0. `c2` (no unit): caller-supplied barrier coefficient; finite and greater than 0. `c3` (no unit): caller-supplied barrier coefficient; finite and greater than 0. `meteorological_factor` (no unit): caller-supplied weather factor; finite, greater than 0 and at most 1.
- **Result:** Barrier attenuation in dB; no upper limit is applied.
- **Fails when:** An input breaks a limit above, the logarithm input is not positive, or the result is not finite.

### Kurze_Anderson_Attenuation
**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

- **Call:** `R : constant Double.Result := Wall.Kurze_Anderson_Attenuation (2.0);`
- **Inputs:** `fresnel_number` (no unit): extra path measure relative to the wavelength; finite and at least 0.
- **Result:** Barrier attenuation in dB; the value at zero is 5 dB.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Ray_Radius_Of_Curvature
**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

- **Call:** `R : constant Double.Result := Ray.Ray_Radius_Of_Curvature (340.0, 0.1, 0.0);`
- **Inputs:** `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0. `gradient` (1/s): change in sound speed per metre of height; any finite value. `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.
- **Result:** Ray radius in m.
- **Fails when:** An input breaks a limit above, the gradient is zero, or the result is not finite.

### Ray_Height
**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

- **Call:** `R : constant Double.Result := Ray.Ray_Height (340.0, 0.1, 0.1, 100.0);`
- **Inputs:** `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0. `gradient` (1/s): change in sound speed per metre of height; any finite value. `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2. `distance` (m): horizontal distance from the launch point; finite and at least 0.
- **Result:** Ray height relative to the launch point in m; it can be negative.
- **Fails when:** An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite.

### Shadow_Zone_Distance
**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

- **Call:** `R : constant Double.Result := Ray.Shadow_Zone_Distance (2.0, 1.5, 340.0, -0.1);`
- **Inputs:** `source_height` (m): source height above ground; finite and at least 0. `receiver_height` (m): receiver height above ground; finite and at least 0. `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0. `gradient` (1/s): change in sound speed per metre of height; any finite value.
- **Result:** Start distance of the shadow zone in m.
- **Fails when:** An input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite.

### Receiver_Level
**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

- **Call:** `R : constant Double.Result := Level.Receiver_Level (100.0, 3.0, [10.0, 2.0, 1.0]);`
- **Inputs:** `sound_power_level` (dB re 1 pW): source sound power level; any finite value. `directivity_correction` (dB): level change in the receiver direction; any finite value. `attenuations` (dB): list of level losses; each entry finite, including negative values; an empty list is valid.
- **Result:** Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Meteorological_Correction

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

- **Call:** `R : constant Double.Result := Level.Meteorological_Correction (2.0, 2.0, 1.5, 100.0);`
- **Inputs:** `c0` (dB): caller-supplied weather constant; finite and at least 0. `source_height` (m): source height above ground; finite and at least 0. `receiver_height` (m): receiver height above ground; finite and at least 0. `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.
- **Result:** Weather correction in dB.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### A_Weighted_Level
**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

- **Call:** `R : constant Double.Result := Level.A_Weighted_Level ([60.0, 62.0], [-26.2, -16.1]);`
- **Inputs:** `band_levels` (dB): nonempty list of sound levels; each entry finite. `a_corrections` (dB): hearing corrections in matching band order; each entry finite and list length equal to `band_levels`.
- **Result:** Combined A-weighted level in dB, with the same reference as the band levels.
- **Fails when:** An input breaks a limit above, or the result is not finite.

### Ground_Attenuation_Alternative
**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

- **Call:** `R : constant Double.Result := Level.Ground_Attenuation_Alternative (1.5, 100.0);`
- **Inputs:** `mean_height` (m): mean sound path height above ground; finite and at least 0. `distance` (m): distance from the source; finite and greater than 0.
- **Result:** Ground attenuation in dB, at least 0.
- **Fails when:** An input breaks a limit above, or the result is not finite.

Not in this language: new from_f64 to_f64 abs min max sqrt exp exp_m1 ln ln_1p log10 exp10 powf sin cos tanh atan2 hypot is_nan is_finite

## Release notes

- 0.1.1: all 25 functions, for `Float` and `Long_Float`, with a checked example.

## Licence

MIT or Apache-2.0, as you choose.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
