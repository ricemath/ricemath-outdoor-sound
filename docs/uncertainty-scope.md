# Scope of uncertain numbers

This page lists each public function of the crate. It says which functions can take a number with an
uncertainty (a mean and a `std_dev`) and why the others cannot. The plain calls do not change: the
test `tests/plain_api_unchanged.rs` pins their signatures and result bits.

## Rule

- **In scope:** a function that takes real numbers (`f64` or `f32`) and returns a number or a small
  record of numbers.
- **Not in scope:** exact and integer functions, functions that take arrays or callbacks, batch and
  SIMD functions, and helpers. Array sums with simple analytic slopes can provide a measured
  form, as `a_weighted_level_u` does using caller work space.

## Seam rule

A seam is a place where the formula, a table row, a clamp or a regime changes. At a seam the step of
the value and the slope on each side are calculated with mpmath at 50 digits
(`python3 -I tools/oracle/uncertainty_seams.py`; it uses no code of the crate). The result is:

- **corner** when the step is at most 1 % of the `std_dev` that the caller can expect. A typical
  `std_dev` of a level in decibels is 0.5 dB; of a length in metres 0.1 m.
- **jump** when the step is larger.

A switch between two forms of the same formula (for example `ln_1p` and `log10` in
`two_ray_excess_attenuation`, the two branches of `debye`, the two sides of `c.abs() >= b.abs()` in
`plane_wave_reflection_coefficient`) is not a seam: both sides are the same function, and only the
rounding differs. An input limit (an error outside it) is listed under limits.

## Seams found

| function | seam | where (typical input) | step | slope left | slope right | result |
|---|---|---|---|---|---|---|
| `kurze_anderson_attenuation` | clamp at `N = 0` (5 dB; `N < 0` is an error) | `N = 0` | 0 | none (limit) | 18.19 dB per unit of `N` | corner |
| `meteorological_correction` | `distance <= 10 (hs + hr)` gives 0 | `c0 = 2`, `hs = 2`, `hr = 1.5`, `distance = 35` | 0 | 0 | 0.05714 dB per m | corner |
| `ground_attenuation_alternative` | clamp of the result at 0 | `mean_height = 1.5`, `distance = 20` | 0 | 0 | 0.3525 dB per m | corner |
| `barrier_path_difference` | sign change at the cross product `cr = 0` (edge on the line source to receiver) | edge y = 0.5 for source (0, 0), receiver (30, 1.5), edge x = 10 | 0 | 0 | 0 | corner (the value is quadratic in `cr`) |

For each corner the step is 0, so it is below 1 % of any `std_dev`. Near a corner the output for a
symmetric input spread is skewed (see the slopes).

## Table of functions

