# Excel add-in

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This add-in gives Excel the sound functions of the library. You can estimate how much sound reaches a place outdoors. You write a formula in a cell, for example `=OUTDOORSOUND.POINT_SOURCE_LEVEL(100, 1, 10)`, and Excel shows the result. The functions cover the loss in air, the effect of the ground, the effect of a wall, and the spread of sound from a source. All numbers come from the Rust library through a WebAssembly module. Excel does not do the calculation itself.

## Status

Nothing is published. The add-in is not in AppSource and not on npm. The build and sideload steps below are owner steps. A native XLL add-in for desktop Excel follows later and is not part of this page.

## Install

These steps are owner steps. The gate does not run them.

1. Build the module: `cargo build --offline --locked --release --target wasm32-unknown-unknown -p ricemath-outdoor-sound-wasm`.
2. Build the add-in files: `node excel/tools/addin.mjs build target/excel/dist`.
3. Serve the folder `target/excel/dist` over HTTPS on `localhost:3000`. The URLs in `manifest.xml` are placeholders. Replace them with your own URLs.
4. In Excel, choose Insert > Add-ins > Upload My Add-in. Choose `excel/manifest.xml`.
5. The online check `office-addin-manifest validate` is an owner check. The gate does not run it.

## Quick start

Type these formulas in cells. The namespace is `OUTDOORSOUND`.

```text
=OUTDOORSOUND.POINT_SOURCE_LEVEL(100, 1, 10)
69.0079013598
=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(-1)
#NUM!
```

The first formula gives the level at 10 m from a source of 100 dB with a directivity factor of 1. The second input is not valid: the temperature must be greater than 0. Excel shows `#NUM!`. Point at the cell to read the message `temperature: must be greater than 0`.

## Functions

The namespace is `OUTDOORSOUND`. All functions use double precision only. A range input holds the cells row by row. A function with a complex result fills one row of two cells: the real part, then the imaginary part.

| Excel name | Arguments | Rust function | Purpose |
|---|---|---|---|
| `OUTDOORSOUND.SATURATION_PRESSURE_RATIO` | temperature | `saturation_pressure_ratio` | Saturation vapour pressure divided by the reference pressure Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR` | relativeHumidity, temperature, pressure | `molar_concentration_water_vapour` | Molar concentration of water vapour in air, in percent |
| `OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN` | molarConcentration, pressure | `relaxation_frequency_oxygen` | Relaxation frequency of oxygen Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN` | molarConcentration, temperature, pressure | `relaxation_frequency_nitrogen` | Relaxation frequency of nitrogen Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `OUTDOORSOUND.ATTENUATION_COEFFICIENT` | frequency, temperature, relativeHumidity, pressure | `attenuation_coefficient` | Atmospheric absorption coefficient of pure tones Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `OUTDOORSOUND.BARRIER_PATH_DIFFERENCE` | source, edge, receiver | `barrier_path_difference` | Path difference over a barrier edge in a vertical plane |
| `OUTDOORSOUND.FRESNEL_NUMBER` | pathDifference, wavelength | `fresnel_number` | Fresnel number of a barrier path |
| `OUTDOORSOUND.BARRIER_ATTENUATION` | pathDifference, wavelength, c2, c3, meteorologicalFactor | `barrier_attenuation` | Barrier attenuation of a path |
| `OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION` | fresnelNumber | `kurze_anderson_attenuation` | Barrier attenuation by the Kurze-Anderson formula |
| `OUTDOORSOUND.RECEIVER_LEVEL` | soundPowerLevel, directivityCorrection, attenuations | `receiver_level` | Sound level at the receiver from the power level and the attenuations |
| `OUTDOORSOUND.METEOROLOGICAL_CORRECTION` | c0, sourceHeight, receiverHeight, distance | `meteorological_correction` | Meteorological correction for a path Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| `OUTDOORSOUND.A_WEIGHTED_LEVEL` | bandLevels, aCorrections | `a_weighted_level` | A-weighted level from band levels |
| `OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE` | meanHeight, distance | `ground_attenuation_alternative` | Alternative ground attenuation |
| `OUTDOORSOUND.PATH_LENGTH_DIFFERENCE` | sourceHeight, receiverHeight, distance | `path_length_difference` | Path length difference of the reflected and the direct ray |
| `OUTDOORSOUND.SPECULAR_COS_ANGLE` | sourceHeight, receiverHeight, distance | `specular_cos_angle` | Cosine of the angle of the specular ray |
| `OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION` | sourceHeight, receiverHeight, distance, wavenumber, reflection | `two_ray_excess_attenuation` | Excess attenuation of the two-ray ground model |
| `OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE` | frequency, flowResistivity | `delany_bazley_impedance` | Normalised surface impedance of the Delany-Bazley model |
| `OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT` | impedance, cosAngle | `plane_wave_reflection_coefficient` | Plane wave reflection coefficient of a surface |
| `OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE` | soundSpeed, gradient, launchAngle | `ray_radius_of_curvature` | Radius of curvature of a ray in a linear sound speed profile |
| `OUTDOORSOUND.RAY_HEIGHT` | soundSpeed, gradient, launchAngle, distance | `ray_height` | Height of a ray at a distance |
| `OUTDOORSOUND.SHADOW_ZONE_DISTANCE` | sourceHeight, receiverHeight, soundSpeed, gradient | `shadow_zone_distance` | Distance to the start of the shadow zone |
| `OUTDOORSOUND.POINT_SOURCE_LEVEL` | soundPowerLevel, directivityFactor, distance | `point_source_level` | Level of a point source at a distance |
| `OUTDOORSOUND.DIVERGENCE_BETWEEN` | referenceDistance, distance | `divergence_between` | Level change from spherical spreading between two distances |
| `OUTDOORSOUND.LINE_SOURCE_LEVEL` | soundPowerLevel, distance | `line_source_level` | Level of an infinite line source at a distance |
| `OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL` | soundPowerLevel, distance, start, end | `finite_line_source_level` | Level of a finite line source at a distance |

