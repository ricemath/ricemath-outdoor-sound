# @ricemath/outdoor-sound

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This package estimates how much sound reaches a place outdoors. It calculates how sound changes as it crosses air, passes over ground, or meets a wall, with 25 functions in double and single precision. A WebAssembly module (a small compiled program that Node and browsers can run) does the calculation. Every number comes from the packaged `.wasm` file. You write JavaScript or TypeScript and need no knowledge of Rust.

## Install

Run this command in your project:

```sh
npm install @ricemath/outdoor-sound
```

- Use Node 22 or later.
- The package is an ES module only (a file with `import` lines). Use the file type `.mjs`, or set `"type": "module"` in your `package.json`.
- The package has no dependency.
- TypeScript users get the types from the package. No other type package is needed.

The npm page of the package is https://www.npmjs.com/package/@ricemath/outdoor-sound.

## Example (Node)

This program runs in Node. Call `load()` with no argument. It loads the `.wasm` file that comes with the package. Each `// prints:` comment gives the output of the line before it.

```js
import { load } from '@ricemath/outdoor-sound';

const { f64 } = await load();
console.log(f64.pointSourceLevel(100, 1, 50).toFixed(2)); // prints: 55.03
console.log(f64.molarConcentrationWaterVapour(50, 293.15, 101325).toFixed(2)); // prints: 1.15
console.log(f64.kurzeAndersonAttenuation(1.5).toFixed(2)); // prints: 14.78
```

## Example (browser)

`load()` with no argument finds the file `outdoor-sound.wasm` next to `outdoor-sound.js`. It uses the address of the wrapper module, and it fetches the file over `http` or `https`:

```js
import { load } from '@ricemath/outdoor-sound';

const { f64 } = await load();
document.body.textContent = `level: ${f64.pointSourceLevel(100, 1, 50).toFixed(2)} dB`;
```

A bundler can move the `.wasm` file. Then give `load` the bytes of the file (an `ArrayBuffer` or a typed array), or a `WebAssembly.Module`:

```js
import { load } from '@ricemath/outdoor-sound';

const bytes = await (await fetch('/assets/outdoor-sound.wasm')).arrayBuffer();
const { f64 } = await load(bytes);
```

```js
import { load } from '@ricemath/outdoor-sound';

const module = await WebAssembly.compileStreaming(fetch('/assets/outdoor-sound.wasm'));
const { f64 } = await load(module);
```

## Quick start

To build the module yourself from the source repository, use the folder `wasm/js/`:

```sh
rustup target add wasm32-unknown-unknown
cargo build --release --target wasm32-unknown-unknown -p ricemath-outdoor-sound-wasm
```

The build makes the file `target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm`.

This program runs in Node and gets three results. Run it from the root of the source repository. Units are SI: hertz, kelvin, pascal, metre, metre per second and radian.
Relative humidity is in percent. Levels and attenuations are in decibels (dB).

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));

// 50 percent relative humidity, 20 degrees C, 1 atm.
const h = f64.molarConcentrationWaterVapour(50, 293.15, 101325);
console.log(`water vapour: ${h.toFixed(2)}`);

// A point source of 100 dB at 50 m.
console.log(`level: ${f64.pointSourceLevel(100, 1, 50).toFixed(2)} dB`);

// Source, barrier edge and receiver as { x, y } in metres; wavelength 0.343 m.
const path = f64.barrierPathDifference({ x: 0, y: 1 }, { x: 20, y: 4 }, { x: 50, y: 1.5 });
const number = f64.fresnelNumber(path, 0.343);
console.log(`barrier: ${f64.kurzeAndersonAttenuation(number).toFixed(2)} dB`);
```

```text
water vapour: 1.15
level: 55.03 dB
barrier: 15.78 dB
```

This program shows an error. Humidity of 150 percent is not possible, so the call throws an `OutdoorSoundError`.

```js
import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));

try {
  // The humidity 150 percent is not possible.
  f64.molarConcentrationWaterVapour(150, 293.15, 101325);
} catch (error) {
  if (!(error instanceof OutdoorSoundError)) throw error;
  console.log('code:', error.code);
  console.log('input:', error.input);
  console.log('reason:', error.reason);
}
```

```text
code: invalid_input
input: relative_humidity
reason: must be in the stated closed range
```

This short page script does the same in a browser. Serve the `.wasm` file and the wrapper files from your web server. Browsers load ES modules only over `http` or `https`, not from a `file` address.

```js
import { load } from './wasm/js/outdoor-sound.js';

