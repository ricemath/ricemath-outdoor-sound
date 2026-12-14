# WebAssembly module and JavaScript wrapper

## Status

| Part | Status |
|---|---|
| 1: numbered module ABI and native tests | done |
| 2: JavaScript wrapper | done |
| 3: gate types check and fixture replay | done |
| 4: wrapper guide and example | done |

## Build

The owner installs the Rust target once with `rustup target add wasm32-unknown-unknown`.
From the repository root, build the private module offline:

```sh
nice -n 10 cargo build --offline --locked -j 2 --release --target wasm32-unknown-unknown -p ricemath-outdoor-sound-wasm
```

The output is `target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm`.
The gate also copies this file to `target/wasm/ricemath_outdoor_sound_wasm.wasm`.

## Rules

- Use one module instance per thread. Its argument, result and error buffers are shared by calls on that instance.
- The module's import list is empty: instantiate it with `{}`. The wrapper has no imports or network access.
- The `f32` API rounds floating inputs to single precision in the module, evaluates the single precision core, and widens results exactly to JavaScript numbers. Slice length prefixes remain integers.
- The argument list limit is 16777216 values, including flattened coordinates, complex parts and slice length prefixes. An oversized list fails with `bad_call`.
- A panic traps as a `WebAssembly.RuntimeError`; it is not an `OutdoorSoundError`. Discard that instance after a trap.
- The JavaScript package is private and is not published. Use the files from this repository.

## Module ABI

The module requires no imports. It exports its linear `memory`; addresses below are unsigned 32-bit byte offsets. All lists contain little-endian f64 values, aligned to eight bytes, including the f32 call's inputs and results. The f32 call rounds each floating argument before calling the f32 core and widens each result exactly. A slice length prefix is an integer, not a floating argument. The maximum argument list has 16777216 values.

All function exports below have the prefix `rm_outdoorsound_wasm_`:

| Export | Arguments | Return |
|---|---|---|
| `args` | `count: u32` | writable argument address; zero for excessive count |
| `call` | `function: u32` | full status: i32; f64 evaluation |
| `call_f32` | `function: u32` | full status: i32; f32 evaluation |
| `result_ptr` | none | result address: u32 |
| `result_len` | none | result count: u32 |
| `error_ptr` | none | detail record address: u32 |
| `function_count` | none | 25: u32 |
| `function_name` | `function: u32` | static string address, or zero for unknown number |
| `status_name` | `status: i32` | static status kind string address |
| `version` | none | static core version string address |

Call order: allocate with `args(count)`, obtain a fresh view of `memory.buffer`, fill the list, then call `call(number)` or `call_f32(number)`. Check status before reading the result address and length. Allocation and calls can grow memory: recreate JavaScript views afterwards. Argument storage remains valid until another allocation; result storage remains valid until allocation or call. Do not retain a view across these operations. Names and version are zero-terminated UTF-8 strings. State belongs to the calling thread; do not interleave call sequences. Allocation clears results and detail. An excessive count returns zero, clears arguments/results and sets status 100. Every failed call clears the result list; a successful call clears every detail field.

Status 0 means success. Core errors use the C code: low byte is the kind (1 invalid input, 2 no value, 3 null pointer, 4 panic, 5 unknown error); upper bytes encode the one-based C parameter position when known. Positions include C pointer and length parameters, and are not flattened WASM list indexes. Status 100 (`RM_OUTDOORSOUND_WASM_BAD_CALL`, name `bad_call`) means an unknown number, wrong count, invalid slice prefix, or excessive list. The safe Rust dispatcher returns `Fault::BadCall` or `Fault::Core`.