### `OUTDOORSOUND.SATURATION_PRESSURE_RATIO`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Call:** `=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(temperature)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `temperature` | number | K | Air temperature in K | finite and greater than 0 |

**Result:** Ratio of pressures, dimensionless.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(293.15)
0.0230607495976
```

**Method:** The add-in calls the Rust function `saturation_pressure_ratio` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR`
**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Call:** `=OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR(relativeHumidity, temperature, pressure)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `relativeHumidity` | number | percent | Relative humidity in percent | from 0 to 100 |
| `temperature` | number | K | Air temperature in K | finite and greater than 0 |
| `pressure` | number | Pa | Ambient pressure in Pa | finite and greater than 0 |

**Result:** Molar concentration in percent.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR(50, 293.15, 101325)
1.15303747988
```

**Method:** The add-in calls the Rust function `molar_concentration_water_vapour` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `=OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN(molarConcentration, pressure)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molarConcentration` | number | percent | Molar concentration of water vapour in percent | finite and at least 0 |
| `pressure` | number | Pa | Ambient pressure in Pa | finite and greater than 0 |

**Result:** Relaxation frequency in Hz.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN(1.2, 101325)
37199.1099937
```

**Method:** The add-in calls the Rust function `relaxation_frequency_oxygen` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `=OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN(molarConcentration, temperature, pressure)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molarConcentration` | number | percent | Molar concentration of water vapour in percent | finite and at least 0 |
| `temperature` | number | K | Air temperature in K | finite and greater than 0 |
| `pressure` | number | Pa | Ambient pressure in Pa | finite and greater than 0 |

**Result:** Relaxation frequency in Hz.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN(1.2, 293.15, 101325)
345
```

**Method:** The add-in calls the Rust function `relaxation_frequency_nitrogen` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.ATTENUATION_COEFFICIENT`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Call:** `=OUTDOORSOUND.ATTENUATION_COEFFICIENT(frequency, temperature, relativeHumidity, pressure)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | number | Hz | Frequency in Hz | finite and greater than 0 |
| `temperature` | number | K | Air temperature in K | finite and greater than 0 |
| `relativeHumidity` | number | percent | Relative humidity in percent | from 0 to 100 |
| `pressure` | number | Pa | Ambient pressure in Pa | finite and greater than 0 |