const response = await fetch('./ricemath_outdoor_sound_wasm.wasm');
const { f64 } = await load(await response.arrayBuffer());
document.body.textContent = `level: ${f64.pointSourceLevel(100, 1, 50).toFixed(2)} dB`;
```

In TypeScript, the same code works. The types come from `wasm/js/outdoor-sound.d.ts`.

## Functions

The call `load` gives you an object with two members. `f64` uses double precision and `f32` uses single precision. The two members take the same arguments. The library gives equations only. You supply each value that a standard gives in a table, for example the band corrections.

| Function | Group |
| --- | --- |
| [`saturationPressureRatio`](#saturationpressureratio) | Air absorption |
| [`molarConcentrationWaterVapour`](#molarconcentrationwatervapour) | Air absorption |
| [`relaxationFrequencyOxygen`](#relaxationfrequencyoxygen) | Air absorption |
| [`relaxationFrequencyNitrogen`](#relaxationfrequencynitrogen) | Air absorption |
| [`attenuationCoefficient`](#attenuationcoefficient) | Air absorption |
| [`pointSourceLevel`](#pointsourcelevel) | Spreading |
| [`divergenceBetween`](#divergencebetween) | Spreading |
| [`lineSourceLevel`](#linesourcelevel) | Spreading |
| [`finiteLineSourceLevel`](#finitelinesourcelevel) | Spreading |
| [`delanyBazleyImpedance`](#delanybazleyimpedance) | Ground reflection |
| [`planeWaveReflectionCoefficient`](#planewavereflectioncoefficient) | Ground reflection |
| [`pathLengthDifference`](#pathlengthdifference) | Ground paths |
| [`specularCosAngle`](#specularcosangle) | Ground paths |
| [`twoRayExcessAttenuation`](#tworayexcessattenuation) | Ground paths |
| [`barrierPathDifference`](#barrierpathdifference) | Barriers |
| [`fresnelNumber`](#fresnelnumber) | Barriers |
| [`barrierAttenuation`](#barrierattenuation) | Barriers |
| [`kurzeAndersonAttenuation`](#kurzeandersonattenuation) | Barriers |
| [`rayRadiusOfCurvature`](#rayradiusofcurvature) | Bent sound paths |
| [`rayHeight`](#rayheight) | Bent sound paths |
| [`shadowZoneDistance`](#shadowzonedistance) | Bent sound paths |
| [`receiverLevel`](#receiverlevel) | Combined sound levels |
| [`meteorologicalCorrection`](#meteorologicalcorrection) | Combined sound levels |
| [`aWeightedLevel`](#aweightedlevel) | Combined sound levels |
| [`groundAttenuationAlternative`](#groundattenuationalternative) | Combined sound levels |

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

The line above lists helper functions of the Rust number trait. JavaScript has its own numbers and the `Math` object, so the wrapper does not repeat them.

### `saturationPressureRatio`

- **In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

- **Call:** `f64.saturationPressureRatio(temperature: number): number`. The single precision form is `f32.saturationPressureRatio`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `temperature` | `number` | K | air temperature | finite and greater than 0 |

- **Result:** `number`. Saturation pressure divided by 101325 Pa, with no unit.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
try {
  f64.saturationPressureRatio(293.15);
} catch (error) {
  if (!(error instanceof OutdoorSoundError)) throw error;
  console.log(error.reason);
}
```

```text
withdrawn: no clear free source, see docs/WITHDRAWN.md
```

- **Method:** Uses the saturation pressure equation of ISO 9613-1.

### `molarConcentrationWaterVapour`

- **In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

- **Call:** `f64.molarConcentrationWaterVapour(relativeHumidity: number, temperature: number, pressure: number): number`. The single precision form is `f32.molarConcentrationWaterVapour`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `relativeHumidity` | `number` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `temperature` | `number` | K | air temperature | finite and greater than 0 |
| `pressure` | `number` | Pa | air pressure | finite and greater than 0 |

- **Result:** `number`. Water vapour molar concentration, in percent.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.molarConcentrationWaterVapour(50, 293.15, 101325);
console.log(value.toFixed(4));
```

```text
1.1530
```

- **Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### `relaxationFrequencyOxygen`

- **In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

- **Call:** `f64.relaxationFrequencyOxygen(molarConcentration: number, pressure: number): number`. The single precision form is `f32.relaxationFrequencyOxygen`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molarConcentration` | `number` | % | water molecule share | finite and at least 0 |
| `pressure` | `number` | Pa | air pressure | finite and greater than 0 |

