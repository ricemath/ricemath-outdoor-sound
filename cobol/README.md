# ricemath-outdoorsound for COBOL

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library helps you estimate how much sound reaches a place outdoors.
You write COBOL (GnuCOBOL). A compiled C library does the calculation.

## A plain call

The program `example/traffic.cob` calls the C library with `CALL`. Numbers go `BY VALUE`, results
and the error record come back `BY REFERENCE`, and the status is the return value.

```cobol
COPY "rm-constants.cpy".
COPY "rm-detail.cpy".
CALL "rm_outdoorsound_point_source_level"
    USING BY VALUE power-level directivity distance
          BY REFERENCE level rm-error-detail
    RETURNING call-status
END-CALL.
```

Build with `cobc -x -free -fstatic-call -I cobol/copy -A "-include cobol/include/rm_call.h"`, and link
`libricemath_outdoor_sound_capi.a` with `-lm -ldl -lpthread`.

## Measured inputs

A measured input has a value and a standard deviation (`std_dev`). The copybook `rm-uncertain.cpy`
has one `-U` name for each function, for example `rm-point-source-level-u`, and an `-F32-U` name for
the single precision form. The name is the C `_propagate` routine. Pass the values and the standard
deviations as arrays `BY REFERENCE`, in the order of the plain call. Use `BY VALUE NULL` for the
correlation (independent inputs) and for the gradient if you do not need it.

Plain call and measured call side by side:

```cobol
*> plain
CALL "rm_outdoorsound_point_source_level"
    USING BY VALUE power-level directivity distance
          BY REFERENCE level rm-error-detail RETURNING call-status.
*> measured: values in v3, standard deviations in d3
CALL rm-point-source-level-u
    USING BY REFERENCE values-3 devs-3 BY VALUE null-ptr
          BY REFERENCE rm-uncertain BY VALUE null-ptr rm-error-detail
    RETURNING call-status.
```

The result `rm-uncertain` holds `rm-u-value`, `rm-u-std-dev` and `rm-u-note`. An exact input has a
standard deviation of 0. A negative, infinite or NaN standard deviation gives the status
`rm-outdoorsound-bad-std-dev` plus 256 times the input position, and the reason says so.

## Functions

These sections follow the order of the page of all functions. Each function has a double precision form and a single precision form (`_f32`). The call names are in C style; the item names in the tables are COBOL names. A call that fails returns a status other than `rm-outdoorsound-ok` and fills `rm-error-detail`. The copybooks `rm-constants.cpy`, `rm-detail.cpy` and `rm-complex.cpy` give the status names, the error record and the complex number.