The detail record is the C library record, 208 bytes, with these offsets: `code: i32 @0`, `set: u32 @4`, `expected: u64 @8`, `found: u64 @16`, `index: u64 @24`, `expected_value: f64 @32`, `found_value: f64 @40`, `field: char[32] @48`, `reason: char[128] @80`. Numeric presence bits are 1 expected, 2 found, 4 index, 8 expected_value, 16 found_value. Current core errors carry no numeric fields; absent values and presence bits are zero. Text is zero-terminated UTF-8. See [C error details](c-api.md#status-codes-and-details).

Each numbered operation below returns one f64 except the two complex outputs, whose field order is `re, im`. Points flatten as `x, y`; complex inputs flatten as `re, im`. A trailing slice consumes the remaining values. For two slices, prefix the first slice with its exact nonnegative integer length; the second consumes the rest. Empty or unequal slices reach core validation. Units and model limits match the [C API](c-api.md#names-arguments-and-results). Only the 25 operations of this chain are covered; the later batch API is outside this ABI.

| Number | Function | Argument list | Result list |
|---|---|---|---|
| 0 | `saturation_pressure_ratio` | `temperature` | `value` |
| 1 | `molar_concentration_water_vapour` | `relative_humidity, temperature, pressure` | `value` |
| 2 | `relaxation_frequency_oxygen` | `molar_concentration, pressure` | `value` |
| 3 | `relaxation_frequency_nitrogen` | `molar_concentration, temperature, pressure` | `value` |
| 4 | `attenuation_coefficient` | `frequency, temperature, relative_humidity, pressure` | `value` |
| 5 | `barrier_path_difference` | `source.x, source.y, edge.x, edge.y, receiver.x, receiver.y` | `value` |
| 6 | `fresnel_number` | `path_difference, wavelength` | `value` |
| 7 | `barrier_attenuation` | `path_difference, wavelength, c2, c3, meteorological_factor` | `value` |
| 8 | `kurze_anderson_attenuation` | `fresnel_number` | `value` |
| 9 | `receiver_level` | `sound_power_level, directivity_correction, attenuations…` | `value` |
| 10 | `meteorological_correction` | `c0, source_height, receiver_height, distance` | `value` |
| 11 | `a_weighted_level` | `band_levels_len, band_levels…, a_corrections…` | `value` |
| 12 | `ground_attenuation_alternative` | `mean_height, distance` | `value` |
| 13 | `path_length_difference` | `source_height, receiver_height, distance` | `value` |
| 14 | `specular_cos_angle` | `source_height, receiver_height, distance` | `value` |
| 15 | `two_ray_excess_attenuation` | `source_height, receiver_height, distance, wavenumber, reflection.re, reflection.im` | `value` |
| 16 | `delany_bazley_impedance` | `frequency, flow_resistivity` | `re, im` |
| 17 | `plane_wave_reflection_coefficient` | `impedance.re, impedance.im, cos_angle` | `re, im` |
| 18 | `ray_radius_of_curvature` | `sound_speed, gradient, launch_angle` | `value` |
| 19 | `ray_height` | `sound_speed, gradient, launch_angle, distance` | `value` |
| 20 | `shadow_zone_distance` | `source_height, receiver_height, sound_speed, gradient` | `value` |
| 21 | `point_source_level` | `sound_power_level, directivity_factor, distance` | `value` |
| 22 | `divergence_between` | `reference_distance, distance` | `value` |
| 23 | `line_source_level` | `sound_power_level, distance` | `value` |
| 24 | `finite_line_source_level` | `sound_power_level, distance, start, end` | `value` |

## JavaScript wrapper

The files are `wasm/js/outdoor-sound.js` (ES module for Node 22 and browsers, no import, no network), `outdoor-sound.d.ts` (hand-written declarations) and `package.json`. The wrapper computes nothing: every number comes from the module.

Exports: `STATUS` (frozen: the C kinds and `BAD_CALL: 100`), `OutdoorSoundError` and `load(source)`. `load` takes an `ArrayBuffer`, a typed array or a `WebAssembly.Module`, and returns `version`, `exports`, `functionNames`, `f64` and `f32`. A function number is the index of its name in `functionNames`.

Each precision object has `call(name, args)` with a flat list of numbers, and one camelCase member per function. An unknown name throws status 100 with no call. Points are `{x, y}` and complex values `{re, im}`; a list argument is an array. A complex result is a frozen `{re, im}` object. Memory views are made again after each export call.

`OutdoorSoundError extends Error` has `status` (full code), `code` (kind name), `input` (detail field) and `reason`.

| Member | Function | Arguments |
|---|---|---|
| `saturationPressureRatio` | `saturation_pressure_ratio` | `temperature` |
| `molarConcentrationWaterVapour` | `molar_concentration_water_vapour` | `relativeHumidity, temperature, pressure` |
| `relaxationFrequencyOxygen` | `relaxation_frequency_oxygen` | `molarConcentration, pressure` |
| `relaxationFrequencyNitrogen` | `relaxation_frequency_nitrogen` | `molarConcentration, temperature, pressure` |
| `attenuationCoefficient` | `attenuation_coefficient` | `frequency, temperature, relativeHumidity, pressure` |
| `barrierPathDifference` | `barrier_path_difference` | `source, edge, receiver` |
| `fresnelNumber` | `fresnel_number` | `pathDifference, wavelength` |
| `barrierAttenuation` | `barrier_attenuation` | `pathDifference, wavelength, c2, c3, meteorologicalFactor` |
| `kurzeAndersonAttenuation` | `kurze_anderson_attenuation` | `fresnelNumber` |
| `receiverLevel` | `receiver_level` | `soundPowerLevel, directivityCorrection, attenuations...` |
| `meteorologicalCorrection` | `meteorological_correction` | `c0, sourceHeight, receiverHeight, distance` |
| `aWeightedLevel` | `a_weighted_level` | `bandLevels[], aCorrections...` |
| `groundAttenuationAlternative` | `ground_attenuation_alternative` | `meanHeight, distance` |
| `pathLengthDifference` | `path_length_difference` | `sourceHeight, receiverHeight, distance` |
| `specularCosAngle` | `specular_cos_angle` | `sourceHeight, receiverHeight, distance` |
| `twoRayExcessAttenuation` | `two_ray_excess_attenuation` | `sourceHeight, receiverHeight, distance, wavenumber, reflection` |
| `delanyBazleyImpedance` | `delany_bazley_impedance` | `frequency, flowResistivity` |
| `planeWaveReflectionCoefficient` | `plane_wave_reflection_coefficient` | `impedance, cosAngle` |
| `rayRadiusOfCurvature` | `ray_radius_of_curvature` | `soundSpeed, gradient, launchAngle` |
| `rayHeight` | `ray_height` | `soundSpeed, gradient, launchAngle, distance` |
| `shadowZoneDistance` | `shadow_zone_distance` | `sourceHeight, receiverHeight, soundSpeed, gradient` |
| `pointSourceLevel` | `point_source_level` | `soundPowerLevel, directivityFactor, distance` |
| `divergenceBetween` | `divergence_between` | `referenceDistance, distance` |
| `lineSourceLevel` | `line_source_level` | `soundPowerLevel, distance` |
| `finiteLineSourceLevel` | `finite_line_source_level` | `soundPowerLevel, distance, start, end` |

## Use from Node

Use Node 22 or later. From the repository root, this ES module loads the build output;
`load` takes bytes rather than a path. Named members return a number or a complex object,
and a failed call throws `OutdoorSoundError` with `status`, `code`, `input` and `reason`.
Choose `f64` or `f32` on the returned instance:

```js
import { readFileSync } from 'node:fs';
import { load } from './wasm/js/outdoor-sound.js';

const m = await load(readFileSync('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm'));
console.log(m.f64.saturationPressureRatio(293.15));
console.log(m.f64.delanyBazleyImpedance(1000, 20000));
```

## Tests and proof of equal bits

`tools/gate.sh` requires Node and the `wasm32-unknown-unknown` target, builds the
release module and copies it to `target/wasm/`. A missing tool or target fails the gate.
`wasm/tests/check-types.mjs` checks the JavaScript value exports against the declarations,
the `Functions` members against both precision objects, and the private dependency-free package.

The native example `wasm/examples/fixture_results.rs` includes both generated fixture files
and calls the numbered dispatcher for all 958 f64 and 957 f32 rows. It validates success
or the fixture's error kind and argument name before emitting each record.
Records have eight tab-separated columns: `R`, precision, function number, case
(one-based row number and variant), argument bits, result bits, full C status, and detail field.
Bit lists use semicolons and 16 lowercase hex digits per widened f64; empty lists and
fields use `-`. The last line is `END 1915`.

`wasm/tests/replay.mjs` rejects module imports, replays every record through `load` and
`call`, and compares all result bits (including NaNs), status codes and detail fields.
It checks counts, row numbering and coverage of every function in both precisions, then
compares three named members with `call`. It prints at most 20 differences and fails on
any mismatch. Run the scripts after producing the module and native results as the gate does.

## Example

The [Node example](../wasm/js/example.mjs) prints five results from different modules
and one error. All numeric results and error fields come from the module; the ray radius
uses single precision. Run it from the repository root with the `.wasm` path:

```sh
node wasm/js/example.mjs target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm
```

The gate runs this script and compares its output with the following block:

<!-- expected output of wasm/js/example.mjs -->
```text
air: 0.004664731873821476 dB/m
point source: 58.03880122969848 dB
ground path: 0.059981261480273655 m
barrier: 15.107026774735111 dB
ray radius f32: 3400 m
error: status=769 code=invalid_input input=relative_humidity reason=must be in the stated closed range
```