- **Result:** `number`. Oxygen relaxation frequency, in Hz.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
try {
  f64.relaxationFrequencyOxygen(1, 101325);
} catch (error) {
  if (!(error instanceof OutdoorSoundError)) throw error;
  console.log(error.reason);
}
```

```text
withdrawn: no clear free source, see docs/WITHDRAWN.md
```

- **Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### `relaxationFrequencyNitrogen`

- **In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

- **Call:** `f64.relaxationFrequencyNitrogen(molarConcentration: number, temperature: number, pressure: number): number`. The single precision form is `f32.relaxationFrequencyNitrogen`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molarConcentration` | `number` | % | water molecule share | finite and at least 0 |
| `temperature` | `number` | K | air temperature | finite and greater than 0 |
| `pressure` | `number` | Pa | air pressure | finite and greater than 0 |

- **Result:** `number`. Nitrogen relaxation frequency, in Hz.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
try {
  f64.relaxationFrequencyNitrogen(1, 293.15, 101325);
} catch (error) {
  if (!(error instanceof OutdoorSoundError)) throw error;
  console.log(error.reason);
}
```

```text
withdrawn: no clear free source, see docs/WITHDRAWN.md
```

- **Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### `attenuationCoefficient`

- **In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

- **Call:** `f64.attenuationCoefficient(frequency: number, temperature: number, relativeHumidity: number, pressure: number): number`. The single precision form is `f32.attenuationCoefficient`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | `number` | Hz | sound frequency | finite and greater than 0 |
| `temperature` | `number` | K | air temperature | finite and greater than 0 |
| `relativeHumidity` | `number` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `pressure` | `number` | Pa | air pressure | finite and greater than 0 |

- **Result:** `number`. Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
try {
  f64.attenuationCoefficient(1000, 293.15, 50, 101325);
} catch (error) {
  if (!(error instanceof OutdoorSoundError)) throw error;
  console.log(error.reason);
}
```

```text
withdrawn: no clear free source, see docs/WITHDRAWN.md
```

- **Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

### `pointSourceLevel`

- **In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

- **Call:** `f64.pointSourceLevel(soundPowerLevel: number, directivityFactor: number, distance: number): number`. The single precision form is `f32.pointSourceLevel`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundPowerLevel` | `number` | dB re 1 pW | source sound power level | any finite value |
| `directivityFactor` | `number` | no unit | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| `distance` | `number` | m | distance from the source | finite and greater than 0 |

- **Result:** `number`. Sound pressure level in dB re 20 micropascals.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.pointSourceLevel(100, 1, 50);
console.log(value.toFixed(2));
```

```text
55.03
```

- **Method:** Uses spherical spreading with the supplied directivity factor.

### `divergenceBetween`

- **In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

- **Call:** `f64.divergenceBetween(referenceDistance: number, distance: number): number`. The single precision form is `f32.divergenceBetween`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `referenceDistance` | `number` | m | starting source-to-receiver distance | finite and greater than 0 |
| `distance` | `number` | m | distance from the source | finite and greater than 0 |

- **Result:** `number`. Spreading loss in dB; negative when the new distance is smaller.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.divergenceBetween(10, 20);
console.log(value.toFixed(2));
```

```text
6.02
```

- **Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### `lineSourceLevel`

- **In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

- **Call:** `f64.lineSourceLevel(soundPowerLevel: number, distance: number): number`. The single precision form is `f32.lineSourceLevel`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundPowerLevel` | `number` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `number` | m | perpendicular distance to the line | finite and greater than 0 |

- **Result:** `number`. Sound pressure level in dB re 20 micropascals.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.lineSourceLevel(80, 25);
console.log(value.toFixed(2));
```

```text
60.00
```

- **Method:** Adds the sound energy of an infinite line of independent point sources.

### `finiteLineSourceLevel`

- **In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

- **Call:** `f64.finiteLineSourceLevel(soundPowerLevel: number, distance: number, start: number, end: number): number`. The single precision form is `f32.finiteLineSourceLevel`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundPowerLevel` | `number` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `number` | m | perpendicular distance to the line | finite and greater than 0 |
| `start` | `number` | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| `end` | `number` | m | second endpoint in the same coordinates | finite and greater than `start` |