### `saturation_pressure_ratio`

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Call:** `CALL "rm_outdoorsound_saturation_pressure_ratio" USING BY VALUE temperature BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_saturation_pressure_ratio_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `temperature` | `COMP-2`, BY VALUE | K | air temperature | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Saturation pressure divided by 101325 Pa, with no unit. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the saturation pressure equation of ISO 9613-1.

### `molar_concentration_water_vapour`

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Call:** `CALL "rm_outdoorsound_molar_concentration_water_vapour" USING BY VALUE relative-humidity BY VALUE temperature BY VALUE pressure BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_molar_concentration_water_vapour_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `relative-humidity` | `COMP-2`, BY VALUE | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `temperature` | `COMP-2`, BY VALUE | K | air temperature | finite and greater than 0 |
| `pressure` | `COMP-2`, BY VALUE | Pa | air pressure | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Water vapour molar concentration, in percent. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### `relaxation_frequency_oxygen`

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `CALL "rm_outdoorsound_relaxation_frequency_oxygen" USING BY VALUE molar-concentration BY VALUE pressure BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_relaxation_frequency_oxygen_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molar-concentration` | `COMP-2`, BY VALUE | % | water molecule share | finite and at least 0 |
| `pressure` | `COMP-2`, BY VALUE | Pa | air pressure | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Oxygen relaxation frequency, in Hz. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### `relaxation_frequency_nitrogen`

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `CALL "rm_outdoorsound_relaxation_frequency_nitrogen" USING BY VALUE molar-concentration BY VALUE temperature BY VALUE pressure BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_relaxation_frequency_nitrogen_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molar-concentration` | `COMP-2`, BY VALUE | % | water molecule share | finite and at least 0 |
| `temperature` | `COMP-2`, BY VALUE | K | air temperature | finite and greater than 0 |
| `pressure` | `COMP-2`, BY VALUE | Pa | air pressure | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Nitrogen relaxation frequency, in Hz. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### `attenuation_coefficient`

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Call:** `CALL "rm_outdoorsound_attenuation_coefficient" USING BY VALUE frequency BY VALUE temperature BY VALUE relative-humidity BY VALUE pressure BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_attenuation_coefficient_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | `COMP-2`, BY VALUE | Hz | sound frequency | finite and greater than 0 |
| `temperature` | `COMP-2`, BY VALUE | K | air temperature | finite and greater than 0 |
| `relative-humidity` | `COMP-2`, BY VALUE | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `pressure` | `COMP-2`, BY VALUE | Pa | air pressure | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Air attenuation in dB/m; multiply by the path length in m to get loss in dB. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

### `point_source_level`

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Call:** `CALL "rm_outdoorsound_point_source_level" USING BY VALUE sound-power-level BY VALUE directivity-factor BY VALUE distance BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_point_source_level_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound-power-level` | `COMP-2`, BY VALUE | dB re 1 pW | source sound power level | any finite value |
| `directivity-factor` | `COMP-2`, BY VALUE | no unit | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| `distance` | `COMP-2`, BY VALUE | m | distance from the source | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Sound pressure level in dB re 20 micropascals. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses spherical spreading with the supplied directivity factor.

### `divergence_between`

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Call:** `CALL "rm_outdoorsound_divergence_between" USING BY VALUE reference-distance BY VALUE distance BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_divergence_between_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `reference-distance` | `COMP-2`, BY VALUE | m | starting source-to-receiver distance | finite and greater than 0 |
| `distance` | `COMP-2`, BY VALUE | m | distance from the source | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Spreading loss in dB; negative when the new distance is smaller. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### `line_source_level`

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Call:** `CALL "rm_outdoorsound_line_source_level" USING BY VALUE sound-power-level BY VALUE distance BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_line_source_level_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound-power-level` | `COMP-2`, BY VALUE | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `COMP-2`, BY VALUE | m | perpendicular distance to the line | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Sound pressure level in dB re 20 micropascals. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Adds the sound energy of an infinite line of independent point sources.

### `finite_line_source_level`

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Call:** `CALL "rm_outdoorsound_finite_line_source_level" USING BY VALUE sound-power-level BY VALUE distance BY VALUE start BY VALUE end BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_finite_line_source_level_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound-power-level` | `COMP-2`, BY VALUE | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `COMP-2`, BY VALUE | m | perpendicular distance to the line | finite and greater than 0 |
| `start` | `COMP-2`, BY VALUE | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| `end` | `COMP-2`, BY VALUE | m | second endpoint in the same coordinates | finite and greater than `start` |

**Result:** `result` holds the value, in `COMP-2`. Sound pressure level in dB re 20 micropascals. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Adds the sound energy over the segment using a stable angle difference.

