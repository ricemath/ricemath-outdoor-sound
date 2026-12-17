# Excel XLL for outdoor sound

**Languages:** [Rust](../README.md) | [C](c-api.md) | [JavaScript and WebAssembly](wasm.md) | Excel XLL

The XLL is an Excel add-in file. It gives Excel 25 functions to estimate how much sound reaches a place outdoors: air absorption, barriers, ground, reflection, ray bending and spreading. Each function is a cell formula. The names start with `OUTDOORSOUND.`. The add-in is not signed and not published.

Use 64-bit Excel for Windows. If you use the Office.js add-in, do not load the XLL too: the two use the same names `OUTDOORSOUND.<ID>`, so load only one. The XLL runs on the Windows desktop only, needs no web server and is faster on large sheets.

## Install

These steps are for the owner of the computer.

1. Build the file (see Technical notes). The output is `target/xll/ricemath_outdoorsound.xll`.
2. Copy the file to a trusted folder.
3. The add-in is never signed (owner decision D55). Right-click the file, choose Properties, tick Unblock, then choose OK.
4. In Excel, choose File > Options > Add-ins. In the Manage box choose Excel Add-ins, then Go, then Browse. Choose the file.
5. Windows SmartScreen or Excel can show a warning for an unsigned add-in. Read the warning, then continue only if you trust the file.

The build has no signing step and no certificate placeholder.

## Quick start

Type these formulas in a cell. The values are checked by the test harness.

<!-- expected output of the XLL harness example -->
```text
OUTDOORSOUND.SATURATION_PRESSURE_RATIO(293.15) = 0.0230607495976
OUTDOORSOUND.FRESNEL_NUMBER(0.5, 0.25) = 4
OUTDOORSOUND.DIVERGENCE_BETWEEN(1, 100) = 40
OUTDOORSOUND.SATURATION_PRESSURE_RATIO(-5) = #NUM!
```

The last line is an error case: a temperature below zero gives `#NUM!`.

## Functions

| Excel name | C function | Arguments |
| --- | --- | --- |
| `OUTDOORSOUND.SATURATION_PRESSURE_RATIO` | `rm_outdoorsound_saturation_pressure_ratio` | `temperature` |
| `OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR` | `rm_outdoorsound_molar_concentration_water_vapour` | `relativeHumidity,temperature,pressure` |
| `OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN` | `rm_outdoorsound_relaxation_frequency_oxygen` | `molarConcentration,pressure` |
| `OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN` | `rm_outdoorsound_relaxation_frequency_nitrogen` | `molarConcentration,temperature,pressure` |
| `OUTDOORSOUND.ATTENUATION_COEFFICIENT` | `rm_outdoorsound_attenuation_coefficient` | `frequency,temperature,relativeHumidity,pressure` |
| `OUTDOORSOUND.BARRIER_PATH_DIFFERENCE` | `rm_outdoorsound_barrier_path_difference` | `source,edge,receiver` |
| `OUTDOORSOUND.FRESNEL_NUMBER` | `rm_outdoorsound_fresnel_number` | `pathDifference,wavelength` |
| `OUTDOORSOUND.BARRIER_ATTENUATION` | `rm_outdoorsound_barrier_attenuation` | `pathDifference,wavelength,c2,c3,meteorologicalFactor` |
| `OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION` | `rm_outdoorsound_kurze_anderson_attenuation` | `fresnelNumber` |
| `OUTDOORSOUND.RECEIVER_LEVEL` | `rm_outdoorsound_receiver_level` | `soundPowerLevel,directivityCorrection,attenuations` |
| `OUTDOORSOUND.METEOROLOGICAL_CORRECTION` | `rm_outdoorsound_meteorological_correction` | `c0,sourceHeight,receiverHeight,distance` |
| `OUTDOORSOUND.A_WEIGHTED_LEVEL` | `rm_outdoorsound_a_weighted_level` | `bandLevels,aCorrections` |
| `OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE` | `rm_outdoorsound_ground_attenuation_alternative` | `meanHeight,distance` |
| `OUTDOORSOUND.PATH_LENGTH_DIFFERENCE` | `rm_outdoorsound_path_length_difference` | `sourceHeight,receiverHeight,distance` |
| `OUTDOORSOUND.SPECULAR_COS_ANGLE` | `rm_outdoorsound_specular_cos_angle` | `sourceHeight,receiverHeight,distance` |
| `OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION` | `rm_outdoorsound_two_ray_excess_attenuation` | `sourceHeight,receiverHeight,distance,wavenumber,reflection` |
| `OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE` | `rm_outdoorsound_delany_bazley_impedance` | `frequency,flowResistivity` |
| `OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT` | `rm_outdoorsound_plane_wave_reflection_coefficient` | `impedance,cosAngle` |
| `OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE` | `rm_outdoorsound_ray_radius_of_curvature` | `soundSpeed,gradient,launchAngle` |
| `OUTDOORSOUND.RAY_HEIGHT` | `rm_outdoorsound_ray_height` | `soundSpeed,gradient,launchAngle,distance` |
| `OUTDOORSOUND.SHADOW_ZONE_DISTANCE` | `rm_outdoorsound_shadow_zone_distance` | `sourceHeight,receiverHeight,soundSpeed,gradient` |
| `OUTDOORSOUND.POINT_SOURCE_LEVEL` | `rm_outdoorsound_point_source_level` | `soundPowerLevel,directivityFactor,distance` |
| `OUTDOORSOUND.DIVERGENCE_BETWEEN` | `rm_outdoorsound_divergence_between` | `referenceDistance,distance` |
| `OUTDOORSOUND.LINE_SOURCE_LEVEL` | `rm_outdoorsound_line_source_level` | `soundPowerLevel,distance` |
| `OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL` | `rm_outdoorsound_finite_line_source_level` | `soundPowerLevel,distance,start,end` |