**Result:** Attenuation coefficient in dB/m.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.ATTENUATION_COEFFICIENT(1000, 293.15, 50, 101.325)
0.163901420102
```

**Method:** The add-in calls the Rust function `attenuation_coefficient` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.BARRIER_PATH_DIFFERENCE`
**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Call:** `=OUTDOORSOUND.BARRIER_PATH_DIFFERENCE(source, edge, receiver)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source` | range | m | Source point as a range of x and y in m | none |
| `edge` | range | m | Edge point as a range of x and y in m | none |
| `receiver` | range | m | Receiver point as a range of x and y in m | none |

**Result:** Path difference in m.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.BARRIER_PATH_DIFFERENCE({0,1}, {10,5}, {30,1.5})
1.07010374116
```

**Method:** The add-in calls the Rust function `barrier_path_difference` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.FRESNEL_NUMBER`
**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Call:** `=OUTDOORSOUND.FRESNEL_NUMBER(pathDifference, wavelength)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `pathDifference` | number | m | Path difference in m | finite |
| `wavelength` | number | m | Wavelength in m | finite and greater than 0 |

**Result:** Fresnel number, dimensionless.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.FRESNEL_NUMBER(0.5, 0.343)
2.91545189504
```

**Method:** The add-in calls the Rust function `fresnel_number` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.BARRIER_ATTENUATION`
**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Call:** `=OUTDOORSOUND.BARRIER_ATTENUATION(pathDifference, wavelength, c2, c3, meteorologicalFactor)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `pathDifference` | number | m | Path difference in m | finite |
| `wavelength` | number | m | Wavelength in m | finite and greater than 0 |
| `c2` | number | none | Coefficient C2 | finite |
| `c3` | number | none | Coefficient C3 | finite |
| `meteorologicalFactor` | number | none | Meteorological factor | finite |

**Result:** Attenuation in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.BARRIER_ATTENUATION(0.5, 0.343, 20, 40, 1)
30.6788165927
```

**Method:** The add-in calls the Rust function `barrier_attenuation` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION`
**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Call:** `=OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION(fresnelNumber)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `fresnelNumber` | number | none | Fresnel number | finite |

**Result:** Attenuation in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION(1)
13.0973090728
```

**Method:** The add-in calls the Rust function `kurze_anderson_attenuation` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.RECEIVER_LEVEL`
**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Call:** `=OUTDOORSOUND.RECEIVER_LEVEL(soundPowerLevel, directivityCorrection, attenuations)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundPowerLevel` | number | dB | Sound power level in dB | finite |
| `directivityCorrection` | number | dB | Directivity correction in dB | finite |
| `attenuations` | range | dB | Attenuations in dB as a range | finite |

**Result:** Level in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.RECEIVER_LEVEL(100, 0, {3,2,1})
94
```

**Method:** The add-in calls the Rust function `receiver_level` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.METEOROLOGICAL_CORRECTION`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).
**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Call:** `=OUTDOORSOUND.METEOROLOGICAL_CORRECTION(c0, sourceHeight, receiverHeight, distance)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `c0` | number | dB | Coefficient C0 in dB | finite and at least 0 |
| `sourceHeight` | number | m | Source height in m | finite and at least 0 |
| `receiverHeight` | number | m | Receiver height in m | finite and at least 0 |
| `distance` | number | m | Horizontal distance in m | finite and greater than 0 |

**Result:** Correction in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.METEOROLOGICAL_CORRECTION(2, 1.5, 1.5, 100)
1.4
```

**Method:** The add-in calls the Rust function `meteorological_correction` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.A_WEIGHTED_LEVEL`
**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Call:** `=OUTDOORSOUND.A_WEIGHTED_LEVEL(bandLevels, aCorrections)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `bandLevels` | range | dB | Band levels in dB as a range | finite |
| `aCorrections` | range | dB | A-weighting corrections in dB as a range of the same size | finite |

**Result:** Level in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.A_WEIGHTED_LEVEL({60,65,70}, {-26.2,-16.1,-8.6})
61.6447414657
```

