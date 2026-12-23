# ricemath-outdoor-sound

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#go) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#perl) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#ada) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#matlab) | [C# and .NET (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#csharp) | [Excel (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#excel) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb)

## In plain words

This library tells you how loud a sound is at a place far from where it started.
It follows the sound across air, over ground and around a wall.

**What you can do with it:**

- Estimate the level of a small source at a set distance with [`point_source_level`](#point_source_level).
- Find how much the level drops when the listener moves with [`divergence_between`](#divergence_between).
- Find how much sound the air removes with [`attenuation_coefficient`](#attenuation_coefficient).
- Find how much a wall cuts the sound with [`barrier_attenuation`](#barrier_attenuation).
- Find how ground reflection changes the level with [`two_ray_excess_attenuation`](#two_ray_excess_attenuation).
- Add the losses into one level at the listener with [`receiver_level`](#receiver_level).

**Who uses it:**

- An environmental consultant checks whether a pump or fan will be heard at a nearby house.
- A road or rail planner tests whether a noise wall protects a row of homes.
- A programmer writes a noise map and needs checked formulas that give the same result on every platform.

**Main topics:**

- Air absorption: air removes sound over long paths. See [acoustic attenuation](https://en.wikipedia.org/wiki/Acoustic_attenuation).
- Spreading: sound thins out as it moves away from its source. See the [inverse-square law](https://en.wikipedia.org/wiki/Inverse-square_law).
- Ground reflection: soft ground and hard ground send back different amounts of sound. See [acoustic impedance](https://en.wikipedia.org/wiki/Acoustic_impedance).
- Barriers: a wall blocks sound, and some sound still bends over its top. See [noise barriers](https://en.wikipedia.org/wiki/Noise_barrier).
- Bent sound paths: changes in sound speed with height curve the path. See [refraction](https://en.wikipedia.org/wiki/Refraction).
- Combined levels: you add all losses to get one level, and you can weight it for human hearing. See [A-weighting](https://en.wikipedia.org/wiki/A-weighting).

**Worked example:** A pump has a sound power level of 90 dB re 1 pW. It sends sound equally in all directions, so the directivity factor is 1. Call `point_source_level(90.0, 1.0, 1.0)`. The result is 79.0 dB re 20 micropascals at 1 m. Then call `divergence_between(1.0, 10.0)`. It returns 20 dB. At 10 m the level is about 59.0 dB.

Hover over a dotted term for its meaning. The next section lists all terms with links.
The <abbr title="Source power in dB relative to one picowatt">sound power level</abbr> of the pump is in <abbr title="Decibel: a unit that compares two levels on a log scale">dB</abbr>, a unit that compares two powers on a log scale.
A <abbr title="The place where you want to estimate the sound">receiver</abbr> is the place where you want the level. A <abbr title="The object or line that makes sound">source</abbr> is the object that makes the sound.
The <abbr title="A reduction in sound level, in dB">attenuation</abbr> of a wall or of the air is a drop in level.

## Words to know

- **Source:** the object or line that makes sound.
- **Receiver:** the place where you want to estimate the sound.
- **[Level](https://en.wikipedia.org/wiki/Level_(logarithmic_quantity)):** a measure of sound on a scale that uses ratios.
- **[Decibel (dB)](https://en.wikipedia.org/wiki/Decibel):** the unit of level, where a change of 10 dB means a tenfold change in sound energy.
- **[Sound power level](https://en.wikipedia.org/wiki/Sound_power):** the source power expressed in dB relative to one picowatt (one trillionth of a watt).
- **[Sound pressure level](https://en.wikipedia.org/wiki/Sound_pressure):** the pressure changes at the receiver expressed in dB relative to 20 micropascals (20 millionths of a pascal).
- **[Frequency](https://en.wikipedia.org/wiki/Frequency):** the number of sound cycles each second, in hertz (Hz).
- **[Wavelength](https://en.wikipedia.org/wiki/Wavelength):** the distance between successive peaks of a sound wave.
- **[Attenuation](https://en.wikipedia.org/wiki/Acoustic_attenuation):** a reduction in sound level, in dB.
- **[Absorption](https://en.wikipedia.org/wiki/Acoustic_attenuation):** loss of sound energy as it travels through a material such as air.
- **[Relative humidity](https://en.wikipedia.org/wiki/Relative_humidity):** the water vapour pressure as a percent of the pressure at which water condenses at that temperature.
- **[Molar concentration](https://en.wikipedia.org/wiki/Molar_concentration):** the number of water molecules as a percent of all gas molecules.
- **[Saturation pressure](https://en.wikipedia.org/wiki/Vapor_pressure):** the water vapour pressure at which water starts to condense at a given temperature.
- **[Relaxation frequency](https://en.wikipedia.org/wiki/Relaxation_(physics)):** a frequency that describes how a gas molecule takes up and releases sound energy.
- **[Directivity](https://en.wikipedia.org/wiki/Directivity):** how much more sound a source sends in one direction than in other directions.
- **[Impedance](https://en.wikipedia.org/wiki/Acoustic_impedance):** the ratio of sound pressure to the speed of air motion in a wave.
- **[Normalized impedance](https://en.wikipedia.org/wiki/Acoustic_impedance):** impedance divided by the impedance of air, with no unit.
- **Flow resistivity:** how strongly a material resists air flow, in pascal seconds per square metre (Pa s/m²).
- **[Reflection coefficient](https://en.wikipedia.org/wiki/Reflection_coefficient):** a number that describes the size and timing of a reflected wave relative to the incoming wave.
- **[Complex number](https://en.wikipedia.org/wiki/Complex_number):** two parts, called real and imaginary, that can describe both wave size and timing.
- **[Phase](https://en.wikipedia.org/wiki/Phase_(waves)):** the position within a wave cycle, expressed as an angle.
- **[Radian (rad)](https://en.wikipedia.org/wiki/Radian):** an angle unit, with 2 pi radians in a full turn.
- **[Cosine](https://en.wikipedia.org/wiki/Trigonometric_functions):** an angle measure that is 1 straight into a surface and 0 along it when the angle starts at the surface normal.
- **[Normal](https://en.wikipedia.org/wiki/Normal_(geometry)):** a direction at a right angle to a surface.
- **Ray:** a path that sound follows in the model.
- **[Interference](https://en.wikipedia.org/wiki/Wave_interference):** the increase or decrease in sound when waves combine.
- **[Fresnel number](https://en.wikipedia.org/wiki/Fresnel_number):** a measure of the extra path around an edge compared with the wavelength, with no unit.
- **[Refraction](https://en.wikipedia.org/wiki/Refraction):** the bending of a sound path when sound speed changes with height.
- **[Gradient](https://en.wikipedia.org/wiki/Gradient):** the change in sound speed per metre of height, in inverse seconds (1/s).
- **Shadow zone:** a region that the model's direct rays cannot reach.
- **Band:** a range of sound frequencies represented by one level.
- **[A weighting](https://en.wikipedia.org/wiki/A-weighting):** corrections to band levels that approximate the ear's response to frequency.
- **[Kelvin (K)](https://en.wikipedia.org/wiki/Kelvin):** the temperature unit whose zero is absolute zero; add 273.15 to degrees Celsius.
- **[Pascal (Pa)](https://en.wikipedia.org/wiki/Pascal_(unit)):** the unit of pressure.
- **[Finite](https://en.wikipedia.org/wiki/NaN):** a number that is neither infinite nor NaN, which means “not a number”.
- **[Precision](https://en.wikipedia.org/wiki/Floating-point_arithmetic):** the amount of detail that a stored number can retain.
- **[f32 and f64](https://en.wikipedia.org/wiki/Floating-point_arithmetic):** Rust floating-point types that use 32 bits and 64 bits respectively.
- **[Boolean](https://en.wikipedia.org/wiki/Boolean_data_type):** a value that is either true or false.
- **[Porous](https://en.wikipedia.org/wiki/Porosity):** containing spaces through which air can move.
- **Coefficient:** a number that scales a quantity in a calculation.
- **Linear profile:** a model in which a quantity changes by the same amount for each step in height.
- **[Spherical spreading](https://en.wikipedia.org/wiki/Inverse-square_law):** the decrease in sound level as energy spreads over larger spheres around a source.
- **[Quotient](https://en.wikipedia.org/wiki/Quotient):** the result of dividing one number by another.
- **[Cross product](https://en.wikipedia.org/wiki/Cross_product):** a calculation from two directions that measures their signed spread in the plane.
- **[Sine](https://en.wikipedia.org/wiki/Trigonometric_functions):** an angle measure that gives the vertical part of a unit-length direction from horizontal.
- **[Square root](https://en.wikipedia.org/wiki/Square_root):** a number that gives the input when multiplied by itself.
- **[Quadrant](https://en.wikipedia.org/wiki/Quadrant_(plane_geometry)):** one of the four regions formed by horizontal and vertical axes.
- **[Domain](https://en.wikipedia.org/wiki/Domain_of_a_function):** the set of inputs for which a mathematical expression has a defined value.
- **[Overflow](https://en.wikipedia.org/wiki/Arithmetic_overflow):** a result too large for the chosen number type.
- **[libm](https://en.wikipedia.org/wiki/C_mathematical_functions):** the math library used for operations such as logarithms and square roots.
- **[Floating point](https://en.wikipedia.org/wiki/Floating-point_arithmetic):** a number format with limited precision and a limited size range.
- **[Logarithm](https://en.wikipedia.org/wiki/Logarithm):** the power needed to make a given number from a fixed base.
- **[Exponential](https://en.wikipedia.org/wiki/Exponential_function):** a fixed base raised to a given power.
- **[Hyperbolic tangent](https://en.wikipedia.org/wiki/Hyperbolic_functions):** a smooth mathematical function that approaches -1 or 1 at its two ends.

## How the parts fit together

The groups below follow the usual order of calls. Each bullet names the data that it passes on.

- **Air absorption:** call `attenuation_coefficient` with frequency, temperature, humidity and pressure. Multiply the dB/m result by the path length to get a loss in dB. The other four functions in this group supply the steps of that equation.
- **Spreading:** call `point_source_level`, `line_source_level` or `finite_line_source_level` to get the level at the receiver. Use `divergence_between` to compare two distances. Choose by source shape: a small source, a long line or a line with two ends.
- **Ground reflection:** call `delany_bazley_impedance` with frequency and flow resistivity. Pass the complex impedance to `plane_wave_reflection_coefficient` together with the cosine of the angle.
- **Ground paths:** call `specular_cos_angle` to get that cosine. Call `path_length_difference` for the extra path. Pass the reflection coefficient from the ground reflection group to `two_ray_excess_attenuation` to get the ground effect in dB.
- **Barriers:** call `barrier_path_difference` for the detour over the edge. Pass it to `fresnel_number` or directly to `barrier_attenuation`. For a simple screen estimate, pass a nonnegative Fresnel number to `kurze_anderson_attenuation` instead.
- **Bent sound paths:** call `ray_radius_of_curvature` and `ray_height` to describe the path. Call `shadow_zone_distance` to find where direct sound stops reaching the ground.
- **Combined sound levels:** collect the losses in dB from the groups above. Pass them to `receiver_level`. `meteorological_correction` gives a weather term. Pass band levels and corrections to `a_weighted_level` for one hearing-weighted level.
- **Complex numbers and numeric methods:** these are support parts. The ground functions use them, and you rarely call them yourself.

Alternatives: use the line functions in place of `point_source_level` for roads and rails. Use `ground_attenuation_alternative` in place of the two-ray group when you want a simple height-and-distance model. Use `kurze_anderson_attenuation` in place of `barrier_attenuation` when you have no coefficients.

## Use and limits

The sound functions accept Rust `f32` or `f64` numbers.
They return `Ok` with a value or `Err` with an `Error`.
`InvalidInput` names the first input that fails its check, in argument order.
`NoValue` means that valid inputs gave no finite result.
The input limits below are code checks.
They do not establish where a physical model is valid.
You must check the model's range for your application.
The ISO 9613-1 and ISO 9613-2 equations have not been checked against the standard text.
Supply the coefficients, corrections, and limits that your application requires.
These equations do not replace a qualified engineer's judgement.

Lengths use metres (m) unless a section says otherwise.
The spreading level functions assume an air impedance of 400 pascal seconds per metre.
The wave convention advances phase with time and decreases phase along a travelling wave.
A passive ground impedance therefore has a negative imaginary part.

## Air absorption

### saturation_pressure_ratio

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Inputs:**

- `temperature` (K): air temperature; finite and greater than 0.

**Result:** Saturation pressure divided by 101325 Pa, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the saturation pressure equation of ISO 9613-1.

### molar_concentration_water_vapour

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Inputs:**

- `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Water vapour molar concentration, in percent.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### relaxation_frequency_oxygen

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Inputs:**

- `molar_concentration` (%): water molecule share; finite and at least 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Oxygen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### relaxation_frequency_nitrogen

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Inputs:**

- `molar_concentration` (%): water molecule share; finite and at least 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Nitrogen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### attenuation_coefficient

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

## Spreading

### point_source_level

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Inputs:**

- `sound_power_level` (dB re 1 pW): source sound power level; any finite value.
- `directivity_factor` (no unit): power ratio in the receiver direction compared with an equal source in all directions; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses spherical spreading with the supplied directivity factor.

### divergence_between

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Inputs:**

- `reference_distance` (m): starting source-to-receiver distance; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Spreading loss in dB; negative when the new distance is smaller.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### line_source_level

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Inputs:**

- `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Adds the sound energy of an infinite line of independent point sources.

### finite_line_source_level

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Inputs:**

- `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.
- `start` (m): first endpoint along the line, measured from the nearest point to the receiver; any finite value.
- `end` (m): second endpoint in the same coordinates; finite and greater than `start`.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Adds the sound energy over the segment using a stable angle difference.

## Ground reflection

### delany_bazley_impedance

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `flow_resistivity` (Pa s/m²): resistance to air flow through the ground; finite and greater than 0.

**Result:** Complex normalized ground impedance, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the one-parameter Delany-Bazley ground model.

### plane_wave_reflection_coefficient

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Inputs:**

- `impedance` (no unit): complex normalized surface impedance; finite real part at least 0 and any finite imaginary part.
- `cos_angle` (no unit): cosine of the incoming angle from the surface normal; finite, from 0 to 1 inclusive.

**Result:** Complex reflection coefficient, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the plane-wave impedance relation with stable complex division.

## Ground paths

### path_length_difference

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### specular_cos_angle

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the source and receiver heights and the reflected path length.

### two_ray_excess_attenuation

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.
- `wavenumber` (rad/m): phase change per metre of travel; finite and greater than 0.
- `reflection` (no unit): complex reflected-wave coefficient; each part can be any finite value.

**Result:** Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

**It fails when:** An input breaks a limit above, the waves cancel exactly, or the result is not finite.

**Method:** Adds the direct and reflected complex waves using a stable path difference.

## Barriers

### barrier_path_difference

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Inputs:**

- `source` (m): source coordinates `[x, y]`; each coordinate finite.
- `edge` (m): barrier edge coordinates `[x, y]`; each coordinate finite.
- `receiver` (m): listener coordinates `[x, y]`; each finite, with receiver x greater than source x.

**Result:** Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses cross products to avoid loss of precision near the direct line.

### fresnel_number

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Inputs:**

- `path_difference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.

**Result:** Signed Fresnel number, with no unit; negative values are retained.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Scales the path difference by the wavelength.

### barrier_attenuation

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Inputs:**

- `path_difference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.
- `c2` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `c3` (no unit): caller-supplied barrier coefficient; finite and greater than 0.
- `meteorological_factor` (no unit): caller-supplied weather factor; finite, greater than 0 and at most 1.

**Result:** Barrier attenuation in dB; no upper limit is applied.

**It fails when:** An input breaks a limit above, the logarithm input is not positive, or the result is not finite.

**Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### kurze_anderson_attenuation

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Inputs:**

- `fresnel_number` (no unit): extra path measure relative to the wavelength; finite and at least 0.

**Result:** Barrier attenuation in dB; the value at zero is 5 dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the Kurze-Anderson approximation with a separate zero case.

## Bent sound paths

### ray_radius_of_curvature

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Inputs:**

- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.

**Result:** Ray radius in m.

**It fails when:** An input breaks a limit above, the gradient is zero, or the result is not finite.

**Method:** Uses the circular ray relation for a linear sound speed profile.

### ray_height

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Inputs:**

- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.
- `distance` (m): horizontal distance from the launch point; finite and at least 0.

**Result:** Ray height relative to the launch point in m; it can be negative.

**It fails when:** An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite.

**Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### shadow_zone_distance

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.

**Result:** Start distance of the shadow zone in m.

**It fails when:** An input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite.

**Method:** Uses the limiting circular rays for a linear sound speed profile.

## Combined sound levels

### receiver_level

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Inputs:**

- `sound_power_level` (dB re 1 pW): source sound power level; any finite value.
- `directivity_correction` (dB): level change in the receiver direction; any finite value.
- `attenuations` (dB): list of level losses; each entry finite, including negative values; an empty list is valid.

**Result:** Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### meteorological_correction

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Inputs:**

- `c0` (dB): caller-supplied weather constant; finite and at least 0.
- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Weather correction in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### a_weighted_level

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Inputs:**

- `band_levels` (dB): nonempty list of sound levels; each entry finite.
- `a_corrections` (dB): hearing corrections in matching band order; each entry finite and list length equal to `band_levels`.

**Result:** Combined A-weighted level in dB, with the same reference as the band levels.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### ground_attenuation_alternative

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Inputs:**

- `mean_height` (m): mean sound path height above ground; finite and at least 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Ground attenuation in dB, at least 0.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

## Complex numbers

### new

**In plain words:** Stores the two parts of a complex number together. Use Complex::new when you supply a ground impedance or reflection coefficient.

**Inputs:**

- `re` (caller-chosen unit): real part; any value of type T, with no check.
- `im` (same unit): imaginary part; any value of type T, with no check.

**Result:** A `Complex<T>` with public `re` and `im` fields.

**It fails when:** It does not return an error or check the parts; the sound function that receives them checks its own limits.

**Method:** Stores both parts without calculation.

## Numeric methods

The public `Float` trait supplies the methods below for `f32` and `f64`.
Call them through the trait to use the same math path as the sound functions.
These methods return numbers or booleans directly.
They accept all values of the float type, including NaN and infinities.
They do not return `Error`.
A mathematical domain error can give NaN, and overflow can give infinity.
Unless a section says otherwise, the inputs and results have no unit.
A numerical domain described below explains the result; it is not a checked input limit.

### from_f64

**In plain words:** Converts a double precision number to the chosen number type. Use it to supply a constant in code that supports either precision.

**Inputs:** `v`: any f64 value, including NaN and infinities.

**Result:** Nearest representable value in T; conversion to f32 can round or become infinite.

**It fails when:** No error is returned.

**Method:** Uses a Rust numeric conversion.

### to_f64

**In plain words:** Converts a number to double precision. Use it when a caller needs an f64 value.

**Inputs:** `self`: any value of T.

**Result:** The value as f64; finite f32 values convert exactly.

**It fails when:** No error is returned.

**Method:** Uses a Rust numeric conversion.

### abs

**In plain words:** Gives the size of a number without its sign. Use it to compare the size of a difference.

**Inputs:** `self`: any value; its unit is retained.

**Result:** Absolute value in the input unit; NaN remains NaN.

**It fails when:** No error is returned.

**Method:** Clears the sign through the float implementation.

### min

**In plain words:** Chooses the smaller of two numbers. Use it to apply an upper bound.

**Inputs:** `self`, `other`: any values in the same unit.

**Result:** Smaller value in the input unit; returns `other` when `self` is NaN.

**It fails when:** No error is returned.

**Method:** Uses an ordered comparison.

### max

**In plain words:** Chooses the larger of two numbers. Use it to apply a lower bound.

**Inputs:** `self`, `other`: any values in the same unit.

**Result:** Larger value in the input unit; returns `other` when `self` is NaN.

**It fails when:** No error is returned.

**Method:** Uses an ordered comparison.

### sqrt

**In plain words:** Gives the number whose square matches the input. Use it to recover a length from a squared length.

**Inputs:** `self`: any value; nonnegative values have real roots.

**Result:** Square root; its unit is the square root of the input unit.

**It fails when:** Negative inputs give NaN; no error is returned.

**Method:** Calls libm square root.

### exp

**In plain words:** Gives the natural exponential of a number. Use it when a change follows a steady growth or decay rate.

**Inputs:** `self`: any value, with no unit.

**Result:** Natural exponential, with no unit.

**It fails when:** Overflow gives infinity; no error is returned.

**Method:** Calls libm exponential.

### exp_m1

**In plain words:** Gives the change from one in a natural exponential. Use it to keep small changes accurate.

**Inputs:** `self`: any value, with no unit.

**Result:** Natural exponential minus one, with no unit.

**It fails when:** Overflow gives infinity; no error is returned.

**Method:** Calls the libm exponential-minus-one function.

### ln

**In plain words:** Gives the natural logarithm of a number. Use it to work with ratios on a logarithmic scale.

**Inputs:** `self`: any value, with no unit; positive values have finite real logarithms.

**Result:** Natural logarithm, with no unit.

**It fails when:** Zero gives negative infinity and negative values give NaN; no error is returned.

**Method:** Calls libm natural logarithm.

### ln_1p

**In plain words:** Gives the natural logarithm of one plus a number. Use it to keep a small change from one accurate.

**Inputs:** `self`: any value, with no unit; finite values greater than -1 have finite real results.

**Result:** Natural logarithm of one plus the input, with no unit.

**It fails when:** Minus one gives negative infinity and values below -1 give NaN; no error is returned.

**Method:** Calls the libm logarithm-of-one-plus function.

### log10

**In plain words:** Gives the power of ten that matches a number. Use it to convert a positive ratio to a sound level.

**Inputs:** `self`: any value, with no unit; positive values have finite real logarithms.

**Result:** Base-ten logarithm, with no unit.

**It fails when:** Zero gives negative infinity and negative values give NaN; no error is returned.

**Method:** Calls libm base-ten logarithm.

### exp10

**In plain words:** Raises ten to the input power. Use it to convert a logarithmic value back to a ratio.

**Inputs:** `self`: any value, with no unit.

**Result:** Power of ten, with no unit.

**It fails when:** Overflow gives infinity; no error is returned.

**Method:** Calls libm base-ten exponential.

### powf

**In plain words:** Raises a number to a chosen power. Use it for a model that needs a power that is not a whole number.

**Inputs:** `self`, `y`: any values; use a base with no unit for a general real power.

**Result:** The base `self` raised to `y`.

**It fails when:** Some negative-base powers give NaN and overflow can give infinity; no error is returned.

**Method:** Calls libm real power.

### sin

**In plain words:** Gives the sine of an angle. Use it to find the vertical part of a direction.

**Inputs:** `self` (rad): any value; finite angles have real results.

**Result:** Sine, with no unit.

**It fails when:** Infinite angles give NaN; no error is returned.

**Method:** Calls libm sine.

### cos

**In plain words:** Gives the cosine of an angle. Use it to find the horizontal part of a direction.

**Inputs:** `self` (rad): any value; finite angles have real results.

**Result:** Cosine, with no unit.

**It fails when:** Infinite angles give NaN; no error is returned.

**Method:** Calls libm cosine.

### tanh

**In plain words:** Gives the hyperbolic tangent of a number. Use it in the barrier approximation.

**Inputs:** `self`: any value, with no unit.

**Result:** Hyperbolic tangent, with no unit.

**It fails when:** NaN propagates; no error is returned.

**Method:** Calls libm hyperbolic tangent.

### atan2

**In plain words:** Gives the direction angle of a point from its two coordinates. Use it to preserve the correct quadrant.

**Inputs:** `self`: vertical coordinate; `other`: horizontal coordinate; any values in the same unit.

**Result:** Angle in rad, from -pi to pi inclusive.

**It fails when:** NaN inputs give NaN; no error is returned.

**Method:** Calls libm two-coordinate inverse tangent.

### hypot

**In plain words:** Gives the straight distance from two perpendicular distances. Use it without first squaring very large or small numbers.

**Inputs:** `self`, `other`: any values in the same length unit.

**Result:** Distance in the input unit.

**It fails when:** A result too large gives infinity; no error is returned.

**Method:** Calls libm hypotenuse.

### is_nan

**In plain words:** Tells you whether a number is marked as not a number. Use it to detect an invalid numerical result.

**Inputs:** `self`: any value, in any unit.

**Result:** Boolean: true for NaN, false otherwise.

**It fails when:** It does not fail.

**Method:** Tests the floating-point NaN property.

### is_finite

**In plain words:** Tells you whether a number is finite. Use it before accepting a calculated value.

**Inputs:** `self`: any value, in any unit.

**Result:** Boolean: false for NaN or either infinity, true otherwise.

**It fails when:** It does not fail.

**Method:** Tests the floating-point finite property.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