- **Result:** `number`. Sound pressure level in dB re 20 micropascals.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.finiteLineSourceLevel(80, 25, -50, 100);
console.log(value.toFixed(2));
```

```text
58.89
```

- **Method:** Adds the sound energy over the segment using a stable angle difference.

### `delanyBazleyImpedance`

- **In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

- **Call:** `f64.delanyBazleyImpedance(frequency: number, flowResistivity: number): Complex`. The single precision form is `f32.delanyBazleyImpedance`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | `number` | Hz | sound frequency | finite and greater than 0 |
| `flowResistivity` | `number` | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |

- **Result:** `Complex`. Complex normalized ground impedance, with no unit. The result is a frozen object with the fields `re` and `im`.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const z = f64.delanyBazleyImpedance(1000, 200000);
console.log(`${z.re.toFixed(4)} ${z.im.toFixed(4)}`);
```

```text
3.7156 -3.6754
```

- **Method:** Uses the one-parameter Delany-Bazley ground model.

### `planeWaveReflectionCoefficient`

- **In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

- **Call:** `f64.planeWaveReflectionCoefficient(impedance: Complex, cosAngle: number): Complex`. The single precision form is `f32.planeWaveReflectionCoefficient`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `impedance` | `Complex` | no unit | complex normalized surface impedance | finite real part at least 0 and any finite imaginary part |
| `cosAngle` | `number` | no unit | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |

- **Result:** `Complex`. Complex reflection coefficient, with no unit. The result is a frozen object with the fields `re` and `im`.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const z = f64.planeWaveReflectionCoefficient({ re: 2, im: 1 }, 0.5);
console.log(`${z.re.toFixed(4)} ${z.im.toFixed(4)}`);
```

```text
0.0588 0.2353
```

- **Method:** Uses the plane-wave impedance relation with stable complex division.

### `pathLengthDifference`

- **In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

- **Call:** `f64.pathLengthDifference(sourceHeight: number, receiverHeight: number, distance: number): number`. The single precision form is `f32.pathLengthDifference`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sourceHeight` | `number` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `number` | m | receiver height above ground | finite and at least 0 |
| `distance` | `number` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** `number`. Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.pathLengthDifference(2, 1.5, 50);
console.log(value.toFixed(5));
```

```text
0.11985
```

- **Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### `specularCosAngle`

- **In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

- **Call:** `f64.specularCosAngle(sourceHeight: number, receiverHeight: number, distance: number): number`. The single precision form is `f32.specularCosAngle`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sourceHeight` | `number` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `number` | m | receiver height above ground | finite and at least 0 |
| `distance` | `number` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** `number`. Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.specularCosAngle(2, 1.5, 50);
console.log(value.toFixed(5));
```

```text
0.06983
```

- **Method:** Uses the source and receiver heights and the reflected path length.

### `twoRayExcessAttenuation`

- **In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

- **Call:** `f64.twoRayExcessAttenuation(sourceHeight: number, receiverHeight: number, distance: number, wavenumber: number, reflection: Complex): number`. The single precision form is `f32.twoRayExcessAttenuation`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sourceHeight` | `number` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `number` | m | receiver height above ground | finite and at least 0 |
| `distance` | `number` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `wavenumber` | `number` | rad/m | phase change per metre of travel | finite and greater than 0 |
| `reflection` | `Complex` | no unit | complex reflected-wave coefficient | each part can be any finite value |

- **Result:** `number`. Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.twoRayExcessAttenuation(2, 1.5, 50, 18.3, { re: -0.9, im: 0.1 });
console.log(value.toFixed(2));
```

```text
-4.81
```

- **Method:** Adds the direct and reflected complex waves using a stable path difference.

### `barrierPathDifference`

- **In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

- **Call:** `f64.barrierPathDifference(source: Point, edge: Point, receiver: Point): number`. The single precision form is `f32.barrierPathDifference`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source` | `Point` | m | source coordinates | each coordinate finite |
| `edge` | `Point` | m | barrier edge coordinates | each coordinate finite |
| `receiver` | `Point` | m | listener coordinates | each finite, with receiver x greater than source x |