**Method:** The add-in calls the Rust function `a_weighted_level` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE`
**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Call:** `=OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE(meanHeight, distance)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `meanHeight` | number | m | Mean height in m | finite and at least 0 |
| `distance` | number | m | Distance in m | finite and greater than 0 |

**Result:** Attenuation in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE(1.5, 100)
4.2
```

**Method:** The add-in calls the Rust function `ground_attenuation_alternative` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.PATH_LENGTH_DIFFERENCE`
**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Call:** `=OUTDOORSOUND.PATH_LENGTH_DIFFERENCE(sourceHeight, receiverHeight, distance)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sourceHeight` | number | m | Source height in m | finite and at least 0 |
| `receiverHeight` | number | m | Receiver height in m | finite and at least 0 |
| `distance` | number | m | Horizontal distance in m | finite and greater than 0 |

**Result:** Length difference in m.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.PATH_LENGTH_DIFFERENCE(1, 1.5, 100)
0.0299951265252
```

**Method:** The add-in calls the Rust function `path_length_difference` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.SPECULAR_COS_ANGLE`
**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Call:** `=OUTDOORSOUND.SPECULAR_COS_ANGLE(sourceHeight, receiverHeight, distance)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sourceHeight` | number | m | Source height in m | finite and at least 0 |
| `receiverHeight` | number | m | Receiver height in m | finite and at least 0 |
| `distance` | number | m | Horizontal distance in m | finite and greater than 0 |

**Result:** Cosine, dimensionless.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.SPECULAR_COS_ANGLE(1, 1.5, 100)
0.0249921911602
```

**Method:** The add-in calls the Rust function `specular_cos_angle` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION`
**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Call:** `=OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION(sourceHeight, receiverHeight, distance, wavenumber, reflection)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sourceHeight` | number | m | Source height in m | finite and at least 0 |
| `receiverHeight` | number | m | Receiver height in m | finite and at least 0 |
| `distance` | number | m | Horizontal distance in m | finite and greater than 0 |
| `wavenumber` | number | rad/m | Wavenumber in rad/m | finite and greater than 0 |
| `reflection` | range | none | Reflection coefficient as a range of real and imaginary part | none |

**Result:** Excess attenuation in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION(1, 1.5, 100, 18.5, {0.5,0.1})
-3.45349989216
```

**Method:** The add-in calls the Rust function `two_ray_excess_attenuation` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE`
**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Call:** `=OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE(frequency, flowResistivity)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | number | Hz | Frequency in Hz | finite and greater than 0 |
| `flowResistivity` | number | Pa s/m2 | Flow resistivity in Pa s/m2 | finite and greater than 0 |

**Result:** One row: real part, imaginary part, dimensionless. The result fills one row of two cells.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE(1000, 20000)
1.48290126744, -0.684382440656
```

**Method:** The add-in calls the Rust function `delany_bazley_impedance` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT`
**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Call:** `=OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT(impedance, cosAngle)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `impedance` | range | none | Normalised impedance as a range of real and imaginary part | none |
| `cosAngle` | number | none | Cosine of the angle | from 0 to 1 |

**Result:** One row: real part, imaginary part, dimensionless. The result fills one row of two cells.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT({1.48,-0.68}, 0.5)
-0.10715194706, -0.216340035632
```

**Method:** The add-in calls the Rust function `plane_wave_reflection_coefficient` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE`
**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Call:** `=OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE(soundSpeed, gradient, launchAngle)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundSpeed` | number | m/s | Sound speed in m/s | finite and greater than 0 |
| `gradient` | number | 1/s | Sound speed gradient in 1/s | finite |
| `launchAngle` | number | rad | Launch angle in rad | finite |

**Result:** Radius in m.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE(340, 0.1, 0.1)
3417.07112256
```

**Method:** The add-in calls the Rust function `ray_radius_of_curvature` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.RAY_HEIGHT`
**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Call:** `=OUTDOORSOUND.RAY_HEIGHT(soundSpeed, gradient, launchAngle, distance)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundSpeed` | number | m/s | Sound speed in m/s | finite and greater than 0 |
| `gradient` | number | 1/s | Sound speed gradient in 1/s | finite |
| `launchAngle` | number | rad | Launch angle in rad | finite |
| `distance` | number | m | Horizontal distance in m | finite |