### `delany_bazley_impedance`

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Call:** `CALL "rm_outdoorsound_delany_bazley_impedance" USING BY VALUE frequency BY VALUE flow-resistivity BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_delany_bazley_impedance_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `rm-outdoorsound-complex` (`rm-outdoorsound-complex-f32` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | `COMP-2`, BY VALUE | Hz | sound frequency | finite and greater than 0 |
| `flow-resistivity` | `COMP-2`, BY VALUE | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |

**Result:** `result` is a `rm-outdoorsound-complex` item: `rm-complex-re` first, then `rm-complex-im`. Complex normalized ground impedance, with no unit. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the one-parameter Delany-Bazley ground model.

### `plane_wave_reflection_coefficient`

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Call:** `CALL "rm_outdoorsound_plane_wave_reflection_coefficient" USING BY REFERENCE impedance BY VALUE cos-angle BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_plane_wave_reflection_coefficient_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `rm-outdoorsound-complex` (`rm-outdoorsound-complex-f32` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `impedance` | `COMP-2` item or table, BY REFERENCE | no unit | complex normalized surface impedance (two values: `[re, im]`) | finite real part at least 0 and any finite imaginary part |
| `cos-angle` | `COMP-2`, BY VALUE | no unit | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |

**Result:** `result` is a `rm-outdoorsound-complex` item: `rm-complex-re` first, then `rm-complex-im`. Complex reflection coefficient, with no unit. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the plane-wave impedance relation with stable complex division.

### `path_length_difference`

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Call:** `CALL "rm_outdoorsound_path_length_difference" USING BY VALUE source-height BY VALUE receiver-height BY VALUE distance BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_path_length_difference_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source-height` | `COMP-2`, BY VALUE | m | source height above ground | finite and at least 0 |
| `receiver-height` | `COMP-2`, BY VALUE | m | receiver height above ground | finite and at least 0 |
| `distance` | `COMP-2`, BY VALUE | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### `specular_cos_angle`

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Call:** `CALL "rm_outdoorsound_specular_cos_angle" USING BY VALUE source-height BY VALUE receiver-height BY VALUE distance BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_specular_cos_angle_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source-height` | `COMP-2`, BY VALUE | m | source height above ground | finite and at least 0 |
| `receiver-height` | `COMP-2`, BY VALUE | m | receiver height above ground | finite and at least 0 |
| `distance` | `COMP-2`, BY VALUE | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the source and receiver heights and the reflected path length.

### `two_ray_excess_attenuation`

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Call:** `CALL "rm_outdoorsound_two_ray_excess_attenuation" USING BY VALUE source-height BY VALUE receiver-height BY VALUE distance BY VALUE wavenumber BY REFERENCE reflection BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_two_ray_excess_attenuation_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source-height` | `COMP-2`, BY VALUE | m | source height above ground | finite and at least 0 |
| `receiver-height` | `COMP-2`, BY VALUE | m | receiver height above ground | finite and at least 0 |
| `distance` | `COMP-2`, BY VALUE | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `wavenumber` | `COMP-2`, BY VALUE | rad/m | phase change per metre of travel | finite and greater than 0 |
| `reflection` | `COMP-2` item or table, BY REFERENCE | no unit | complex reflected-wave coefficient (two values: `[re, im]`) | each part can be any finite value |

**Result:** `result` holds the value, in `COMP-2`. Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Adds the direct and reflected complex waves using a stable path difference.

### `barrier_path_difference`

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Call:** `CALL "rm_outdoorsound_barrier_path_difference" USING BY REFERENCE source BY REFERENCE edge BY REFERENCE receiver BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_barrier_path_difference_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source` | `COMP-2` item or table, BY REFERENCE | m | source coordinates `[x, y]` (two values: `[x, y]`, in m) | each coordinate finite |
| `edge` | `COMP-2` item or table, BY REFERENCE | m | barrier edge coordinates `[x, y]` (two values: `[x, y]`, in m) | each coordinate finite |
| `receiver` | `COMP-2` item or table, BY REFERENCE | m | listener coordinates `[x, y]` (two values: `[x, y]`, in m) | each finite, with receiver x greater than source x |

**Result:** `result` holds the value, in `COMP-2`. Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses cross products to avoid loss of precision near the direct line.

### `fresnel_number`

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Call:** `CALL "rm_outdoorsound_fresnel_number" USING BY VALUE path-difference BY VALUE wavelength BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_fresnel_number_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `path-difference` | `COMP-2`, BY VALUE | m | signed extra path length | any finite value |
| `wavelength` | `COMP-2`, BY VALUE | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Signed Fresnel number, with no unit; negative values are retained. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Scales the path difference by the wavelength.

### `barrier_attenuation`

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Call:** `CALL "rm_outdoorsound_barrier_attenuation" USING BY VALUE path-difference BY VALUE wavelength BY VALUE c2 BY VALUE c3 BY VALUE meteorological-factor BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_barrier_attenuation_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `path-difference` | `COMP-2`, BY VALUE | m | signed extra path length | any finite value |
| `wavelength` | `COMP-2`, BY VALUE | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `c2` | `COMP-2`, BY VALUE | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `c3` | `COMP-2`, BY VALUE | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `meteorological-factor` | `COMP-2`, BY VALUE | no unit | caller-supplied weather factor | finite, greater than 0 and at most 1 |

**Result:** `result` holds the value, in `COMP-2`. Barrier attenuation in dB; no upper limit is applied. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### `kurze_anderson_attenuation`

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Call:** `CALL "rm_outdoorsound_kurze_anderson_attenuation" USING BY VALUE fresnel-number BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_kurze_anderson_attenuation_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `fresnel-number` | `COMP-2`, BY VALUE | no unit | extra path measure relative to the wavelength | finite and at least 0 |

**Result:** `result` holds the value, in `COMP-2`. Barrier attenuation in dB; the value at zero is 5 dB. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the Kurze-Anderson approximation with a separate zero case.

### `ray_radius_of_curvature`

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Call:** `CALL "rm_outdoorsound_ray_radius_of_curvature" USING BY VALUE sound-speed BY VALUE gradient BY VALUE launch-angle BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_ray_radius_of_curvature_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound-speed` | `COMP-2`, BY VALUE | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `COMP-2`, BY VALUE | 1/s | change in sound speed per metre of height | any finite value |
| `launch-angle` | `COMP-2`, BY VALUE | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |

**Result:** `result` holds the value, in `COMP-2`. Ray radius in m. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the circular ray relation for a linear sound speed profile.

### `ray_height`

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Call:** `CALL "rm_outdoorsound_ray_height" USING BY VALUE sound-speed BY VALUE gradient BY VALUE launch-angle BY VALUE distance BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_ray_height_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound-speed` | `COMP-2`, BY VALUE | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `COMP-2`, BY VALUE | 1/s | change in sound speed per metre of height | any finite value |
| `launch-angle` | `COMP-2`, BY VALUE | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `distance` | `COMP-2`, BY VALUE | m | horizontal distance from the launch point | finite and at least 0 |

**Result:** `result` holds the value, in `COMP-2`. Ray height relative to the launch point in m; it can be negative. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### `shadow_zone_distance`

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Call:** `CALL "rm_outdoorsound_shadow_zone_distance" USING BY VALUE source-height BY VALUE receiver-height BY VALUE sound-speed BY VALUE gradient BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_shadow_zone_distance_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source-height` | `COMP-2`, BY VALUE | m | source height above ground | finite and at least 0 |
| `receiver-height` | `COMP-2`, BY VALUE | m | receiver height above ground | finite and at least 0 |
| `sound-speed` | `COMP-2`, BY VALUE | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `COMP-2`, BY VALUE | 1/s | change in sound speed per metre of height | any finite value |

**Result:** `result` holds the value, in `COMP-2`. Start distance of the shadow zone in m. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the limiting circular rays for a linear sound speed profile.

### `receiver_level`

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Call:** `CALL "rm_outdoorsound_receiver_level" USING BY VALUE sound-power-level BY VALUE directivity-correction BY REFERENCE attenuations BY VALUE attenuations-len BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_receiver_level_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound-power-level` | `COMP-2`, BY VALUE | dB re 1 pW | source sound power level | any finite value |
| `directivity-correction` | `COMP-2`, BY VALUE | dB | level change in the receiver direction | any finite value |
| `attenuations` | `COMP-2` item or table, BY REFERENCE | dB | list of level losses (array) | each entry finite, including negative values; an empty list is valid |
| `attenuations-len` | `BINARY-DOUBLE UNSIGNED`, BY VALUE | count | Number of values in `attenuations`. | Zero is valid if the function allows an empty list. |

**Result:** `result` holds the value, in `COMP-2`. Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### `meteorological_correction`

Withdrawn: see [WITHDRAWN.md](../docs/WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Call:** `CALL "rm_outdoorsound_meteorological_correction" USING BY VALUE c0 BY VALUE source-height BY VALUE receiver-height BY VALUE distance BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_meteorological_correction_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `c0` | `COMP-2`, BY VALUE | dB | caller-supplied weather constant | finite and at least 0 |
| `source-height` | `COMP-2`, BY VALUE | m | source height above ground | finite and at least 0 |
| `receiver-height` | `COMP-2`, BY VALUE | m | receiver height above ground | finite and at least 0 |
| `distance` | `COMP-2`, BY VALUE | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Weather correction in dB. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### `a_weighted_level`

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Call:** `CALL "rm_outdoorsound_a_weighted_level" USING BY REFERENCE band-levels BY VALUE band-levels-len BY REFERENCE a-corrections BY VALUE a-corrections-len BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_a_weighted_level_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `band-levels` | `COMP-2` item or table, BY REFERENCE | dB | nonempty list of sound levels (array) | each entry finite |
| `band-levels-len` | `BINARY-DOUBLE UNSIGNED`, BY VALUE | count | Number of values in `band_levels`. | Zero is valid if the function allows an empty list. |
| `a-corrections` | `COMP-2` item or table, BY REFERENCE | dB | hearing corrections in matching band order (array) | each entry finite and list length equal to `band_levels` |
| `a-corrections-len` | `BINARY-DOUBLE UNSIGNED`, BY VALUE | count | Number of values in `a_corrections`. | Zero is valid if the function allows an empty list. |

**Result:** `result` holds the value, in `COMP-2`. Combined A-weighted level in dB, with the same reference as the band levels. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### `ground_attenuation_alternative`

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Call:** `CALL "rm_outdoorsound_ground_attenuation_alternative" USING BY VALUE mean-height BY VALUE distance BY REFERENCE result BY REFERENCE rm-error-detail RETURNING call-status`. The single precision form is `rm_outdoorsound_ground_attenuation_alternative_f32`: use `COMP-1` items for the real numbers and `rm-outdoorsound-complex-f32` for a complex number. The result item is `COMP-2` (`COMP-1` in the single precision form).

**Inputs:**

| Name | COBOL type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mean-height` | `COMP-2`, BY VALUE | m | mean sound path height above ground | finite and at least 0 |
| `distance` | `COMP-2`, BY VALUE | m | distance from the source | finite and greater than 0 |

**Result:** `result` holds the value, in `COMP-2`. Ground attenuation in dB, at least 0. `call-status` is the return value. The call changes `result` only when `call-status` is `rm-outdoorsound-ok`.

**Errors:**

- `rm-outdoorsound-invalid-input` (1): an input breaks a limit in the table. `rm-field` names the input and `rm-reason` gives the reason. Change that value.
- `rm-outdoorsound-no-value` (2): the inputs are valid, but no finite result exists. Change the inputs.
- `rm-outdoorsound-null-pointer` (3), `rm-outdoorsound-panic` (4) and `rm-outdoorsound-unknown-error` (5): these must not occur for a correct call. Report them as a problem.

**Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

Not in this language: `new`, `from_f64`, `to_f64`, `abs`, `min`, `max`, `sqrt`, `exp`, `exp_m1`, `ln`, `ln_1p`, `log10`, `exp10`, `powf`, `sin`, `cos`, `tanh`, `atan2`, `hypot`, `is_nan`, `is_finite`.

These are number helpers of the Rust crate. A COBOL program uses its own arithmetic and `FUNCTION` calls for them.

## Examples

The file `example/functions.cob` holds one paragraph for each group. Build it with the command in the section "A plain call". The output of the whole program is the output of the six blocks below, in order.

**Example: air loss.** This part of `example/functions.cob` calls the functions of the group and prints the results. It uses the items that the file declares.

```cobol
MOVE "saturation ratio" TO label-text.
CALL "rm_outdoorsound_saturation_pressure_ratio"
    USING BY VALUE temperature BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "air loss dB/m" TO label-text.
CALL "rm_outdoorsound_attenuation_coefficient"
    USING BY VALUE frequency temperature humidity pressure
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
```

```text
saturation ratio 0.0230
air loss dB/m 0.0046
```

**Example: spreading.** This part of `example/functions.cob` calls the functions of the group and prints the results. It uses the items that the file declares.

```cobol
MOVE "point source level" TO label-text.
CALL "rm_outdoorsound_point_source_level"
    USING BY VALUE power-level directivity distance
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "divergence" TO label-text.
CALL "rm_outdoorsound_divergence_between"
    USING BY VALUE near-distance far-distance
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "line source level" TO label-text.
CALL "rm_outdoorsound_line_source_level"
    USING BY VALUE power-level distance
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "finite line level" TO label-text.
CALL "rm_outdoorsound_finite_line_source_level"
    USING BY VALUE power-level distance line-start line-end
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
```

```text
point source level 55.0285
divergence 20.0000
line source level 76.9897
finite line level 70.8321
```

**Example: ground reflection.** This part of `example/functions.cob` calls the functions of the group and prints the results. It uses the items that the file declares.

```cobol
MOVE "path length difference" TO label-text.
CALL "rm_outdoorsound_path_length_difference"
    USING BY VALUE source-height receiver-height far-distance
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "specular cosine" TO label-text.
CALL "rm_outdoorsound_specular_cos_angle"
    USING BY VALUE source-height receiver-height far-distance
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
CALL "rm_outdoorsound_delany_bazley_impedance"
    USING BY VALUE frequency flow-resistivity
          BY REFERENCE rm-outdoorsound-complex rm-error-detail
    RETURNING call-status END-CALL.
MOVE "impedance" TO label-text.
PERFORM check-status.
MOVE rm-complex-re TO shown.
DISPLAY "impedance real " FUNCTION TRIM(shown).
MOVE rm-complex-im TO shown.
DISPLAY "impedance imaginary " FUNCTION TRIM(shown).
CALL "rm_outdoorsound_plane_wave_reflection_coefficient"
    USING BY REFERENCE rm-outdoorsound-complex
          BY VALUE cos-angle
          BY REFERENCE reflection-value rm-error-detail
    RETURNING call-status END-CALL.
MOVE "reflection" TO label-text.
PERFORM check-status.
MOVE reflection-re TO shown.
DISPLAY "reflection real " FUNCTION TRIM(shown).
CALL "rm_outdoorsound_two_ray_excess_attenuation"
    USING BY VALUE source-height receiver-height far-distance wavenumber
          BY REFERENCE reflection-value result rm-error-detail
    RETURNING call-status END-CALL.
MOVE "two ray dB" TO label-text.
PERFORM show-result.
```

```text
path length difference 0.0599
specular cosine 0.0349
impedance real 1.4829
impedance imaginary -0.6843
reflection real -0.1057
two ray dB 2.4003
```

**Example: barrier.** This part of `example/functions.cob` calls the functions of the group and prints the results. It uses the items that the file declares.

```cobol
MOVE "barrier path difference" TO label-text.
CALL "rm_outdoorsound_barrier_path_difference"
    USING BY REFERENCE source-point edge-point receiver-point
          result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "fresnel number" TO label-text.
CALL "rm_outdoorsound_fresnel_number"
    USING BY VALUE path-difference wavelength
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "barrier dB" TO label-text.
CALL "rm_outdoorsound_barrier_attenuation"
    USING BY VALUE path-difference wavelength c2 c3 meteorological-factor
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "kurze anderson dB" TO label-text.
CALL "rm_outdoorsound_kurze_anderson_attenuation"
    USING BY VALUE kurze-input BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
```

```text
barrier path difference 0.3252
fresnel number 2.9154
barrier dB 19.5647
kurze anderson dB 16.0065
```

**Example: weather and rays.** This part of `example/functions.cob` calls the functions of the group and prints the results. It uses the items that the file declares.

```cobol
MOVE "ray radius m" TO label-text.
CALL "rm_outdoorsound_ray_radius_of_curvature"
    USING BY VALUE sound-speed gradient zero-gradient
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "ray height m" TO label-text.
CALL "rm_outdoorsound_ray_height"
    USING BY VALUE sound-speed gradient launch-angle ray-distance
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "shadow zone m" TO label-text.
CALL "rm_outdoorsound_shadow_zone_distance"
    USING BY VALUE source-height receiver-height sound-speed gradient
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "weather correction dB" TO label-text.
CALL "rm_outdoorsound_meteorological_correction"
    USING BY VALUE kurze-input source-height receiver-height far-distance
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
```

```text
ray radius m 3400.0000
ray height m 6.4809
shadow zone m 217.5857
weather correction dB 1.3000
```

**Example: levels.** This part of `example/functions.cob` calls the functions of the group and prints the results. It uses the items that the file declares.

```cobol
MOVE 20 TO loss-item(1).
MOVE 1 TO loss-item(2).
MOVE 3 TO loss-item(3).
MOVE "receiver level dB" TO label-text.
CALL "rm_outdoorsound_receiver_level"
    USING BY VALUE power-level directivity-correction
          BY REFERENCE loss-list
          BY VALUE list-count
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE 60 TO band-level(1).
MOVE 65 TO band-level(2).
MOVE 70 TO band-level(3).
MOVE -26.2 TO correction(1).
MOVE -16.1 TO correction(2).
MOVE -8.6 TO correction(3).
MOVE "a weighted level dB" TO label-text.
CALL "rm_outdoorsound_a_weighted_level"
    USING BY REFERENCE band-levels
          BY VALUE list-count
          BY REFERENCE corrections
          BY VALUE list-count
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
MOVE "ground alternative dB" TO label-text.
CALL "rm_outdoorsound_ground_attenuation_alternative"
    USING BY VALUE receiver-height far-distance
          BY REFERENCE result rm-error-detail
    RETURNING call-status END-CALL.
PERFORM show-result.
```

```text
receiver level dB 76.0000
a weighted level dB 61.6447
ground alternative dB 4.2000
```

## Tests

`tools/gate.sh` builds each file of `cobol/tests/` with the command above plus `-Wall`, and runs it
against `target/release/libricemath_outdoor_sound_capi.a`. `cobc` (GnuCOBOL 3 or later) is required; a
missing `cobc` stops the gate. The replay test prints the number of result rows that it compared, 1915, and says that the bits are equal.

### Notes

Always read the note of each result. The low byte of `rm-u-note` is the kind
(`rm-note-near-limit`, `rm-note-unavailable`); the rest divided by 256 is the 1-based input that
caused it. `CALL "rm_outdoor_sound_note_text" USING BY VALUE rm-u-note RETURNING note-ptr` gives the
text. `example/notes.cob` shows a valid result with a `near_limit` note, a core error and a bad
standard deviation.

The plain calls do not change: their signatures, types, errors and result bits stay as before.

## Release notes

**COBOL 0.1.2, 2026-12-25**

- The COBOL page now describes every function of the library, in double and single precision.
- It says which number helpers of the Rust crate are not in COBOL.

## Help

Report a problem or ask a question at [the issue tracker](https://github.com/ricemath/ricemath-outdoor-sound/issues).

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
