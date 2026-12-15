# ricemath-outdoor-sound

<<<<<<< HEAD
**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#js) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#r) | [Perl (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#perl) | [Java (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#java) | [Ada (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#fortran) | [MATLAB and Octave (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#matlab) | [C# and .NET (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#csharp) | [Excel (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb)
=======
**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#c) | [R (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#r) | [Perl (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#perl) | [Java (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#java) | [Ada (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#fortran) | [MATLAB and Octave (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#matlab) | [C# and .NET (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#csharp) | [Excel (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb)
>>>>>>> origin/dev-001

This library helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
Engineers and programmers can use it to build noise tools.
For example, you can estimate how much a pump can be heard at a nearby house.
You supply the sound from the pump, the distances, and the air conditions.
You can then compare the result with a case that has a wall between the pump and the house.

A pure Go port of every function is in `go/` (package `outdoorsound`, standard library only, `float32` and `float64`); see [docs/go.md](docs/go.md).

The crate works with `f32` and `f64`. It allocates no memory, uses no `unsafe` code and has one dependency, `libm`.

## Install

Run this command in your project:

```sh
cargo add ricemath-outdoor-sound
```

Or add this line to the `[dependencies]` table of your `Cargo.toml`:

```toml
ricemath-outdoor-sound = "0.1"
```

- The crate needs Rust 1.85 or later (edition 2024).
- It runs on any platform that Rust supports. All math goes through `libm`, so each platform gives the same bits.
- It works without the standard library. For `no_std`, use `ricemath-outdoor-sound = { version = "0.1", default-features = false }`.

Import what you need from the crate root. All 25 sound functions are there:

```rust
use ricemath_outdoor_sound::attenuation_coefficient;
```

The sister crate `ricemath-acoustics` gives decibel arithmetic, bands, frequency weightings and room acoustics. The two crates do not depend on each other.

## Optional feature `simd`

The feature `simd` adds vector kernels for the batch functions. It is off by default. Turn it on with:

```sh
cargo add ricemath-outdoor-sound --features simd
```

- It gives an AVX2 kernel (x86-64) or a NEON kernel (ARM64) for `fresnel_number_batch`. The run-time check picks it, and `batch_kernel()` names it.
- The gain is small. See `docs/benchmarks.md` for the measured table.
- Results do not change. Each lane has the same bits as the scalar function.
- Without the feature, the crate has no `unsafe` code.

## Quick start

This program gets a result. It finds how much air absorbs a 1 kHz tone, in decibels per metre:

```rust
use ricemath_outdoor_sound::attenuation_coefficient;

fn main() {
    // 1 kHz, 20 degrees C, 50 percent relative humidity, 1 atm.
    let alpha = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap();
    println!("{alpha:.5} dB/m");
}
```

Printed result:

```text
0.00466 dB/m
```

This program shows an error. A relative humidity above 100 percent is not valid, so the function gives `Err`:

```rust
use ricemath_outdoor_sound::attenuation_coefficient;

fn main() {
    // A relative humidity of 150 percent is not valid.
    match attenuation_coefficient(1000.0_f64, 293.15, 150.0, 101_325.0) {
        Ok(alpha) => println!("{alpha} dB/m"),
        Err(error) => println!("{error:?}"),
    }
}
```

Printed result:

```text
InvalidInput { name: "relative_humidity", reason: "must be in the stated closed range" }
```

Units are SI: hertz, kelvin, pascal, metre, metre per second and radian.
Relative humidity is in percent. Levels and attenuations are in decibels.

## Functions

The crate has 25 sound functions. The index below links each name to its section. Each function works for `f32` and `f64`. In a section, `T` means `f32` or `f64`.

- Air absorption (ISO 9613-1): water vapour, gas relaxation frequencies and the attenuation coefficient.
- Spreading: the level of a point source, of an infinite line source and of a finite line segment.
- Ground reflection: the Delany-Bazley ground impedance and the plane-wave reflection coefficient.
- Ground paths: the path difference and the excess attenuation of the two-ray ground effect.
- Barriers: the path difference over a thin barrier, the Fresnel number and two barrier attenuations.
- Bent sound paths: the rays of a linear sound speed profile and the distance to the shadow zone.
- Combined sound levels: the combination equations of the ISO 9613-2 method.

Outside its stated range, a function gives `Error::InvalidInput` (with the name of the argument) or `Error::NoValue`.
The crate checks only these ranges. It does not check the range of validity that a standard or a paper states. You check that range.
The last two columns give the largest measured error of each function against reference values, in units of `eps * scale`, with the limit that the tests enforce. See Accuracy.