**Result:** Height in m.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.RAY_HEIGHT(340, 0.1, 0.1, 50)
4.64591235404
```

**Method:** The add-in calls the Rust function `ray_height` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.SHADOW_ZONE_DISTANCE`
**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Call:** `=OUTDOORSOUND.SHADOW_ZONE_DISTANCE(sourceHeight, receiverHeight, soundSpeed, gradient)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sourceHeight` | number | m | Source height in m | finite and at least 0 |
| `receiverHeight` | number | m | Receiver height in m | finite and at least 0 |
| `soundSpeed` | number | m/s | Sound speed in m/s | finite and greater than 0 |
| `gradient` | number | 1/s | Sound speed gradient in 1/s | finite |

**Result:** Distance in m.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.SHADOW_ZONE_DISTANCE(2, 1.5, 340, -0.1)
217.585796387
```

**Method:** The add-in calls the Rust function `shadow_zone_distance` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.POINT_SOURCE_LEVEL`
**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Call:** `=OUTDOORSOUND.POINT_SOURCE_LEVEL(soundPowerLevel, directivityFactor, distance)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundPowerLevel` | number | dB | Sound power level in dB | finite |
| `directivityFactor` | number | none | Directivity factor | finite and greater than 0 |
| `distance` | number | m | Distance in m | finite and greater than 0 |

**Result:** Level in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.POINT_SOURCE_LEVEL(100, 1, 10)
69.0079013598
```

**Method:** The add-in calls the Rust function `point_source_level` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.DIVERGENCE_BETWEEN`
**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Call:** `=OUTDOORSOUND.DIVERGENCE_BETWEEN(referenceDistance, distance)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `referenceDistance` | number | m | Reference distance in m | finite and greater than 0 |
| `distance` | number | m | Distance in m | finite and greater than 0 |

**Result:** Level change in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.DIVERGENCE_BETWEEN(10, 20)
6.02059991328
```

**Method:** The add-in calls the Rust function `divergence_between` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.LINE_SOURCE_LEVEL`
**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Call:** `=OUTDOORSOUND.LINE_SOURCE_LEVEL(soundPowerLevel, distance)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundPowerLevel` | number | dB | Sound power level per length in dB | finite |
| `distance` | number | m | Distance in m | finite and greater than 0 |

**Result:** Level in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.LINE_SOURCE_LEVEL(100, 10)
83.9794000867
```

**Method:** The add-in calls the Rust function `line_source_level` through the WebAssembly module, in double precision.

### `OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL`
**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Call:** `=OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL(soundPowerLevel, distance, start, end)`

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `soundPowerLevel` | number | dB | Sound power level per length in dB | finite |
| `distance` | number | m | Distance in m | finite and greater than 0 |
| `start` | number | m | Start of the line in m | finite |
| `end` | number | m | End of the line in m | finite and greater than start |

**Result:** Level in dB.

**Errors:** `#NUM!` when an input is outside its limit (fix: use a value in the limit shown above; the hover text names the input). `#VALUE!` when the module reports a bad call (fix: check the number and the shape of the arguments).

**Example:**

```text
=OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL(100, 10, -20, 20)
82.4602609306
```

**Method:** The add-in calls the Rust function `finite_line_source_level` through the WebAssembly module, in double precision.

## Errors

| Excel shows | Cause | Fix |
|---|---|---|
| `#NUM!` | An input is outside its limit, or the function has no value for the input. | Use a value inside the limit of the input. The hover text names the input and the reason. |
| `#VALUE!` | The module reports a bad call, or another error kind. | Check the number and the shape of the arguments. |
| `#N/A` | The add-in reserves this code. No function gives it today. | Not applicable. |

The low byte of the module status gives the kind. Kinds 1 (invalid input) and 2 (no value) give `#NUM!`. Other kinds give `#VALUE!`. The hover message holds the name of the input and the reason from the module, for example `temperature: must be greater than 0`.

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