| function | scope | limits, seams and reason |
|---|---|---|
| `saturation_pressure_ratio` | in scope | `temperature` finite, `> 0` (K). No seam. |
| `molar_concentration_water_vapour` | in scope | `relative_humidity` in [0, 100]; `temperature` `> 0`; `pressure` `> 0`. No seam. |
| `relaxation_frequency_oxygen` | in scope | `molar_concentration >= 0`; `pressure > 0`. No seam. |
| `relaxation_frequency_nitrogen` | in scope | `molar_concentration >= 0`; `temperature > 0`; `pressure > 0`. No seam. |
| `attenuation_coefficient` | in scope | `frequency > 0`; `temperature > 0`; `relative_humidity` in [0, 100]; `pressure > 0`. No seam (the `debye` branches are one formula). |
| `barrier_path_difference` | in scope | coordinates finite; `receiver x > source x`. Seam: sign change at `cr = 0` (corner). `barrier_path_difference_u` and `barrier_path_difference_propagate` give the six coordinates' uncertainty and the exact gradient; the C `_propagate` export is `rm_outdoorsound_barrier_path_difference_propagate`. Two points the same: output unavailable (no single slope). A jump at the seam (edge outside the points): unavailable. |
| `barrier_path_difference_u` | in scope | One `Measured` for each of the six coordinates; the value has the bits of `barrier_path_difference`; warning near_limit where receiver x comes near source x. Corner at `cr = 0` uses the rule of the other functions, tested from both sides with linked inputs. Two points the same: output unavailable (no single slope). |
| `barrier_path_difference_propagate` | in scope | Six coordinates with uncertainties, exact gradient; C export `rm_outdoorsound_barrier_path_difference_propagate`. Two points the same: output unavailable (no single slope). |
| `fresnel_number` | in scope | `path_difference` finite; `wavelength > 0`. No seam. |
| `barrier_attenuation` | in scope | `path_difference` finite; `wavelength`, `c2`, `c3` `> 0`; `meteorological_factor` in (0, 1]; the log argument `3 + g > 0` (else no value). No seam. |
| `kurze_anderson_attenuation` | in scope | `fresnel_number >= 0`. Seam: clamp at 0 (corner). |
| `receiver_level` | not in scope | takes a slice of attenuations (array input). |
| `meteorological_correction` | in scope | `c0`, `source_height`, `receiver_height` `>= 0`; `distance > 0`. Seam: `distance = 10 (hs + hr)` (corner). |
| `a_weighted_level` | in scope | Independent band levels and corrections use `a_weighted_level_u` with caller work space. |
| `ground_attenuation_alternative` | in scope | `mean_height >= 0`; `distance > 0`. Seam: clamp at 0 (corner). |
| `path_length_difference` | in scope | heights `>= 0`; `distance > 0`. No seam. |
| `specular_cos_angle` | in scope | heights `>= 0`; `distance > 0`. No seam. |
| `two_ray_excess_attenuation` | in scope | heights `>= 0`; `distance > 0`; `wavenumber > 0`; reflection parts finite. No seam (the `u > -0.5` branches are one formula). |
| `delany_bazley_impedance` | in scope | `frequency > 0`; `flow_resistivity > 0`. No seam. The result is a record of two numbers. |
| `plane_wave_reflection_coefficient` | in scope | `impedance.re >= 0`; `impedance.im` finite; `cos_angle` in [0, 1]. No seam. The result is a record of two numbers. |
| `ray_radius_of_curvature` | in scope | `sound_speed > 0`; `gradient` finite and not 0 (no value at 0); `abs(launch_angle) < pi/2`. No seam. |
| `ray_height` | in scope | `sound_speed > 0`; `gradient` finite; `abs(launch_angle) < pi/2`; `distance >= 0`; no value when the ray turns vertical before the distance (limit). No seam. |
| `shadow_zone_distance` | in scope | heights `>= 0` and below `sound_speed / -gradient`; `sound_speed > 0`; `gradient < 0`. No seam (a square-root limit at height 0 has an infinite slope). |
| `point_source_level` | in scope | `sound_power_level` finite; `directivity_factor > 0`; `distance > 0`. No seam. |
| `divergence_between` | in scope | both distances `> 0`. No seam (the `log10` of the ratio and the difference of logs are one formula). |
| `line_source_level` | in scope | `sound_power_level` finite; `distance > 0`. No seam. |
| `finite_line_source_level` | in scope | `sound_power_level` finite; `distance > 0`; `start`, `end` finite with `end > start`. No seam. |
| `path_length_difference_batch` | not in scope | batch function (slices, and SIMD kernel). |
| `specular_cos_angle_batch` | not in scope | batch function (slices, and SIMD kernel). |
| `fresnel_number_batch` | not in scope | batch function (slices, and SIMD kernel). |
| `new` | not in scope | helper: builds a `Complex` from two numbers; it has no formula. |
| `saturation_pressure_ratio_u` | in scope | One `Measured` for each input; the value has the bits of `saturation_pressure_ratio`; warning near_limit: `temperature` finite, `> 0`. No jump. |
| `saturation_pressure_ratio_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `molar_concentration_water_vapour_u` | in scope | One `Measured` for each input; the value has the bits of `molar_concentration_water_vapour`; warning near_limit: `relative_humidity` in [0, 100]. No jump. |
| `molar_concentration_water_vapour_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `relaxation_frequency_oxygen_u` | in scope | One `Measured` for each input; the value has the bits of `relaxation_frequency_oxygen`; warning near_limit: `molar_concentration >= 0`. No jump. |
| `relaxation_frequency_oxygen_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `relaxation_frequency_nitrogen_u` | in scope | One `Measured` for each input; the value has the bits of `relaxation_frequency_nitrogen`; warning near_limit: `molar_concentration >= 0`. No jump. |
| `relaxation_frequency_nitrogen_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `attenuation_coefficient_u` | in scope | One `Measured` for each input; the value has the bits of `attenuation_coefficient`; warning near_limit: `frequency > 0`; `relative_humidity` in [0, 100]. No jump. |
| `attenuation_coefficient_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `fresnel_number_u` | in scope | One `Measured` for each input; the value has the bits of `fresnel_number`; warning near_limit: `wavelength > 0`. No jump. |
| `fresnel_number_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `barrier_attenuation_u` | in scope | One `Measured` for each input; the value has the bits of `barrier_attenuation`; warning near_limit: `meteorological_factor` in (0, 1]. No jump. |
| `barrier_attenuation_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `kurze_anderson_attenuation_u` | in scope | One `Measured` for each input; the value has the bits of `kurze_anderson_attenuation`; warning near_limit: `fresnel_number >= 0`; corner at 0. No jump. |
| `kurze_anderson_attenuation_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `meteorological_correction_u` | in scope | One `Measured` for each input; the value has the bits of `meteorological_correction`; warning near_limit: corner at `distance = 10 (hs + hr)`. No jump. |
| `meteorological_correction_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `ground_attenuation_alternative_u` | in scope | One `Measured` for each input; the value has the bits of `ground_attenuation_alternative`; warning near_limit: corner at the clamp at 0. No jump. |
| `ground_attenuation_alternative_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `a_weighted_level_u` | in scope | Analytic energy-fraction slopes for independent measured bands and corrections; caller work space holds nominal inputs. |
| `receiver_level_u` | in scope | One `Measured` for the source level, the directivity correction and each loss; the value has the bits of `receiver_level`; the standard deviation is the root of the sum of squares. No warning, no jump. |
| `path_length_difference_u` | in scope | One `Measured` for each input; the value has the bits of `path_length_difference`; warning near_limit: heights `>= 0`; `distance > 0`. No jump. |
| `path_length_difference_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `specular_cos_angle_u` | in scope | One `Measured` for each real input; the value has the bits of `specular_cos_angle`; warning near_limit: heights `>= 0`; `distance > 0`. No jump. |
| `specular_cos_angle_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `two_ray_excess_attenuation_u` | in scope | One `Measured` for each real input; the value has the bits of `two_ray_excess_attenuation`; warning near_limit: heights `>= 0`; `distance > 0`; `wavenumber > 0`; reflection parts finite. No jump. |
| `two_ray_excess_attenuation_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `delany_bazley_impedance_u` | in scope | One `Measured` for each real input; the value has the bits of `delany_bazley_impedance`; warning near_limit: `frequency > 0`; `flow_resistivity > 0`. No jump. Real and imaginary part each have a `std_dev`. |
| `delany_bazley_impedance_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `plane_wave_reflection_coefficient_u` | in scope | One `Measured` for each real input; the value has the bits of `plane_wave_reflection_coefficient`; warning near_limit: `impedance` real part `>= 0`; `cos_angle` in [0, 1]. No jump. Real and imaginary part each have a `std_dev`. |
| `plane_wave_reflection_coefficient_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `ray_radius_of_curvature_u` | in scope | One `Measured` for each real input; the value has the bits of `ray_radius_of_curvature`; warning near_limit: `sound_speed > 0`; `gradient` not 0 (`gradient` within 2 `std_dev` of 0 gives near_limit); `abs(launch_angle) < pi/2`. No jump. |
| `ray_radius_of_curvature_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `ray_height_u` | in scope | One `Measured` for each real input; the value has the bits of `ray_height`; warning near_limit: `sound_speed > 0`; `abs(launch_angle) < pi/2`; `distance >= 0`; near_limit when the ray turns vertical within 2 `std_dev` of the discriminant. At the turn the slope is infinite: unavailable for an input with `std_dev > 0`. |
| `ray_height_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `shadow_zone_distance_u` | in scope | One `Measured` for each real input; the value has the bits of `shadow_zone_distance`; warning near_limit: heights `>= 0` and below `sound_speed / -gradient`; `gradient < 0`. A height 0 with `std_dev > 0` is unavailable (infinite slope of the square root); a height near 0 gives near_limit. No jump. |
| `shadow_zone_distance_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `point_source_level_u` | in scope | One `Measured` for each real input; the value has the bits of `point_source_level`; warning near_limit: `directivity_factor > 0`; `distance > 0`. No jump. |
| `point_source_level_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `divergence_between_u` | in scope | One `Measured` for each real input; the value has the bits of `divergence_between`; warning near_limit: both distances `> 0`. No jump. |
| `divergence_between_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `line_source_level_u` | in scope | One `Measured` for each real input; the value has the bits of `line_source_level`; warning near_limit: `distance > 0`. No jump. |
| `line_source_level_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |
| `finite_line_source_level_u` | in scope | One `Measured` for each real input; the value has the bits of `finite_line_source_level`; warning near_limit: `distance > 0`; `end > start` (near_limit within 2 `std_dev` of `end = start`). No jump. |
| `finite_line_source_level_propagate` | in scope | Arrays of values and standard deviations, optional correlation matrix; gives the full gradient. |

## Ada overloads

Every in-scope function that has a `_u` or `_propagate` form in C has a same-name Ada overload that takes
`Measured` inputs (`python3 -I tools/ada_uncertainty_coverage.py capi/include ada` prints no name). No function
is without an Ada form, and the reasoned list of exceptions in `tests/ada_uncertainty_gate.rs` is empty.
The gate runs that test (`cargo test --test ada_uncertainty_gate`): it fails when a function of the C header has
no Ada form and is not in the list, when a list entry has an empty reason or "Not written yet", or when a listed
function has an Ada form or is not in the header. `receiver_level` and `a_weighted_level` take arrays and have no
`_u` form in C, so they are not in scope. `docs/ada.md` names every function and shows one plain and one measured call. A function with a complex output (`delany_bazley_impedance`,
`plane_wave_reflection_coefficient`) returns a `Complex_Measured_Result` with a `Re` and an `Im` part, each with a
value, a `std_dev`, a gradient and a note. A complex input (the reflection coefficient of `two_ray_excess_attenuation`,
the impedance of `plane_wave_reflection_coefficient`) is two `Measured` arguments (`_Re`, `_Im`).
`ada/tests/measured_remaining_test.adb` replays `tests/data/uncertain_reference.tsv` through these overloads.

## Excel functions with `_U`

Excel has no overloads: a cell holds one number. Each in-scope function that Excel has gets a second function with `_U` at the end of the name, in the add-in (`excel/`) and in the XLL (`excel-xll/`). The arguments are the inputs, then one standard deviation for each input. The result is a row of value, std_dev and note for each output. `receiver_level` and `a_weighted_level` take arrays and are not in scope. `tests/data/uncertain_reference.tsv` is replayed by `excel/tests/uncertain.test.ts` and by the XLL harness.

## Java overloads

Each in-scope Java method also has an overload of the same name that takes one `Measured` for each
numeric input, in the order of the plain call (an array argument takes two `Measured` components).
It calls the matching `...Propagate` method with no correlation. The result has `warnings()` and
`toString()`; a near_limit note names the input, and the call logs one `System.Logger` WARNING.
Plain `double` and `float` calls do not change. `java/src/test/java/com/ricemath/outdoorsound/OverloadTest.java`
replays `tests/data/uncertain_reference.tsv` through these overloads.