### `OUTDOORSOUND.SATURATION_PRESSURE_RATIO`

**In plain words:** Saturation vapour pressure divided by the reference pressure.

**Call:** `=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(temperature)`

**Inputs:** Temperature in K. Ratio of pressures, dimensionless.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `temperature` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.SATURATION_PRESSURE_RATIO(temperature)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_saturation_pressure_ratio` of the C library and does no other math.

### `OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR`

**In plain words:** Molar concentration of water vapour in percent.

**Call:** `=OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR(relativeHumidity, temperature, pressure)`

**Inputs:** Relative humidity in percent, temperature in K, pressure in Pa.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `relativeHumidity` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `temperature` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `pressure` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.MOLAR_CONCENTRATION_WATER_VAPOUR(relativeHumidity, temperature, pressure)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_molar_concentration_water_vapour` of the C library and does no other math.

### `OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN`

**In plain words:** Relaxation frequency of oxygen in Hz.

**Call:** `=OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN(molarConcentration, pressure)`

**Inputs:** Molar concentration of water vapour in percent, pressure in Pa.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molarConcentration` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `pressure` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.RELAXATION_FREQUENCY_OXYGEN(molarConcentration, pressure)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_relaxation_frequency_oxygen` of the C library and does no other math.

### `OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN`

**In plain words:** Relaxation frequency of nitrogen in Hz.

**Call:** `=OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN(molarConcentration, temperature, pressure)`

**Inputs:** Molar concentration of water vapour in percent, temperature in K, pressure in Pa.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molarConcentration` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `temperature` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `pressure` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.RELAXATION_FREQUENCY_NITROGEN(molarConcentration, temperature, pressure)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_relaxation_frequency_nitrogen` of the C library and does no other math.

### `OUTDOORSOUND.ATTENUATION_COEFFICIENT`

**In plain words:** Atmospheric attenuation coefficient in dB per m.

**Call:** `=OUTDOORSOUND.ATTENUATION_COEFFICIENT(frequency, temperature, relativeHumidity, pressure)`