- **Result:** `number`. Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.barrierPathDifference({ x: 0, y: 1 }, { x: 20, y: 4 }, { x: 50, y: 1.5 });
console.log(value.toFixed(4));
```

```text
0.3252
```

- **Method:** Uses cross products to avoid loss of precision near the direct line.

### `fresnelNumber`

- **In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

- **Call:** `f64.fresnelNumber(pathDifference: number, wavelength: number): number`. The single precision form is `f32.fresnelNumber`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `pathDifference` | `number` | m | signed extra path length | any finite value |
| `wavelength` | `number` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |

- **Result:** `number`. Signed Fresnel number, with no unit; negative values are retained.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.fresnelNumber(0.5, 0.343);
console.log(value.toFixed(3));
```

```text
2.915
```

- **Method:** Scales the path difference by the wavelength.

### `barrierAttenuation`

- **In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

- **Call:** `f64.barrierAttenuation(pathDifference: number, wavelength: number, c2: number, c3: number, meteorologicalFactor: number): number`. The single precision form is `f32.barrierAttenuation`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `pathDifference` | `number` | m | signed extra path length | any finite value |
| `wavelength` | `number` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `c2` | `number` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `c3` | `number` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `meteorologicalFactor` | `number` | no unit | caller-supplied weather factor | finite, greater than 0 and at most 1 |

- **Result:** `number`. Barrier attenuation in dB; no upper limit is applied.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.barrierAttenuation(0.5, 0.343, 20, 1, 0.9);
console.log(value.toFixed(2));
```

```text
14.66
```

- **Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### `kurzeAndersonAttenuation`

- **In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

- **Call:** `f64.kurzeAndersonAttenuation(fresnelNumber: number): number`. The single precision form is `f32.kurzeAndersonAttenuation`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `fresnelNumber` | `number` | no unit | extra path measure relative to the wavelength | finite and at least 0 |

- **Result:** `number`. Barrier attenuation in dB; the value at zero is 5 dB.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.kurzeAndersonAttenuation(1.5);
console.log(value.toFixed(2));
```

```text
14.78
```

- **Method:** Uses the Kurze-Anderson approximation with a separate zero case.

### `rayRadiusOfCurvature`

- **In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

- **Call:** `f64.rayRadiusOfCurvature(soundSpeed: number, gradient: number, launchAngle: number): number`. The single precision form is `f32.rayRadiusOfCurvature`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundSpeed` | `number` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `number` | 1/s | change in sound speed per metre of height | any finite value |
| `launchAngle` | `number` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |

- **Result:** `number`. Ray radius in m.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.rayRadiusOfCurvature(340, -0.1, 0.05);
console.log(value.toFixed(1));
```

```text
3404.3
```

- **Method:** Uses the circular ray relation for a linear sound speed profile.

### `rayHeight`

- **In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

- **Call:** `f64.rayHeight(soundSpeed: number, gradient: number, launchAngle: number, distance: number): number`. The single precision form is `f32.rayHeight`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundSpeed` | `number` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `number` | 1/s | change in sound speed per metre of height | any finite value |
| `launchAngle` | `number` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `distance` | `number` | m | horizontal distance from the launch point | finite and at least 0 |

- **Result:** `number`. Ray height relative to the launch point in m; it can be negative.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.rayHeight(340, 0.1, 0.05, 500);
console.log(value.toFixed(3));
```

```text
-11.764
```

- **Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### `shadowZoneDistance`

- **In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

- **Call:** `f64.shadowZoneDistance(sourceHeight: number, receiverHeight: number, soundSpeed: number, gradient: number): number`. The single precision form is `f32.shadowZoneDistance`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sourceHeight` | `number` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `number` | m | receiver height above ground | finite and at least 0 |
| `soundSpeed` | `number` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `number` | 1/s | change in sound speed per metre of height | any finite value |

- **Result:** `number`. Start distance of the shadow zone in m.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.shadowZoneDistance(2, 1.5, 340, -0.1);
console.log(value.toFixed(1));
```

```text
217.6
```

- **Method:** Uses the limiting circular rays for a linear sound speed profile.

### `receiverLevel`

- **In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

- **Call:** `f64.receiverLevel(soundPowerLevel: number, directivityCorrection: number, attenuations: number[]): number`. The single precision form is `f32.receiverLevel`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundPowerLevel` | `number` | dB re 1 pW | source sound power level | any finite value |
| `directivityCorrection` | `number` | dB | level change in the receiver direction | any finite value |
| `attenuations` | `number[]` | dB | list of level losses | each entry finite, including negative values; an empty list is valid |

- **Result:** `number`. Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.receiverLevel(100, 0, [34, 0.3, 3, 1.5]);
console.log(value.toFixed(1));
```