## Number types

The add-in uses double precision (`f64`) only. It has no single precision functions. A cell with text or an empty cell is not a number: Excel itself shows `#VALUE!` before the add-in runs.

## Accuracy

Each result is bit for bit the result of the Rust function in double precision. The tests of the add-in compare the add-in functions with the module. The module is checked with the reference values of the library. The example below shows 12 significant digits.

## Numbers with an uncertainty

Add `_U` to the name of a function to give each input a standard deviation. The plain formula does not change. The same name cannot take both forms: a cell holds one number, and a result with a standard deviation has more than one cell, so the name with `_U` is a separate function.

| Plain formula | Result | Formula with a standard deviation | Result |
|---|---|---|---|
| `=OUTDOORSOUND.POINT_SOURCE_LEVEL(100, 1, 10)` | 69.0079013598 | `=OUTDOORSOUND.POINT_SOURCE_LEVEL_U(100, 1, 10, 1, 0, 0.5)` | one row: 69.0079013598, 1.0902346981, and an empty note |

The arguments of a `_U` function are the inputs in the order of the plain function, then one standard deviation for each input in the same order. A standard deviation has the unit of its input. For a temperature it is a difference. An empty standard deviation cell counts as 0, which is an exact input. An input that is a range of cells (a point, or a complex number as two cells) has a range of the same shape for its standard deviations.

The result is a row of three cells: the value, the standard deviation of the value, and a note. The value has the same bits as the plain function. The note is empty, or it holds the text `near_limit:` and the name of the input when the input, plus or minus 2 standard deviations, leaves its range. The result is then complete: the warning is not a failure. A function with a complex result gives two rows, the real part and then the imaginary part. An output that is not available at the point has `#N/A` in the first two cells and the reason in the note cell. When no output is available, the formula shows `#N/A`.

A standard deviation that is negative, infinite or not a number, and a nominal value outside its range, are errors of bad input. The existing formulas do not change: no name, argument or result of a plain function is different.

The functions are: `OUTDOORSOUND.SATURATION_PRESSURE_RATIO_U`, `OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR_U`, `OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN_U`, `OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN_U`, `OUTDOORSOUND.ATTENUATION_COEFFICIENT_U`, `OUTDOORSOUND.BARRIER_PATH_DIFFERENCE_U`, `OUTDOORSOUND.FRESNEL_NUMBER_U`, `OUTDOORSOUND.BARRIER_ATTENUATION_U`, `OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION_U`, `OUTDOORSOUND.METEOROLOGICAL_CORRECTION_U`, `OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE_U`, `OUTDOORSOUND.PATH_LENGTH_DIFFERENCE_U`, `OUTDOORSOUND.SPECULAR_COS_ANGLE_U`, `OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION_U`, `OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE_U`, `OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT_U`, `OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE_U`, `OUTDOORSOUND.RAY_HEIGHT_U`, `OUTDOORSOUND.SHADOW_ZONE_DISTANCE_U`, `OUTDOORSOUND.POINT_SOURCE_LEVEL_U`, `OUTDOORSOUND.DIVERGENCE_BETWEEN_U`, `OUTDOORSOUND.LINE_SOURCE_LEVEL_U`, `OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL_U`.

In this add-in the functions `OUTDOORSOUND.RECEIVER_LEVEL` and `OUTDOORSOUND.A_WEIGHTED_LEVEL` have no `_U` function: they take arrays of samples, which are not in scope of the uncertain calls (see `docs/uncertainty-scope.md`). The batch functions and the helpers of the Rust crate are not in Excel today, so they have no `_U` function either.

The add-in shows the reason of an error in the text of the error, where Excel can show it.

## Release notes

Release 0.1: the first version. 25 functions and 23 functions with `_U` at the end. Not published.

## Help

Write to the maintainers at https://justanyone.com. The owner steps for the build are in the Install section. The next sections hold the technical details.

## Technical notes

### How it works