**Inputs:** Frequency in Hz, temperature in K, relative humidity in percent, pressure in Pa.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `temperature` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `relativeHumidity` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `pressure` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.ATTENUATION_COEFFICIENT(frequency, temperature, relativeHumidity, pressure)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_attenuation_coefficient` of the C library and does no other math.

### `OUTDOORSOUND.BARRIER_PATH_DIFFERENCE`

**In plain words:** Path difference over a barrier edge in m.

**Call:** `=OUTDOORSOUND.BARRIER_PATH_DIFFERENCE(source, edge, receiver)`

**Inputs:** Source, edge and receiver are points x,y in m, each a row of 2 cells.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `edge` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `receiver` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.BARRIER_PATH_DIFFERENCE(source, edge, receiver)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_barrier_path_difference` of the C library and does no other math.

### `OUTDOORSOUND.FRESNEL_NUMBER`

**In plain words:** Fresnel number, dimensionless.

**Call:** `=OUTDOORSOUND.FRESNEL_NUMBER(pathDifference, wavelength)`

**Inputs:** Path difference in m, wavelength in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `pathDifference` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `wavelength` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.FRESNEL_NUMBER(pathDifference, wavelength)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_fresnel_number` of the C library and does no other math.

### `OUTDOORSOUND.BARRIER_ATTENUATION`

**In plain words:** Barrier attenuation in dB.

**Call:** `=OUTDOORSOUND.BARRIER_ATTENUATION(pathDifference, wavelength, c2, c3, meteorologicalFactor)`

**Inputs:** Path difference in m, wavelength in m, c2 and c3 and the meteorological factor dimensionless.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `pathDifference` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `wavelength` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `c2` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `c3` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `meteorologicalFactor` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.BARRIER_ATTENUATION(pathDifference, wavelength, c2, c3, meteorologicalFactor)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_barrier_attenuation` of the C library and does no other math.

### `OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION`

**In plain words:** Kurze and Anderson barrier attenuation in dB.

**Call:** `=OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION(fresnelNumber)`

**Inputs:** Fresnel number, dimensionless.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `fresnelNumber` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.KURZE_ANDERSON_ATTENUATION(fresnelNumber)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_kurze_anderson_attenuation` of the C library and does no other math.

### `OUTDOORSOUND.RECEIVER_LEVEL`

**In plain words:** Sound level at the receiver in dB.

**Call:** `=OUTDOORSOUND.RECEIVER_LEVEL(soundPowerLevel, directivityCorrection, attenuations)`

**Inputs:** Sound power level in dB, directivity correction in dB, attenuations in dB as one row.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundPowerLevel` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `directivityCorrection` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `attenuations` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.RECEIVER_LEVEL(soundPowerLevel, directivityCorrection, attenuations)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_receiver_level` of the C library and does no other math.

### `OUTDOORSOUND.METEOROLOGICAL_CORRECTION`

**In plain words:** Meteorological correction in dB.

**Call:** `=OUTDOORSOUND.METEOROLOGICAL_CORRECTION(c0, sourceHeight, receiverHeight, distance)`

**Inputs:** C0 in dB, heights in m, distance in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `c0` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `sourceHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `receiverHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.METEOROLOGICAL_CORRECTION(c0, sourceHeight, receiverHeight, distance)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_meteorological_correction` of the C library and does no other math.

### `OUTDOORSOUND.A_WEIGHTED_LEVEL`

**In plain words:** A-weighted level in dB.

**Call:** `=OUTDOORSOUND.A_WEIGHTED_LEVEL(bandLevels, aCorrections)`