```text
61.2
```

- **Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### `meteorologicalCorrection`

- **In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

- **Call:** `f64.meteorologicalCorrection(c0: number, sourceHeight: number, receiverHeight: number, distance: number): number`. The single precision form is `f32.meteorologicalCorrection`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `c0` | `number` | dB | caller-supplied weather constant | finite and at least 0 |
| `sourceHeight` | `number` | m | source height above ground | finite and at least 0 |
| `receiverHeight` | `number` | m | receiver height above ground | finite and at least 0 |
| `distance` | `number` | m | horizontal source-to-receiver distance | finite and greater than 0 |

- **Result:** `number`. Weather correction in dB.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
try {
  f64.meteorologicalCorrection(2, 2, 1.5, 500);
} catch (error) {
  if (!(error instanceof OutdoorSoundError)) throw error;
  console.log(error.reason);
}
```

```text
withdrawn: no clear free source, see docs/WITHDRAWN.md
```

- **Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### `aWeightedLevel`

- **In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

- **Call:** `f64.aWeightedLevel(bandLevels: number[], aCorrections: number[]): number`. The single precision form is `f32.aWeightedLevel`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `bandLevels` | `number[]` | dB | nonempty list of sound levels | each entry finite |
| `aCorrections` | `number[]` | dB | hearing corrections in matching band order | each entry finite and list length equal to `bandLevels` |

- **Result:** `number`. Combined A-weighted level in dB, with the same reference as the band levels.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.aWeightedLevel([70, 65, 60], [-16.1, -8.6, -3.2]);
console.log(value.toFixed(2));
```

```text
60.65
```

- **Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### `groundAttenuationAlternative`

- **In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

- **Call:** `f64.groundAttenuationAlternative(meanHeight: number, distance: number): number`. The single precision form is `f32.groundAttenuationAlternative`, with the same arguments. Both objects come from the module that `load` gives you.

- **Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `meanHeight` | `number` | m | mean sound path height above ground | finite and at least 0 |
| `distance` | `number` | m | distance from the source | finite and greater than 0 |

- **Result:** `number`. Ground attenuation in dB, at least 0.

- **Errors:**

  - `OutdoorSoundError` with `code` equal to `invalid_input`: an input breaks a limit in the table. The field `input` names the argument. Change that value.
  - `OutdoorSoundError` with `code` equal to `no_value`: no finite result exists for these inputs. Change the inputs so that the result exists.
  - `OutdoorSoundError` with `code` equal to `bad_call`: an argument is not a number, a point or complex object, or a list of numbers, as the table says. Give a value of the right type.

- **Example:**

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
const value = f64.groundAttenuationAlternative(2, 100);
console.log(value.toFixed(2));
```

```text
4.00
```

- **Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

## Numbers with an uncertainty

The plain calls above do not change. Each function except `receiverLevel` and `aWeightedLevel` also accepts a measured number, a record `{ value, stdDev }`, in place of a plain number. Mix plain numbers and records in the original argument order. A plain number is an exact input. A complex argument or a point takes records in its parts, for example `{ re: { value: 2, stdDev: 0.1 }, im: 0 }`.

```js
const plain = m.f64.divergenceBetween(1, 10); // 20
const u = m.f64.divergenceBetween({ value: 1, stdDev: 0.05 }, { value: 10, stdDev: 1 });
// u.value 20 (the bits of the plain call), u.stdDev 0.971..., u.gradient [-8.68..., 0.868...]
```

The result has `value`, `stdDev` and `gradient` (the partial derivative for each input, an exact input too), `warnings` and `unavailable`. A function with a complex result gives `{ re, im }`, each with these fields.

The inputs are independent by default. For correlated inputs, add a last argument `{ correlation }`, a square matrix over the inputs in the order of the call (a point or a complex number counts as two inputs). The variance is the sum over i and j of `gradient[i] * gradient[j] * stdDev[i] * stdDev[j] * correlation[i][j]`.

```js
const c = m.f64.divergenceBetween({ value: 1, stdDev: 0.05 }, { value: 10, stdDev: 1 }, { correlation: [[1, 0.8], [0.8, 1]] });
// c.stdDev 0.582...
```

- A nominal value in range whose two-standard-deviation interval leaves the range gives the full result, a `near_limit` entry in `warnings` that names the input, and a `console.warn` line. The same applies near a corner of the formula.
- An output that has no single slope is not given. When it is the only output the call throws an `OutdoorSoundError`.
- A negative, infinite or NaN `stdDev` throws an error that names `stdDev`.
- A RiceMath `Uncertain` object throws an error: its correlations would be lost. Pass records and a `correlation` matrix.
- Calls with plain numbers never inspect records.

The guide [Numbers with an uncertainty](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/guide/numbers-with-an-uncertainty.md) shows the plain and the uncertain call side by side. The inputs count as independent.

## Errors

Every calculation error is an `OutdoorSoundError`. It extends the standard `Error` class. Use `try` and `catch`, and test the class with `instanceof`.

An error has these fields:

- `status`: a number. The low byte is the kind: 1 for an invalid input, 2 for no value, 3 for a null pointer, 4 for a panic, 5 for an unknown error, and 100 for a bad call. Other bytes give the position of the argument.
- `code`: the kind as text, for example `invalid_input`, `no_value` or `bad_call`.
- `input`: the name of the argument that is wrong. It is empty when no single argument is the cause.
- `reason`: a short sentence about the cause.

The object `STATUS` holds the kind numbers.

```js
import { readFileSync } from 'node:fs';
import { load, OutdoorSoundError } from './wasm/js/outdoor-sound.js';