| Function | Gives | Stated range | Largest error, `f64` / limit | Largest error, `f32` / limit |
|---|---|---|---|---|
| [`temperature`](#temperature) | `T` | K | air temperature | finite and greater than 0 |
| [`relative_humidity`](#relative_humidity) | `T` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| [`temperature`](#temperature) | `T` | K | air temperature | finite and greater than 0 |
| [`pressure`](#pressure) | `T` | Pa | air pressure | finite and greater than 0 |
| [`molar_concentration`](#molar_concentration) | `T` | % | water molecule share | finite and at least 0 |
| [`pressure`](#pressure) | `T` | Pa | air pressure | finite and greater than 0 |
| [`molar_concentration`](#molar_concentration) | `T` | % | water molecule share | finite and at least 0 |
| [`temperature`](#temperature) | `T` | K | air temperature | finite and greater than 0 |
| [`pressure`](#pressure) | `T` | Pa | air pressure | finite and greater than 0 |
| [`frequency`](#frequency) | `T` | Hz | sound frequency | finite and greater than 0 |
| [`temperature`](#temperature) | `T` | K | air temperature | finite and greater than 0 |
| [`relative_humidity`](#relative_humidity) | `T` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| [`pressure`](#pressure) | `T` | Pa | air pressure | finite and greater than 0 |
| [`sound_power_level`](#sound_power_level) | `T` | dB re 1 pW | source sound power level | any finite value |
| [`directivity_factor`](#directivity_factor) | `T` | no unit | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| [`distance`](#distance) | `T` | m | distance from the source | finite and greater than 0 |
| [`reference_distance`](#reference_distance) | `T` | m | starting source-to-receiver distance | finite and greater than 0 |
| [`distance`](#distance) | `T` | m | distance from the source | finite and greater than 0 |
| [`sound_power_level`](#sound_power_level) | `T` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| [`distance`](#distance) | `T` | m | perpendicular distance to the line | finite and greater than 0 |
| [`sound_power_level`](#sound_power_level) | `T` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| [`distance`](#distance) | `T` | m | perpendicular distance to the line | finite and greater than 0 |
| [`start`](#start) | `T` | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| [`end`](#end) | `T` | m | second endpoint in the same coordinates | finite and greater than `start` |
| [`frequency`](#frequency) | `T` | Hz | sound frequency | finite and greater than 0 |
| [`flow_resistivity`](#flow_resistivity) | `T` | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |
| [`impedance`](#impedance) | `Complex<T>` | no unit | complex normalized surface impedance | finite real part at least 0 and any finite imaginary part |
| [`cos_angle`](#cos_angle) | `T` | no unit | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |
| [`source_height`](#source_height) | `T` | m | source height above ground | finite and at least 0 |
| [`receiver_height`](#receiver_height) | `T` | m | receiver height above ground | finite and at least 0 |
| [`distance`](#distance) | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| [`source_height`](#source_height) | `T` | m | source height above ground | finite and at least 0 |
| [`receiver_height`](#receiver_height) | `T` | m | receiver height above ground | finite and at least 0 |
| [`distance`](#distance) | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| [`source_height`](#source_height) | `T` | m | source height above ground | finite and at least 0 |
| [`receiver_height`](#receiver_height) | `T` | m | receiver height above ground | finite and at least 0 |
| [`distance`](#distance) | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| [`wavenumber`](#wavenumber) | `T` | rad/m | phase change per metre of travel | finite and greater than 0 |
| [`reflection`](#reflection) | `Complex<T>` | no unit | complex reflected-wave coefficient | each part can be any finite value |
| [`source`](#source) | `[T; 2]` | m | source coordinates `[x, y]` | each coordinate finite |
| [`edge`](#edge) | `[T; 2]` | m | barrier edge coordinates `[x, y]` | each coordinate finite |
| [`receiver`](#receiver) | `[T; 2]` | m | listener coordinates `[x, y]` | each finite, with receiver x greater than source x |
| [`path_difference`](#path_difference) | `T` | m | signed extra path length | any finite value |
| [`wavelength`](#wavelength) | `T` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| [`path_difference`](#path_difference) | `T` | m | signed extra path length | any finite value |
| [`wavelength`](#wavelength) | `T` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| [`c2`](#c2) | `T` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| [`c3`](#c3) | `T` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| [`meteorological_factor`](#meteorological_factor) | `T` | no unit | caller-supplied weather factor | finite, greater than 0 and at most 1 |
| [`fresnel_number`](#fresnel_number) | `T` | no unit | extra path measure relative to the wavelength | finite and at least 0 |
| [`sound_speed`](#sound_speed) | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| [`gradient`](#gradient) | `T` | 1/s | change in sound speed per metre of height | any finite value |
| [`launch_angle`](#launch_angle) | `T` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| [`sound_speed`](#sound_speed) | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| [`gradient`](#gradient) | `T` | 1/s | change in sound speed per metre of height | any finite value |
| [`launch_angle`](#launch_angle) | `T` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| [`distance`](#distance) | `T` | m | horizontal distance from the launch point | finite and at least 0 |
| [`source_height`](#source_height) | `T` | m | source height above ground | finite and at least 0 |
| [`receiver_height`](#receiver_height) | `T` | m | receiver height above ground | finite and at least 0 |
| [`sound_speed`](#sound_speed) | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| [`gradient`](#gradient) | `T` | 1/s | change in sound speed per metre of height | any finite value |
| [`sound_power_level`](#sound_power_level) | `T` | dB re 1 pW | source sound power level | any finite value |
| [`directivity_correction`](#directivity_correction) | `T` | dB | level change in the receiver direction | any finite value |
| [`attenuations`](#attenuations) | `&[T]` | dB | list of level losses; each entry finite, including negative values | an empty list is valid |
| [`c0`](#c0) | `T` | dB | caller-supplied weather constant | finite and at least 0 |
| [`source_height`](#source_height) | `T` | m | source height above ground | finite and at least 0 |
| [`receiver_height`](#receiver_height) | `T` | m | receiver height above ground | finite and at least 0 |
| [`distance`](#distance) | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| [`band_levels`](#band_levels) | `&[T]` | dB | nonempty list of sound levels | each entry finite |
| [`a_corrections`](#a_corrections) | `&[T]` | dB | hearing corrections in matching band order | each entry finite and list length equal to `band_levels` |
| [`mean_height`](#mean_height) | `T` | m | mean sound path height above ground | finite and at least 0 |
| [`distance`](#distance) | `T` | m | distance from the source | finite and greater than 0 |
| [`re`](#re) | `T` | caller-chosen unit | real part | any value of type T, with no check |
| [`im`](#im) | `T` | same unit | imaginary part | any value of type T, with no check |
| [`v`](#v) | `f64` | none | any f64 value, including NaN and infinities | none |
| [`self`](#self) | `Self` | none | any value of T | none |
| [`self`](#self) | `Self` | input unit | any value; its unit is retained | none |
| [`self`](#self) | `Self` | input unit | any values in the same unit | none |
| [`other`](#other) | `Self` | input unit | any values in the same unit | none |
| [`self`](#self) | `Self` | input unit | any values in the same unit | none |
| [`other`](#other) | `Self` | input unit | any values in the same unit | none |
| [`self`](#self) | `Self` | none | any value; nonnegative values have real roots | none |
| [`self`](#self) | `Self` | input unit | any value, with no unit | none |
| [`self`](#self) | `Self` | input unit | any value, with no unit | none |
| [`self`](#self) | `Self` | input unit | any value, with no unit; positive values have finite real logarithms | none |
| [`self`](#self) | `Self` | input unit | any value, with no unit; finite values greater than -1 have finite real results | none |
| [`self`](#self) | `Self` | input unit | any value, with no unit; positive values have finite real logarithms | none |
| [`self`](#self) | `Self` | input unit | any value, with no unit | none |
| [`self`](#self) | `Self` | input unit | any values; use a base with no unit for a general real power | none |
| [`y`](#y) | `Self` | input unit | any values; use a base with no unit for a general real power | none |
| [`self`](#self) | `Self` | none | any value; finite angles have real results | none |
| [`self`](#self) | `Self` | none | any value; finite angles have real results | none |
| [`self`](#self) | `Self` | input unit | any value, with no unit | none |
| [`self`](#self) | `Self` | input unit | vertical coordinate; `other`: horizontal coordinate; any values in the same unit | none |
| [`self`](#self) | `Self` | input unit | any values in the same length unit | none |
| [`other`](#other) | `Self` | input unit | any values in the same length unit | none |
| [`self`](#self) | `Self` | input unit | any value, in any unit | none |
| [`self`](#self) | `Self` | input unit | any value, in any unit | none |

**Air absorption**

### `saturation_pressure_ratio`

- **In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

- **Call:**

```rust
pub fn saturation_pressure_ratio<T: Float>(temperature: T) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `temperature` | `T` | K | air temperature | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Saturation pressure divided by 101325 Pa, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::saturation_pressure_ratio;

println!("{:?}", saturation_pressure_ratio(293.15_f64));
```

Printed result:

```text
Ok(0.023060749597593348)
```

- **Method:** Uses the saturation pressure equation of ISO 9613-1.

### `molar_concentration_water_vapour`

- **In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

- **Call:**

```rust
pub fn molar_concentration_water_vapour<T: Float>(
    relative_humidity: T,
    temperature: T,
    pressure: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `relative_humidity` | `T` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `temperature` | `T` | K | air temperature | finite and greater than 0 |
| `pressure` | `T` | Pa | air pressure | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Water vapour molar concentration, in percent.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::molar_concentration_water_vapour;

println!("{:?}", molar_concentration_water_vapour(50.0_f64, 293.15, 101_325.0));
```

Printed result:

```text
Ok(1.1530374798796674)
```

- **Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### `relaxation_frequency_oxygen`

- **In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

- **Call:**

```rust
pub fn relaxation_frequency_oxygen<T: Float>(
    molar_concentration: T,
    pressure: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molar_concentration` | `T` | % | water molecule share | finite and at least 0 |
| `pressure` | `T` | Pa | air pressure | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Oxygen relaxation frequency, in Hz.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::relaxation_frequency_oxygen;

println!("{:?}", relaxation_frequency_oxygen(1.0_f64, 101_325.0));
```

Printed result:

```text
Ok(29648.730409777138)
```

- **Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### `relaxation_frequency_nitrogen`

- **In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

- **Call:**

```rust
pub fn relaxation_frequency_nitrogen<T: Float>(
    molar_concentration: T,
    temperature: T,
    pressure: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molar_concentration` | `T` | % | water molecule share | finite and at least 0 |
| `temperature` | `T` | K | air temperature | finite and greater than 0 |
| `pressure` | `T` | Pa | air pressure | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Nitrogen relaxation frequency, in Hz.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::relaxation_frequency_nitrogen;

println!("{:?}", relaxation_frequency_nitrogen(1.0_f64, 293.15, 101_325.0));
```

Printed result:

```text
Ok(289.0)
```

- **Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### `attenuation_coefficient`

- **In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

- **Call:**

```rust
pub fn attenuation_coefficient<T: Float>(
    frequency: T,
    temperature: T,
    relative_humidity: T,
    pressure: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | `T` | Hz | sound frequency | finite and greater than 0 |
| `temperature` | `T` | K | air temperature | finite and greater than 0 |
| `relative_humidity` | `T` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `pressure` | `T` | Pa | air pressure | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Air attenuation in dB/m; multiply by the path length in m to get loss in dB.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::attenuation_coefficient;

println!("{:?}", attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0));
```

Printed result:

```text
Ok(0.004664731873821476)
```

- **Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

**Spreading**

### `point_source_level`

- **In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

- **Call:**

```rust
pub fn point_source_level<T: Float>(
    sound_power_level: T,
    directivity_factor: T,
    distance: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | `T` | dB re 1 pW | source sound power level | any finite value |
| `directivity_factor` | `T` | no unit | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| `distance` | `T` | m | distance from the source | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Sound pressure level in dB re 20 micropascals.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::point_source_level;

println!("{:?}", point_source_level(100.0_f64, 1.0, 50.0));
```

Printed result:

```text
Ok(55.028501273058666)
```

- **Method:** Uses spherical spreading with the supplied directivity factor.

### `divergence_between`

- **In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

- **Call:**

```rust
pub fn divergence_between<T: Float>(
    reference_distance: T,
    distance: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `reference_distance` | `T` | m | starting source-to-receiver distance | finite and greater than 0 |
| `distance` | `T` | m | distance from the source | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Spreading loss in dB; negative when the new distance is smaller.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::divergence_between;

println!("{:?}", divergence_between(10.0_f64, 100.0));
```

Printed result:

```text
Ok(20.0)
```

- **Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### `line_source_level`

- **In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

- **Call:**

```rust
pub fn line_source_level<T: Float>(sound_power_level: T, distance: T) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | `T` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `T` | m | perpendicular distance to the line | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Sound pressure level in dB re 20 micropascals.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::line_source_level;

println!("{:?}", line_source_level(90.0_f64, 25.0));
```

Printed result:

```text
Ok(70.0)
```

- **Method:** Adds the sound energy of an infinite line of independent point sources.

### `finite_line_source_level`

- **In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

- **Call:**

```rust
pub fn finite_line_source_level<T: Float>(
    sound_power_level: T,
    distance: T,
    start: T,
    end: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | `T` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `T` | m | perpendicular distance to the line | finite and greater than 0 |
| `start` | `T` | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| `end` | `T` | m | second endpoint in the same coordinates | finite and greater than `start` |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Sound pressure level in dB re 20 micropascals.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::finite_line_source_level;

println!("{:?}", finite_line_source_level(90.0_f64, 25.0, -50.0, 50.0));
```

Printed result:

```text
Ok(68.48086084389936)
```

- **Method:** Adds the sound energy over the segment using a stable angle difference.

**Ground reflection**

### `delany_bazley_impedance`

- **In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

- **Call:**

```rust
pub fn delany_bazley_impedance<T: Float>(
    frequency: T,
    flow_resistivity: T,
) -> Result<Complex<T>, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | `T` | Hz | sound frequency | finite and greater than 0 |
| `flow_resistivity` | `T` | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |

- **Result:** Returns `Result<Complex<T>, Error>`, where `T` is `f32` or `f64`. Complex normalized ground impedance, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::delany_bazley_impedance;

println!("{:?}", delany_bazley_impedance(1000.0_f64, 20_000.0));
```

Printed result:

```text
Ok(Complex { re: 1.482901267442605, im: -0.6843824406559281 })
```

- **Method:** Uses the one-parameter Delany-Bazley ground model.

### `plane_wave_reflection_coefficient`

- **In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

- **Call:**

```rust
pub fn plane_wave_reflection_coefficient<T: Float>(
    impedance: Complex<T>,
    cos_angle: T,
) -> Result<Complex<T>, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `impedance` | `Complex<T>` | no unit | complex normalized surface impedance | finite real part at least 0 and any finite imaginary part |
| `cos_angle` | `T` | no unit | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |

- **Result:** Returns `Result<Complex<T>, Error>`, where `T` is `f32` or `f64`. Complex reflection coefficient, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::{Complex, plane_wave_reflection_coefficient};

println!("{:?}", plane_wave_reflection_coefficient(Complex::new(5.0_f64, -4.0), 0.5));
```

Printed result:

```text
Ok(Complex { re: 0.5692307692307693, im: -0.24615384615384617 })
```

- **Method:** Uses the plane-wave impedance relation with stable complex division.

**Ground paths**

### `path_length_difference`

- **In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

- **Call:**

```rust
pub fn path_length_difference<T: Float>(
    source_height: T,
    receiver_height: T,
    distance: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | `T` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `T` | m | receiver height above ground | finite and at least 0 |
| `distance` | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::path_length_difference;

println!("{:?}", path_length_difference(2.0_f64, 1.5, 100.0));
```

Printed result:

```text
Ok(0.059981261480273655)
```

- **Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### `specular_cos_angle`

- **In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

- **Call:**

```rust
pub fn specular_cos_angle<T: Float>(
    source_height: T,
    receiver_height: T,
    distance: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | `T` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `T` | m | receiver height above ground | finite and at least 0 |
| `distance` | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::specular_cos_angle;

println!("{:?}", specular_cos_angle(2.0_f64, 1.5, 100.0));
```

Printed result:

```text
Ok(0.034978582175618625)
```

- **Method:** Uses the source and receiver heights and the reflected path length.

### `two_ray_excess_attenuation`

- **In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

- **Call:**

```rust
pub fn two_ray_excess_attenuation<T: Float>(
    source_height: T,
    receiver_height: T,
    distance: T,
    wavenumber: T,
    reflection: Complex<T>,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | `T` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `T` | m | receiver height above ground | finite and at least 0 |
| `distance` | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `wavenumber` | `T` | rad/m | phase change per metre of travel | finite and greater than 0 |
| `reflection` | `Complex<T>` | no unit | complex reflected-wave coefficient | each part can be any finite value |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, the waves cancel exactly, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::{Complex, two_ray_excess_attenuation};

println!("{:?}", two_ray_excess_attenuation(2.0_f64, 1.5, 100.0, 18.4, Complex::new(0.8, -0.1)));
```

Printed result:

```text
Ok(-3.4061483895177194)
```

- **Method:** Adds the direct and reflected complex waves using a stable path difference.

**Barriers**

### `barrier_path_difference`

- **In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

- **Call:**

```rust
pub fn barrier_path_difference<T: Float>(
    source: [T; 2],
    edge: [T; 2],
    receiver: [T; 2],
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source` | `[T; 2]` | m | source coordinates `[x, y]` | each coordinate finite |
| `edge` | `[T; 2]` | m | barrier edge coordinates `[x, y]` | each coordinate finite |
| `receiver` | `[T; 2]` | m | listener coordinates `[x, y]` | each finite, with receiver x greater than source x |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::barrier_path_difference;

println!("{:?}", barrier_path_difference([0.0_f64, 1.0], [10.0, 4.0], [30.0, 1.5]));
```

Printed result:

```text
Ok(0.5917845023019287)
```

- **Method:** Uses cross products to avoid loss of precision near the direct line.

### `fresnel_number`

- **In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

- **Call:**

```rust
pub fn fresnel_number<T: Float>(path_difference: T, wavelength: T) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `path_difference` | `T` | m | signed extra path length | any finite value |
| `wavelength` | `T` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Signed Fresnel number, with no unit; negative values are retained.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::fresnel_number;

println!("{:?}", fresnel_number(0.5_f64, 0.34));
```

Printed result:

```text
Ok(2.941176470588235)
```

- **Method:** Scales the path difference by the wavelength.

### `barrier_attenuation`

- **In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

- **Call:**

```rust
pub fn barrier_attenuation<T: Float>(
    path_difference: T,
    wavelength: T,
    c2: T,
    c3: T,
    meteorological_factor: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `path_difference` | `T` | m | signed extra path length | any finite value |
| `wavelength` | `T` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `c2` | `T` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `c3` | `T` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `meteorological_factor` | `T` | no unit | caller-supplied weather factor | finite, greater than 0 and at most 1 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Barrier attenuation in dB; no upper limit is applied.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, the logarithm input is not positive, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::barrier_attenuation;

println!("{:?}", barrier_attenuation(0.5_f64, 0.34, 20.0, 3.0, 1.0));
```

Printed result:

```text
Ok(19.601628764353308)
```

- **Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### `kurze_anderson_attenuation`

- **In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

- **Call:**

```rust
pub fn kurze_anderson_attenuation<T: Float>(fresnel_number: T) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `fresnel_number` | `T` | no unit | extra path measure relative to the wavelength | finite and at least 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Barrier attenuation in dB; the value at zero is 5 dB.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::kurze_anderson_attenuation;

println!("{:?}", kurze_anderson_attenuation(2.0_f64));
```

Printed result:

```text
Ok(16.006578911417556)
```

- **Method:** Uses the Kurze-Anderson approximation with a separate zero case.

**Bent sound paths**

### `ray_radius_of_curvature`

- **In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

- **Call:**

```rust
pub fn ray_radius_of_curvature<T: Float>(
    sound_speed: T,
    gradient: T,
    launch_angle: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_speed` | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `T` | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | `T` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Ray radius in m.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, the gradient is zero, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::ray_radius_of_curvature;

println!("{:?}", ray_radius_of_curvature(340.0_f64, -0.1, 0.0));
```

Printed result:

```text
Ok(3400.0)
```

- **Method:** Uses the circular ray relation for a linear sound speed profile.

### `ray_height`

- **In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

- **Call:**

```rust
pub fn ray_height<T: Float>(
    sound_speed: T,
    gradient: T,
    launch_angle: T,
    distance: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_speed` | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `T` | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | `T` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `distance` | `T` | m | horizontal distance from the launch point | finite and at least 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Ray height relative to the launch point in m; it can be negative.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::ray_height;

println!("{:?}", ray_height(340.0_f64, -0.1, 0.05, 100.0));
```

Printed result:

```text
Ok(6.480935915545262)
```

- **Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### `shadow_zone_distance`

- **In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

- **Call:**

```rust
pub fn shadow_zone_distance<T: Float>(
    source_height: T,
    receiver_height: T,
    sound_speed: T,
    gradient: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | `T` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `T` | m | receiver height above ground | finite and at least 0 |
| `sound_speed` | `T` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `T` | 1/s | change in sound speed per metre of height | any finite value |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Start distance of the shadow zone in m.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::shadow_zone_distance;

println!("{:?}", shadow_zone_distance(2.0_f64, 1.5, 340.0, -0.1));
```

Printed result:

```text
Ok(217.5857963865899)
```

- **Method:** Uses the limiting circular rays for a linear sound speed profile.

**Combined sound levels**

### `receiver_level`

- **In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

- **Call:**

```rust
pub fn receiver_level<T: Float>(
    sound_power_level: T,
    directivity_correction: T,
    attenuations: &[T],
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | `T` | dB re 1 pW | source sound power level | any finite value |
| `directivity_correction` | `T` | dB | level change in the receiver direction | any finite value |
| `attenuations` | `&[T]` | dB | list of level losses; each entry finite, including negative values | an empty list is valid |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::receiver_level;

println!("{:?}", receiver_level(100.0_f64, 3.0, &[30.0, 2.0, 4.0]));
```

Printed result:

```text
Ok(67.0)
```

- **Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### `meteorological_correction`

- **In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

- **Call:**

```rust
pub fn meteorological_correction<T: Float>(
    c0: T,
    source_height: T,
    receiver_height: T,
    distance: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `c0` | `T` | dB | caller-supplied weather constant | finite and at least 0 |
| `source_height` | `T` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `T` | m | receiver height above ground | finite and at least 0 |
| `distance` | `T` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Weather correction in dB.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::meteorological_correction;

println!("{:?}", meteorological_correction(2.0_f64, 2.0, 1.5, 200.0));
```

Printed result:

```text
Ok(1.65)
```

- **Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### `a_weighted_level`

- **In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

- **Call:**

```rust
pub fn a_weighted_level<T: Float>(
    band_levels: &[T],
    a_corrections: &[T],
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `band_levels` | `&[T]` | dB | nonempty list of sound levels | each entry finite |
| `a_corrections` | `&[T]` | dB | hearing corrections in matching band order | each entry finite and list length equal to `band_levels` |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Combined A-weighted level in dB, with the same reference as the band levels.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::a_weighted_level;

println!("{:?}", a_weighted_level(&[70.0_f64, 65.0], &[-16.1, -8.6]));
```

Printed result:

```text
Ok(58.3377592035625)
```

- **Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### `ground_attenuation_alternative`

- **In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

- **Call:**

```rust
pub fn ground_attenuation_alternative<T: Float>(
    mean_height: T,
    distance: T,
) -> Result<T, Error>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mean_height` | `T` | m | mean sound path height above ground | finite and at least 0 |
| `distance` | `T` | m | distance from the source | finite and greater than 0 |

- **Result:** Returns `Result<T, Error>`, where `T` is `f32` or `f64`. Ground attenuation in dB, at least 0.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: An input breaks a limit above, or the result is not finite. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::ground_attenuation_alternative;

println!("{:?}", ground_attenuation_alternative(1.5_f64, 200.0));
```

Printed result:

```text
Ok(4.5225)
```

- **Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

**Complex numbers**

The `Complex` type holds a number with a real part and an imaginary part. Its fields `re` and `im` are public. The two ground functions give and take it.

### `new`

- **In plain words:** Stores the two parts of a complex number together. Use Complex::new when you supply a ground impedance or reflection coefficient.

- **Call:**

```rust
pub const fn new(re: T, im: T) -> Complex<T>
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `re` | `T` | caller-chosen unit | real part | any value of type T, with no check |
| `im` | `T` | same unit | imaginary part | any value of type T, with no check |

- **Result:** Returns `Complex<T>`, where `T` is `f32` or `f64`. A `Complex<T>` with public `re` and `im` fields.
- **Errors:** This function gives no `Error`. It does not return an error or check the parts; the sound function that receives them checks its own limits.
- **Example:**

```rust
use ricemath_outdoor_sound::Complex;

println!("{:?}", Complex::new(0.5_f64, -0.2));
```

Printed result:

```text
Complex { re: 0.5, im: -0.2 }
```

- **Method:** Stores both parts without calculation.

**Numeric methods**

The public `Float` trait supplies the methods below for `f32` and `f64`. Call them through the trait to use the same math path as the sound functions. They return numbers or booleans directly and never return `Error`. A domain error gives NaN (not a number), and an overflow gives infinity. Unless a section says otherwise, inputs and results have no unit.

### `from_f64`

- **In plain words:** Converts a double precision number to the chosen number type. Use it to supply a constant in code that supports either precision.

- **Call:**

```rust
fn from_f64(v: f64) -> Self {
        v
    }
    #[inline]
    fn to_f64(self) -> f64 {
        self
    }
}

#[cfg(test)]
mod tests {
    use super::Float;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `v` | `f64` | none | any f64 value, including NaN and infinities | none |

- **Result:** Returns `Self {
        v
    }
    #[inline]
    fn to_f64(self) -> f64 {
        self
    }
}

#[cfg(test)]
mod tests {
    use super::Float`. Nearest representable value in T; conversion to f32 can round or become infinite.
- **Errors:** This function gives no `Error`. No error is returned.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", <f32 as Float>::from_f64(0.1));
```

Printed result:

```text
0.1
```

- **Method:** Uses a Rust numeric conversion.

### `to_f64`

- **In plain words:** Converts a number to double precision. Use it when a caller needs an f64 value.

- **Call:**

```rust
fn to_f64(self) -> f64;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | none | any value of T | none |

- **Result:** Returns `f64`. The value as f64; finite f32 values convert exactly.
- **Errors:** This function gives no `Error`. No error is returned.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::to_f64(0.1_f32));
```

Printed result:

```text
0.10000000149011612
```

- **Method:** Uses a Rust numeric conversion.

### `abs`

- **In plain words:** Gives the size of a number without its sign. Use it to compare the size of a difference.

- **Call:**

```rust
fn abs(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value; its unit is retained | none |

- **Result:** Returns `Self`. Absolute value in the input unit; NaN remains NaN.
- **Errors:** This function gives no `Error`. No error is returned.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::abs(-2.5_f64));
```

Printed result:

```text
2.5
```

- **Method:** Clears the sign through the float implementation.

### `min`

- **In plain words:** Chooses the smaller of two numbers. Use it to apply an upper bound.

- **Call:**

```rust
fn min(self, other: Self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any values in the same unit | none |
| `other` | `Self` | input unit | any values in the same unit | none |

- **Result:** Returns `Self`. Smaller value in the input unit; returns `other` when `self` is NaN.
- **Errors:** This function gives no `Error`. No error is returned.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::min(2.0_f64, 3.0));
```

Printed result:

```text
2.0
```

- **Method:** Uses an ordered comparison.

### `max`

- **In plain words:** Chooses the larger of two numbers. Use it to apply a lower bound.

- **Call:**

```rust
fn max(self, other: Self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any values in the same unit | none |
| `other` | `Self` | input unit | any values in the same unit | none |

- **Result:** Returns `Self`. Larger value in the input unit; returns `other` when `self` is NaN.
- **Errors:** This function gives no `Error`. No error is returned.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::max(2.0_f64, 3.0));
```

Printed result:

```text
3.0
```

- **Method:** Uses an ordered comparison.

### `sqrt`

- **In plain words:** Gives the number whose square matches the input. Use it to recover a length from a squared length.

- **Call:**

```rust
fn sqrt(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | none | any value; nonnegative values have real roots | none |

- **Result:** Returns `Self`. Square root; its unit is the square root of the input unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Negative inputs give NaN; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::sqrt(2.0_f64));
```

Printed result:

```text
1.4142135623730951
```

- **Method:** Calls libm square root.

### `exp`

- **In plain words:** Gives the natural exponential of a number. Use it when a change follows a steady growth or decay rate.

- **Call:**

```rust
fn exp(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, with no unit | none |

- **Result:** Returns `Self`. Natural exponential, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Overflow gives infinity; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::exp(1.0_f64));
```

Printed result:

```text
2.7182818284590455
```

- **Method:** Calls libm exponential.

### `exp_m1`

- **In plain words:** Gives the change from one in a natural exponential. Use it to keep small changes accurate.

- **Call:**

```rust
fn exp_m1(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, with no unit | none |

- **Result:** Returns `Self`. Natural exponential minus one, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Overflow gives infinity; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::exp_m1(1.0e-10_f64));
```

Printed result:

```text
1.00000000005e-10
```

- **Method:** Calls the libm exponential-minus-one function.

### `ln`

- **In plain words:** Gives the natural logarithm of a number. Use it to work with ratios on a logarithmic scale.

- **Call:**

```rust
fn ln(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, with no unit; positive values have finite real logarithms | none |

- **Result:** Returns `Self`. Natural logarithm, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Zero gives negative infinity and negative values give NaN; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::ln(10.0_f64));
```

Printed result:

```text
2.302585092994046
```

- **Method:** Calls libm natural logarithm.

### `ln_1p`

- **In plain words:** Gives the natural logarithm of one plus a number. Use it to keep a small change from one accurate.

- **Call:**

```rust
fn ln_1p(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, with no unit; finite values greater than -1 have finite real results | none |

- **Result:** Returns `Self`. Natural logarithm of one plus the input, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Minus one gives negative infinity and values below -1 give NaN; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::ln_1p(1.0e-10_f64));
```

Printed result:

```text
9.999999999500001e-11
```

- **Method:** Calls the libm logarithm-of-one-plus function.

### `log10`

- **In plain words:** Gives the power of ten that matches a number. Use it to convert a positive ratio to a sound level.

- **Call:**

```rust
fn log10(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, with no unit; positive values have finite real logarithms | none |

- **Result:** Returns `Self`. Base-ten logarithm, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Zero gives negative infinity and negative values give NaN; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::log10(1000.0_f64));
```

Printed result:

```text
3.0
```

- **Method:** Calls libm base-ten logarithm.

### `exp10`

- **In plain words:** Raises ten to the input power. Use it to convert a logarithmic value back to a ratio.

- **Call:**

```rust
fn exp10(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, with no unit | none |

- **Result:** Returns `Self`. Power of ten, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Overflow gives infinity; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::exp10(2.0_f64));
```

Printed result:

```text
100.0
```

- **Method:** Calls libm base-ten exponential.

### `powf`

- **In plain words:** Raises a number to a chosen power. Use it for a model that needs a power that is not a whole number.

- **Call:**

```rust
fn powf(self, y: Self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any values; use a base with no unit for a general real power | none |
| `y` | `Self` | input unit | any values; use a base with no unit for a general real power | none |

- **Result:** Returns `Self`. The base `self` raised to `y`.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Some negative-base powers give NaN and overflow can give infinity; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::powf(2.0_f64, 0.5));
```

Printed result:

```text
1.4142135623730951
```

- **Method:** Calls libm real power.

### `sin`

- **In plain words:** Gives the sine of an angle. Use it to find the vertical part of a direction.

- **Call:**

```rust
fn sin(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | none | any value; finite angles have real results | none |

- **Result:** Returns `Self`. Sine, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Infinite angles give NaN; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::sin(0.5_f64));
```

Printed result:

```text
0.479425538604203
```

- **Method:** Calls libm sine.

### `cos`

- **In plain words:** Gives the cosine of an angle. Use it to find the horizontal part of a direction.

- **Call:**

```rust
fn cos(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | none | any value; finite angles have real results | none |

- **Result:** Returns `Self`. Cosine, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: Infinite angles give NaN; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::cos(0.5_f64));
```

Printed result:

```text
0.8775825618903728
```

- **Method:** Calls libm cosine.

### `tanh`

- **In plain words:** Gives the hyperbolic tangent of a number. Use it in the barrier approximation.

- **Call:**

```rust
fn tanh(self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, with no unit | none |

- **Result:** Returns `Self`. Hyperbolic tangent, with no unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: NaN propagates; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::tanh(0.5_f64));
```

Printed result:

```text
0.46211715726000974
```

- **Method:** Calls libm hyperbolic tangent.

### `atan2`

- **In plain words:** Gives the direction angle of a point from its two coordinates. Use it to preserve the correct quadrant.

- **Call:**

```rust
fn atan2(self, other: Self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | vertical coordinate; `other`: horizontal coordinate; any values in the same unit | none |

- **Result:** Returns `Self`. Angle in rad, from -pi to pi inclusive.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: NaN inputs give NaN; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::atan2(1.0_f64, 1.0));
```

Printed result:

```text
0.7853981633974483
```

- **Method:** Calls libm two-coordinate inverse tangent.

### `hypot`

- **In plain words:** Gives the straight distance from two perpendicular distances. Use it without first squaring very large or small numbers.

- **Call:**

```rust
fn hypot(self, other: Self) -> Self;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any values in the same length unit | none |
| `other` | `Self` | input unit | any values in the same length unit | none |

- **Result:** Returns `Self`. Distance in the input unit.
- **Errors:** This function gives `Error::InvalidInput` (it names the argument) or `Error::NoValue`. Cause: A result too large gives infinity; no error is returned. To correct it, change the input that the error names, or use inputs that give a finite result.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::hypot(3.0_f64, 4.0));
```

Printed result:

```text
5.0
```

- **Method:** Calls libm hypotenuse.

### `is_nan`

- **In plain words:** Tells you whether a number is marked as not a number. Use it to detect an invalid numerical result.

- **Call:**

```rust
fn is_nan(self) -> bool;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, in any unit | none |

- **Result:** Returns `bool`. Boolean: true for NaN, false otherwise.
- **Errors:** This function gives no `Error`. It does not fail.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::is_nan(f64::NAN));
```

Printed result:

```text
true
```

- **Method:** Tests the floating-point NaN property.

### `is_finite`

- **In plain words:** Tells you whether a number is finite. Use it before accepting a calculated value.

- **Call:**

```rust
fn is_finite(self) -> bool;
```

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `self` | `Self` | input unit | any value, in any unit | none |

- **Result:** Returns `bool`. Boolean: false for NaN or either infinity, true otherwise.
- **Errors:** This function gives no `Error`. It does not fail.
- **Example:**

```rust
use ricemath_outdoor_sound::Float;

println!("{:?}", Float::is_finite(1.0_f64));
```

Printed result:

```text
true
```

- **Method:** Tests the floating-point finite property.

## Errors

Each function that can fail returns `Result<T, Error>`. `Error` has two cases:

- `Error::InvalidInput { name, reason }`: an input is NaN (not a number), infinite or outside its range. `name` is the argument. `reason` tells what is wrong. The function names the first bad input, in argument order. Change that input.
- `Error::NoValue { reason }`: the inputs are valid, but the result has no finite value. An example is a ray that does not reach the distance. Another is a sound speed that rises with height when you ask for a shadow zone. Use other inputs.

`Error` is `Clone`, `Copy`, `Debug`, `PartialEq` and `Eq`. The numeric methods and `Complex::new` give no error.

## Number types

- Every sound function is generic over the trait `Float`. Use `f32` or `f64`. The `Float` trait is public. Its methods are in the Functions section.
- `Complex<T>` has two public fields, `re` and `im`. Make one with `Complex::new(re, im)`.
- The wave convention advances phase with time and decreases phase along a travelling wave. A passive ground impedance has a negative imaginary part.
- The spreading functions assume an air impedance of 400 pascal seconds per metre.
- Lengths are in metres unless a section says otherwise.

## Accuracy

The crate was checked in three ways:

- Against an mpmath calculation at 60 digits. Two independent calculations had to agree.
- Against the Python package acoustics and numpy in double precision.
- By properties, for example symmetry and limits.

Each function has its own tolerance, measured for the method that it uses.
The largest error is 1.228 `eps * scale` for `f64` (`attenuation_coefficient`) and 1.473 for `f32` (`kurze_anderson_attenuation`). The limit is 16 for every function. Here `eps` is the size of one step of the number type, and `scale` is the size of the result.
The textbook forms fail where they overflow or cancel. Examples are a two-ray path difference at long range, a barrier edge near the line of sight, a far line segment, a nearly straight ray, and a frequency whose square overflows `f32`. This crate uses forms that stay stable there.
These checks test the code against the equations. They do not test the equations against measurements.
The results do not replace the judgement of a qualified engineer.

## Sources

- The crate implements equations only. It copies no text, table or figure of a standard.
- You supply each table value from the standard. Examples are the coefficients of the barrier equation, the meteorological constant `C0` and the band corrections.
- Methods: ISO 9613-1 for air absorption, ISO 9613-2 for the combination, barrier, weather and ground equations, Delany and Bazley (1970) for porous ground, Kurze and Anderson (1971) and Maekawa (1968) for barriers.
- The authors did not read the text of these standards and papers. The equations were not checked against the standard text.
- The crate copies no code. It was written from the mathematics.

See [PROVENANCE.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/PROVENANCE.md) for the sources and what was read.

## Release notes

Newest first. See the full [CHANGELOG.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/CHANGELOG.md).

**Rust 0.1.1 — 2026-12-08**

- This update keeps the 25-function API of Rust 0.1.0.
  The function groups and use limits below also apply to this release.

**Rust 0.1.0 — 2026-12-08**

The first release gives 25 functions for outdoor sound calculations.
Each function accepts single precision (`f32`) or double precision (`f64`).
You can call each function directly from the crate root.

- Air absorption: calculate water vapour concentration, gas relaxation frequencies,
  and sound loss per metre with the ISO 9613-1 equations.
- Spreading: estimate sound levels from a small source, a long line, or a line with two ends.
- Ground reflection: estimate porous ground impedance and the reflected wave.
- Ground paths: compare direct and reflected paths and calculate their combined sound loss.
- Barriers: calculate the extra path over an edge and estimate the sound reduction.
- Bent paths: calculate sound paths when sound speed changes steadily with height.
- Combined levels: combine losses at a receiver, apply weather corrections,
  combine frequency bands with A weighting, and estimate ground loss.

The library works without the Rust standard library when you turn off the default `std` feature.
It allocates no memory and uses no unsafe code.
Math functions use `libm` for consistent results across platforms.
The shared `Float` trait supports both number types.
`Complex` holds wave size and timing data.
`Error` reports an invalid input or a result with no finite value.

The licence is MIT.
The library supplies equations, without text or tables from standards.
You supply table coefficients, band corrections, and application limits.
The ISO 9613-1 and ISO 9613-2 equations have not been checked against the standard text.
Use engineering judgement to check that a model suits your case.


## C library

The C library exposes 25 sound operations as 50 numeric functions in double and single precision, plus three query functions.
It is not published; see [docs/c-api.md](docs/c-api.md) for build and link commands, status codes and a checked example.

## JavaScript and WebAssembly

A WebAssembly module and a JavaScript wrapper expose the same 25 operations in double and single precision.
They are not published; see [docs/wasm.md](docs/wasm.md) for the build command, use from Node and a checked example.

The licence is MIT. See [LICENSE-MIT](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

## Help

Report a problem at [the issue tracker](https://github.com/ricemath/ricemath-outdoor-sound/issues).

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