**Inputs:** Band levels in dB and A corrections in dB, each one row of equal length.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `bandLevels` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `aCorrections` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.A_WEIGHTED_LEVEL(bandLevels, aCorrections)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_a_weighted_level` of the C library and does no other math.

### `OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE`

**In plain words:** Alternative ground attenuation in dB.

**Call:** `=OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE(meanHeight, distance)`

**Inputs:** Mean height in m, distance in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `meanHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.GROUND_ATTENUATION_ALTERNATIVE(meanHeight, distance)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_ground_attenuation_alternative` of the C library and does no other math.

### `OUTDOORSOUND.PATH_LENGTH_DIFFERENCE`

**In plain words:** Path length difference of the reflected ray in m.

**Call:** `=OUTDOORSOUND.PATH_LENGTH_DIFFERENCE(sourceHeight, receiverHeight, distance)`

**Inputs:** Heights in m, distance in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sourceHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `receiverHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.PATH_LENGTH_DIFFERENCE(sourceHeight, receiverHeight, distance)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_path_length_difference` of the C library and does no other math.

### `OUTDOORSOUND.SPECULAR_COS_ANGLE`

**In plain words:** Cosine of the specular reflection angle, dimensionless.

**Call:** `=OUTDOORSOUND.SPECULAR_COS_ANGLE(sourceHeight, receiverHeight, distance)`

**Inputs:** Heights in m, distance in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sourceHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `receiverHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.SPECULAR_COS_ANGLE(sourceHeight, receiverHeight, distance)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_specular_cos_angle` of the C library and does no other math.

### `OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION`

**In plain words:** Two-ray excess attenuation in dB.

**Call:** `=OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION(sourceHeight, receiverHeight, distance, wavenumber, reflection)`

**Inputs:** Heights in m, distance in m, wavenumber in rad per m, reflection coefficient as one row re,im.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sourceHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `receiverHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `wavenumber` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `reflection` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.TWO_RAY_EXCESS_ATTENUATION(sourceHeight, receiverHeight, distance, wavenumber, reflection)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_two_ray_excess_attenuation` of the C library and does no other math.

### `OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE`

**In plain words:** Delany and Bazley surface impedance, dimensionless, as one row re,im.

**Call:** `=OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE(frequency, flowResistivity)`

**Inputs:** Frequency in Hz, flow resistivity in Pa s per m2.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `flowResistivity` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.DELANY_BAZLEY_IMPEDANCE(frequency, flowResistivity)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_delany_bazley_impedance` of the C library and does no other math.

### `OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT`

**In plain words:** Plane wave reflection coefficient, dimensionless, as one row re,im.

**Call:** `=OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT(impedance, cosAngle)`

**Inputs:** Impedance as one row re,im, cosine of the angle.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `impedance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `cosAngle` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.PLANE_WAVE_REFLECTION_COEFFICIENT(impedance, cosAngle)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_plane_wave_reflection_coefficient` of the C library and does no other math.

### `OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE`

**In plain words:** Radius of curvature of a ray in m.

**Call:** `=OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE(soundSpeed, gradient, launchAngle)`

**Inputs:** Sound speed in m per s, gradient in 1 per s, launch angle in rad.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundSpeed` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `gradient` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `launchAngle` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.RAY_RADIUS_OF_CURVATURE(soundSpeed, gradient, launchAngle)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_ray_radius_of_curvature` of the C library and does no other math.

### `OUTDOORSOUND.RAY_HEIGHT`

**In plain words:** Ray height in m.

**Call:** `=OUTDOORSOUND.RAY_HEIGHT(soundSpeed, gradient, launchAngle, distance)`

**Inputs:** Sound speed in m per s, gradient in 1 per s, launch angle in rad, distance in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundSpeed` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `gradient` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `launchAngle` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.RAY_HEIGHT(soundSpeed, gradient, launchAngle, distance)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_ray_height` of the C library and does no other math.

### `OUTDOORSOUND.SHADOW_ZONE_DISTANCE`

**In plain words:** Distance to the shadow zone in m.

**Call:** `=OUTDOORSOUND.SHADOW_ZONE_DISTANCE(sourceHeight, receiverHeight, soundSpeed, gradient)`