The page `excel/src/functions.html` is the shared runtime. It loads the WebAssembly module, calls `setEngine`, and associates every function name with its TypeScript function. The file `excel/generated/functions.json` is generated from the JSDoc of `excel/src/functions.ts`. The Rust code is the library: the wasm crate `wasm/` calls the C library in `capi/`, which calls the core crate. The wrapper `wasm/js/outdoor-sound.js` loads the module. See [the WebAssembly page](wasm.md).

### Lint and tests

The gate runs these steps for the add-in: `node excel/tools/addin.mjs functions-json --check`, `tsc -p excel/tsconfig.json --noEmit`, eslint and prettier with no warnings, `node excel/tools/addin.mjs check-manifest`, the Node tests `node --experimental-strip-types --test excel/tests/*.test.ts` and the add-in build. The host tools are in a prefix: `npm install --prefix ~/.local/share/ricemath-js-tools typescript eslint typescript-eslint prettier @types/node`. A lint exception needs the syntax that `tools/lint/` documents. A comment `eslint-disable` is not allowed in `excel/`.

The test `excel/tests/docs.test.ts` runs the example with the module in `RICEMATH_OUTDOOR_SOUND_WASM`. It compares the output with the block after the marker below. It checks that the `ts` block equals the source, and that this page names every function of `functions.json`.

### Example

The file `excel/examples/example.ts` takes the path of the `.wasm` file as its first argument. It prints a small table as an Excel user sees it.

<!-- expected output of excel/examples/example.ts -->
```text
=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(293.15) = 0.0230607495976
=OUTDOORSOUND.ATTENUATION_COEFFICIENT(1000, 293.15, 50, 101.325) = 0.163901420102
=OUTDOORSOUND.FRESNEL_NUMBER(0.5, 0.343) = 2.91545189504
=OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION(1) = 13.0973090728
=OUTDOORSOUND.POINT_SOURCE_LEVEL(100, 1, 10) = 69.0079013598
=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(-1) = #NUM!  (hover: temperature: must be greater than 0)
=OUTDOORSOUND.UNKNOWN_CALL() = #VALUE!  (hover: bad_call (name): unknown function unknown)
```

The source:

```ts
//! Prints the cells of a small worksheet as an Excel user sees them.
import { readFileSync } from "node:fs";
import { load } from "../../wasm/js/outdoor-sound.js";
import { call, setEngine } from "../src/engine.ts";
import {
  attenuationCoefficient,
  fresnelNumber,
  kurzeAndersonAttenuation,
  pointSourceLevel,
  saturationPressureRatio,
} from "../src/functions.ts";

const path = process.argv[2];
if (path === undefined) {
  throw new Error("usage: example.ts <path of the .wasm file>");
}
const module = await load(readFileSync(path));
setEngine(module);

/** Shows a number with 12 significant digits. */
const show = (value: number): string => String(Number(value.toPrecision(12)));

/** One cell: the formula and its value, or the error that Excel shows. */
function cell(formula: string, evaluate: () => number): void {
  try {
    console.log(`${formula} = ${show(evaluate())}`);
  } catch (error) {
    const text = error instanceof Error ? error.message : String(error);
    const code = text.split(" ")[0] ?? "";
    console.log(`${formula} = ${code}  (hover: ${text.slice(code.length + 1)})`);
  }
}

cell("=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(293.15)", () => saturationPressureRatio(293.15));
cell("=OUTDOORSOUND.ATTENUATION_COEFFICIENT(1000, 293.15, 50, 101.325)", () =>
  attenuationCoefficient(1000, 293.15, 50, 101.325),
);
cell("=OUTDOORSOUND.FRESNEL_NUMBER(0.5, 0.343)", () => fresnelNumber(0.5, 0.343));
cell("=OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION(1)", () => kurzeAndersonAttenuation(1));
cell("=OUTDOORSOUND.POINT_SOURCE_LEVEL(100, 1, 10)", () => pointSourceLevel(100, 1, 10));
cell("=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(-1)", () => saturationPressureRatio(-1));
cell("=OUTDOORSOUND.UNKNOWN_CALL()", () => call(() => module.f64.call("unknown", [])[0] ?? 0));
```

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