const { f64 } = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));

try {
  f64.rayRadiusOfCurvature(340, 0, 0.1);
} catch (error) {
  if (!(error instanceof OutdoorSoundError)) throw error;
  console.log(error.code, error.status);
  console.log(error.input === '');
  console.log(error.reason);
}
```

```text
no_value 2
true
a straight ray has no finite radius
```

## Numbers and accuracy

- Every number argument is a JavaScript `number`. Units are SI: hertz, kelvin, pascal, metre, metre per second and radian. Relative humidity is in percent. Levels are in decibels (dB).
- `f64` calculates in double precision. `f32` calculates in single precision.
- The tests compare each result with a high precision calculation, and the WebAssembly module gets the same 64 bits as the Rust core.
- These tests are not a guarantee for each input. The results do not replace the judgement of a qualified engineer.
- The next two sections give the number types and the accuracy facts in full.

## Number types

- A number argument is a JavaScript `number`. Do not use a string or a `BigInt`.
- A complex value is an object `{ re, im }`. A complex result is a frozen object of the same form.
- A point is an object `{ x, y }`, in metres.
- A list argument is an array or a typed array of numbers.
- The `f32` functions calculate in single precision. They still return a JavaScript `number` or a `{ re, im }` object.

## Accuracy

The test data compare each result with a high precision calculation (60 digits).
They also compare it with the Python package acoustics or numpy, where a value exists.
The WebAssembly tests replay all the test rows, for double and single precision, and get the same 64 bits as the Rust core.
These tests are not a guarantee for each input.
The equations of ISO 9613-1 and ISO 9613-2 were not checked against the standard text in this release.
The results do not replace the judgement of a qualified engineer.
See [the validation report](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/validation-report.json).

## Release notes

**WebAssembly and JavaScript 0.1.1, 2026-12-13**

- The wrapper brings all 25 outdoor sound functions to JavaScript and TypeScript.
- Use double precision with `f64`, or single precision with `f32`.

**Rust core 0.1.1, 2026-12-08**

- The 25-function API did not change.

**Rust core 0.1.0, 2026-12-08**

- The first release gave the 25 functions in these groups: air absorption, spreading, ground reflection, ground paths, barriers, bent sound paths and combined levels.
- The library supplies equations, without text or tables from standards.

Read [the full change log](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/CHANGELOG.md).

## Help

Report a problem or ask a question at [the issue tracker](https://github.com/ricemath/ricemath-outdoor-sound/issues).

## Technical notes

- The module calls the C library of this project inside WebAssembly. Memory use stays inside the wrapper.
- The member `call(name, args)` of each precision object takes a function name in snake case and a flat list of numbers. An unknown name throws status 100 and makes no call.
- The members `version`, `exports` and `functionNames` of the loaded module describe the module.
- Read [docs/wasm.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/wasm.md) for the layout of the detail record and the numbered operations.

## Documentation

Read the full guide at https://github.com/ricemath/ricemath-outdoor-sound/blob/HEAD/docs/wasm.md.

## Licence

The package is licensed under MIT OR Apache-2.0.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