**Inputs:** Heights in m, sound speed in m per s, gradient in 1 per s.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sourceHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `receiverHeight` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `soundSpeed` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `gradient` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.SHADOW_ZONE_DISTANCE(sourceHeight, receiverHeight, soundSpeed, gradient)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_shadow_zone_distance` of the C library and does no other math.

### `OUTDOORSOUND.POINT_SOURCE_LEVEL`

**In plain words:** Sound level of a point source in dB.

**Call:** `=OUTDOORSOUND.POINT_SOURCE_LEVEL(soundPowerLevel, directivityFactor, distance)`

**Inputs:** Sound power level in dB, directivity factor dimensionless, distance in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundPowerLevel` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `directivityFactor` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.POINT_SOURCE_LEVEL(soundPowerLevel, directivityFactor, distance)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_point_source_level` of the C library and does no other math.

### `OUTDOORSOUND.DIVERGENCE_BETWEEN`

**In plain words:** Geometric divergence between two distances in dB.

**Call:** `=OUTDOORSOUND.DIVERGENCE_BETWEEN(referenceDistance, distance)`

**Inputs:** Distances in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `referenceDistance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.DIVERGENCE_BETWEEN(referenceDistance, distance)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_divergence_between` of the C library and does no other math.

### `OUTDOORSOUND.LINE_SOURCE_LEVEL`

**In plain words:** Sound level of an infinite line source in dB.

**Call:** `=OUTDOORSOUND.LINE_SOURCE_LEVEL(soundPowerLevel, distance)`

**Inputs:** Sound power level in dB per m, distance in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundPowerLevel` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.LINE_SOURCE_LEVEL(soundPowerLevel, distance)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_line_source_level` of the C library and does no other math.

### `OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL`

**In plain words:** Sound level of a finite line source in dB.

**Call:** `=OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL(soundPowerLevel, distance, start, end)`

**Inputs:** Sound power level in dB per m, distance in m, start and end in m.

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `soundPowerLevel` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `distance` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `start` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |
| `end` | number or cell range | see Inputs text | argument of the C function | finite; see the doc comments of `src/` |

**Result:** a number, or a row of 2 cells for a complex result.

**Errors:** `#NUM!`: the input is not valid or has no value. Fix: change the input. `#VALUE!`: the argument has the wrong type or size. Fix: give numbers, or a row of the length named above.

**Example:** `=OUTDOORSOUND.FINITE_LINE_SOURCE_LEVEL(soundPowerLevel, distance, start, end)` with your own cell values.

**Method:** the XLL calls `rm_outdoorsound_finite_line_source_level` of the C library and does no other math.

## Errors

`#NUM!` is for an input outside the valid range, and for a result that is not a finite number. `#VALUE!` is for an argument of the wrong type or size, and for an integer above 2^53. The C status codes follow `docs/c-api.md`.

## Number types

All numbers are 64-bit floating point (double). Excel passes cells as numbers. A row of cells has no more than 64 numbers.

## Accuracy

The XLL gives the same bits as the C library. The harness replays every fixture row through the UDFs under wine. The example prints 12 significant digits.

## Release notes

This is the first XLL. It is not signed and not published.

## Help

See `docs/c-api.md` for the C functions and the status codes, and the README for the other languages.

## Technical notes

**Build.** Run `tools/gate.sh`. It builds the C library for `x86_64-pc-windows-gnu`, compiles the XLL with `x86_64-w64-mingw32-gcc` and writes `target/xll/ricemath_outdoorsound.xll`.

**The declarations.** The Excel declarations (types and call-back numbers) are own text, written from the public reference. No Microsoft SDK file is in the tree or fetched. Size checks in the build pin the layout.

**Lint and tests.** The gcc flags are `-std=c11 -Wall -Wextra -Wpedantic -Werror -Wconversion` and more (see `tools/gate.sh`). The gate runs `clang-tidy` and `cppcheck` on the XLL and the harness. The harness `excel-xll/tests/harness.c` runs under wine in the prefix `target/xll/wine` with `WINEDLLOVERRIDES="mscoree,mshtml="`. It loads the XLL, checks the registration of every function, replays the fixtures, and compares the example above with this document (`excel-xll/tests/docs.c`). The exception syntax is `// NOLINTNEXTLINE(bugprone-suspicious-include)` for an included `.c` file.

---

https://justanyone.com

<!-- user-page -->
