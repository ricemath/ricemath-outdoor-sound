# ricemath-outdoor-sound

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

## In plain words

This library tells you how loud a sound is at a place far from where it started.
It follows the sound across air, over ground and around a wall.

**What you can do with it:**

- Estimate the <abbr title="A measure of sound on a scale that uses ratios">level</abbr> of a small <abbr title="The object or line that makes sound">source</abbr> at a set distance with [`point_source_level`](#point_source_level).
- Find how much the level drops when the listener moves with [`divergence_between`](#divergence_between).
- Find how much sound the air removes with [`attenuation_coefficient`](#attenuation_coefficient).
- Find how much a wall cuts the sound with [`barrier_attenuation`](#barrier_attenuation).
- Find how <abbr title="Sound sent back from the ground toward the listener">ground reflection</abbr> changes the level with [`two_ray_excess_attenuation`](#two_ray_excess_attenuation).
- Add the losses into one level at the listener with [`receiver_level`](#receiver_level).

**Who uses it:**

- An environmental consultant checks whether a pump or fan will be heard at a nearby house.
- A road or rail planner tests whether a noise wall protects a row of homes.
- A programmer writes a <abbr title="A map of sound levels over an area">noise map</abbr> and needs checked formulas that give the same result on every platform.

**Main topics:**

- <abbr title="Loss of sound energy as sound travels through air">Air absorption</abbr>: air removes sound over long paths. See [acoustic attenuation](https://en.wikipedia.org/wiki/Acoustic_attenuation).
- <abbr title="The decrease in sound level as energy spreads away from a source">Spreading</abbr>: sound thins out as it moves away from its source. See the [inverse-square law](https://en.wikipedia.org/wiki/Inverse-square_law).
- Ground reflection: soft ground and hard ground send back different amounts of sound. See [acoustic impedance](https://en.wikipedia.org/wiki/Acoustic_impedance).
- Barriers: a wall blocks sound, and some sound still bends over its top. See [noise barriers](https://en.wikipedia.org/wiki/Noise_barrier).
- Bent sound paths: changes in <abbr title="The distance sound travels in one second">sound speed</abbr> with height curve the path. See [refraction](https://en.wikipedia.org/wiki/Refraction).
- Combined levels: you add all losses to get one level, and you can weight it for human hearing. See [A-weighting](https://en.wikipedia.org/wiki/A-weighting).

**Worked example:** A pump has a <abbr title="Source power expressed relative to a reference power">sound power level</abbr> of 90 <abbr title="Decibels relative to one picowatt, one trillionth of a watt">dB re 1 pW</abbr>. It sends sound equally in all directions, so the <abbr title="Power in the chosen direction divided by power from an equal source that radiates equally in all directions">directivity factor</abbr> is 1. Call `point_source_level(90.0, 1.0, 1.0)`. The result is 79.0 <abbr title="Decibels relative to a sound pressure of 20 millionths of a pascal">dB re 20 micropascals</abbr> at 1 m. Then call `divergence_between(1.0, 10.0)`. It returns 20 dB. At 10 m the level is about 59.0 dB.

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
- **<abbr title="Resistance to air flow per unit thickness of a material">Flow resistivity</abbr>:** how strongly a material resists air flow, in pascal seconds per square metre (Pa s/m²).
- **[Reflection coefficient](https://en.wikipedia.org/wiki/Reflection_coefficient):** a number that describes the size and timing of a reflected wave relative to the incoming wave.
- **[Complex number](https://en.wikipedia.org/wiki/Complex_number):** two parts, called real and imaginary, that can describe both wave size and timing.
- **[Phase](https://en.wikipedia.org/wiki/Phase_(waves)):** the position within a wave cycle, expressed as an angle.
- **[Radian (rad)](https://en.wikipedia.org/wiki/Radian):** an angle unit, with 2 pi radians in a full turn.
- **[Cosine](https://en.wikipedia.org/wiki/Trigonometric_functions):** an angle measure that is 1 straight into a surface and 0 along it when the angle starts at the surface normal.
- **[Normal](https://en.wikipedia.org/wiki/Normal_(geometry)):** a direction at a right angle to a surface.
- **[Ray](https://en.wikipedia.org/wiki/Ray_(optics)):** a path that sound follows in the model.
- **[Interference](https://en.wikipedia.org/wiki/Wave_interference):** the increase or decrease in sound when waves combine.
- **[Fresnel number](https://en.wikipedia.org/wiki/Fresnel_number):** a measure of the extra path around an edge compared with the wavelength, with no unit.
- **[Refraction](https://en.wikipedia.org/wiki/Refraction):** the bending of a sound path when sound speed changes with height.
- **[Gradient](https://en.wikipedia.org/wiki/Gradient):** the change in sound speed per metre of height, in inverse seconds (1/s).
- **Shadow zone:** a region that the model's direct rays cannot reach.
- **[Band](https://en.wikipedia.org/wiki/Frequency_band):** a range of sound frequencies represented by one level.
- **[A weighting](https://en.wikipedia.org/wiki/A-weighting):** corrections to band levels that approximate the ear's response to frequency.
- **[Kelvin (K)](https://en.wikipedia.org/wiki/Kelvin):** the temperature unit whose zero is absolute zero; add 273.15 to degrees Celsius.
- **[Pascal (Pa)](https://en.wikipedia.org/wiki/Pascal_(unit)):** the unit of pressure.
- **[Finite](https://en.wikipedia.org/wiki/NaN):** a number that is neither infinite nor NaN, which means “not a number”.
- **[Precision](https://en.wikipedia.org/wiki/Floating-point_arithmetic):** the amount of detail that a stored number can retain.
- **[f32 and f64](https://en.wikipedia.org/wiki/Floating-point_arithmetic):** Rust floating-point types that use 32 bits and 64 bits respectively.
- **[Boolean](https://en.wikipedia.org/wiki/Boolean_data_type):** a value that is either true or false.
- **[Porous](https://en.wikipedia.org/wiki/Porosity):** containing spaces through which air can move.
- **[Coefficient](https://en.wikipedia.org/wiki/Coefficient):** a number that scales a quantity in a calculation.
- **[Linear profile](https://en.wikipedia.org/wiki/Linear_function):** a model in which a quantity changes by the same amount for each step in height.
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

- **[Underflow](https://en.wikipedia.org/wiki/Arithmetic_underflow):** a nonzero result too small to retain its full precision in the chosen number type.
- **[Hypotenuse](https://en.wikipedia.org/wiki/Hypotenuse):** the longest side of a right triangle, opposite its right angle.
- **[Atan2](https://en.wikipedia.org/wiki/Atan2):** a function that finds a direction angle from two coordinates while retaining its quadrant.
- **[Absolute value](https://en.wikipedia.org/wiki/Absolute_value):** the size of a number without its sign.
- **[Plane wave](https://en.wikipedia.org/wiki/Plane_wave):** a wave whose points of equal phase form parallel planes.
- **[Specular reflection](https://en.wikipedia.org/wiki/Specular_reflection):** reflection with equal incoming and outgoing angles measured from the surface normal.
- **[Sound energy](https://en.wikipedia.org/wiki/Sound_energy):** energy carried by the pressure and motion of a sound wave.
- **[Vector](https://en.wikipedia.org/wiki/Euclidean_vector):** a quantity described by components that give its size and direction.
- **[Inverse function](https://en.wikipedia.org/wiki/Inverse_function):** a function that reverses another function’s input-to-output relation on a stated range.
- **[Power law](https://en.wikipedia.org/wiki/Power_law):** a relation that raises an input to a fixed power and multiplies by a constant.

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

The plain form `fresnel_number` takes `f64`; `fresnel_number_f32` takes `f32` and rounds its result once; `fresnel_number_u` takes measured numbers; and `fresnel_number_ratio` takes integers and exact ratios. For example, `fresnel_number(0.5_f64, 0.25)` returns `Ok(4.0)`, `fresnel_number_f32(0.5_f32, 0.25)` returns `Ok(4.0)`, `fresnel_number_u(Measured::exact(0.5), Measured::exact(0.25))` returns a measured value of 4, and `fresnel_number_ratio((1, 2), (1, 4))` returns an exact fraction equal to 4. A ratio result is exact when its formula uses only addition, subtraction, multiplication, division and whole-number powers; other ratio forms round each input once to `f64` and return the plain form's result. An integer that `f64` cannot hold exactly is an error. The complete list is in `docs/number-forms.tsv`.

## Air absorption

### saturation_pressure_ratio

**Sources:** Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named. <!-- bibliography:begin -->

Withdrawn: see [WITHDRAWN.md](../WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**More detail:** The result is the [saturation vapour pressure](https://en.wikipedia.org/wiki/Vapour_pressure_of_water) of water at the given temperature, divided by the reference pressure of 101325 Pa. The saturation vapour pressure rises quickly as the temperature rises. The ISO 9613-1 equation gives a pure ratio with no unit. The input must be a finite temperature above 0 K.

**How it fits:** [`molar_concentration_water_vapour`](#molar_concentration_water_vapour) uses this ratio to turn a humidity reading into a water share. You rarely call this function alone.

**Inputs:**

- `temperature` (K): air temperature; finite and greater than 0.

**Result:** Saturation pressure divided by 101325 Pa, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the saturation pressure equation of ISO 9613-1.

### molar_concentration_water_vapour

**Sources:** Rickley, E. J. and Fleming, G. G. 1998, Computing the Absorption of Sound by the Atmosphere, DTS-34-FA853-LR2, eq. 4: formula, read directly. Method: `docs/methods/absorption.md#molar_concentration_water_vapour`. <!-- bibliography:begin -->

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**More detail:** The result is the share of air molecules that are water, in percent. It multiplies the [relative humidity](https://en.wikipedia.org/wiki/Relative_humidity) by the saturation pressure ratio, then divides by the air pressure relative to the same reference pressure. The method follows ISO 9613-1. Humidity must lie from 0 to 100 percent, and temperature and pressure must be finite and above 0.

**How it fits:** This function uses the same relation as [`saturation_pressure_ratio`](#saturation_pressure_ratio) for the temperature step. Its result feeds [`relaxation_frequency_oxygen`](#relaxation_frequency_oxygen), [`relaxation_frequency_nitrogen`](#relaxation_frequency_nitrogen) and [`attenuation_coefficient`](#attenuation_coefficient).

**Inputs:**

- `relative_humidity` (%): air moisture relative to saturation; finite, from 0 to 100 inclusive.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Water vapour molar concentration, in percent.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### relaxation_frequency_oxygen

**Sources:** Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named. <!-- bibliography:begin -->

Withdrawn: see [WITHDRAWN.md](../WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**More detail:** Oxygen molecules exchange sound energy through [molecular relaxation](https://en.wikipedia.org/wiki/Relaxation_(physics)). Water vapour speeds up this process, so the frequency grows with the water concentration. The ISO 9613-1 equation scales the result with air pressure. The result is in Hz.

**How it fits:** Take the water concentration from [`molar_concentration_water_vapour`](#molar_concentration_water_vapour). [`attenuation_coefficient`](#attenuation_coefficient) needs this value, together with [`relaxation_frequency_nitrogen`](#relaxation_frequency_nitrogen), for its air loss.

**Inputs:**

- `molar_concentration` (%): water molecule share; finite and at least 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Oxygen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### relaxation_frequency_nitrogen

**Sources:** Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named. <!-- bibliography:begin -->

Withdrawn: see [WITHDRAWN.md](../WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**More detail:** Nitrogen molecules also exchange sound energy through [molecular relaxation](https://en.wikipedia.org/wiki/Relaxation_(physics)). This frequency depends on temperature and on the water concentration. The ISO 9613-1 equation scales the result with air pressure. The result is in Hz.

**How it fits:** This is the partner of [`relaxation_frequency_oxygen`](#relaxation_frequency_oxygen). Both feed [`attenuation_coefficient`](#attenuation_coefficient).

**Inputs:**

- `molar_concentration` (%): water molecule share; finite and at least 0.
- `temperature` (K): air temperature; finite and greater than 0.
- `pressure` (Pa): air pressure; finite and greater than 0.

**Result:** Nitrogen relaxation frequency, in Hz.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### attenuation_coefficient

**Sources:** Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named. <!-- bibliography:begin -->

Withdrawn: see [WITHDRAWN.md](../WITHDRAWN.md).

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**More detail:** The result is the drop in sound level for each metre of path, in dB/m. Two [relaxation](https://en.wikipedia.org/wiki/Relaxation_(physics)) processes, one for oxygen and one for nitrogen, add to a classical term that grows with the square of the frequency. The equation is the one in ISO 9613-1. The code uses stable forms for the frequency terms so that small values keep their precision. Multiply the result by the path length to get the loss in dB.

**How it fits:** Get the relaxation frequencies from [`relaxation_frequency_oxygen`](#relaxation_frequency_oxygen) and [`relaxation_frequency_nitrogen`](#relaxation_frequency_nitrogen). Pass the loss to [`receiver_level`](#receiver_level) as one of its loss terms.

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

**Sources:** Derived in this repository: see `docs/methods/spreading.md#point_source_level`. <!-- bibliography:begin -->

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**More detail:** The result is the [sound pressure level](https://en.wikipedia.org/wiki/Sound_pressure) at the receiver. Sound from a small source spreads over a sphere, so its energy falls with the square of the distance. That gives a loss of about 6 dB for each doubling of distance. The directivity factor raises or lowers the level for the direction of the receiver.

**How it fits:** [`divergence_between`](#divergence_between) gives only the spreading change between two distances. [`line_source_level`](#line_source_level) and [`finite_line_source_level`](#finite_line_source_level) handle sources that are long, such as a road.

**Inputs:**

- `sound_power_level` (dB re 1 pW): source sound power level; any finite value.
- `directivity_factor` (no unit): power ratio in the receiver direction compared with an equal source in all directions; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses spherical spreading with the supplied directivity factor.

### divergence_between

**Sources:** Derived in this repository: see `docs/methods/spreading.md#divergence_between`. <!-- bibliography:begin -->

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**More detail:** The result is the change in level when you move from one distance to another, with [spherical spreading](https://en.wikipedia.org/wiki/Inverse-square_law). It is 20 times the base-ten [logarithm](https://en.wikipedia.org/wiki/Logarithm) of the ratio of the distances. A longer new distance gives a positive loss, and a shorter one gives a negative loss. The code falls back to a logarithm of each distance when the ratio is extreme.

**How it fits:** Use it when you know the level at one distance and need it at another. [`point_source_level`](#point_source_level) gives the absolute level for a source of known power.

**Inputs:**

- `reference_distance` (m): starting source-to-receiver distance; finite and greater than 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Spreading loss in dB; negative when the new distance is smaller.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### line_source_level

**Sources:** Derived in this repository: see `docs/methods/spreading.md#line_source_level`. <!-- bibliography:begin -->

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**More detail:** A long straight line of independent point sources, such as steady traffic, adds the [sound energy](https://en.wikipedia.org/wiki/Sound_energy) of all its parts. For an infinite line the energy falls with distance, not with its square, so the level drops about 3 dB for each doubling of distance. The model treats the sources as independent, so it adds energy, not pressure. It is a good model near a long line and a poor one far away, where the line looks finite.

**How it fits:** For a line with ends, use [`finite_line_source_level`](#finite_line_source_level). For one small source, use [`point_source_level`](#point_source_level).

**Inputs:**

- `sound_power_level` (dB re 1 pW per m): sound power level per metre of line; any finite value.
- `distance` (m): perpendicular distance to the line; finite and greater than 0.

**Result:** Sound pressure level in dB re 20 micropascals.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Adds the sound energy of an infinite line of independent point sources.

### finite_line_source_level

**Sources:** Derived in this repository: see `docs/methods/spreading.md#finite_line_source_level`. <!-- bibliography:begin -->

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**More detail:** A line segment is the sum of many small sources between two end angles. The result depends on the angle that the segment fills as seen from the receiver. The code takes the difference of the two angles with [atan2](https://en.wikipedia.org/wiki/Atan2), so a distant or short segment keeps its precision. A very long segment gives the level of [`line_source_level`](#line_source_level).

**How it fits:** Use this function when the segment length matters. For a short segment far away, it follows the trend of [`point_source_level`](#point_source_level).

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

**Sources:** Delany, M. E. and Bazley, E. N. 1970, Acoustical properties of fibrous absorbent materials, missing: formula, not read. Method: `docs/methods/reflection.md#delany_bazley_impedance`. <!-- bibliography:begin -->

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**More detail:** The model describes a [porous](https://en.wikipedia.org/wiki/Porosity) ground, such as grass or soil, with one number: the flow resistivity. Delany and Bazley fitted simple power laws to measurements on fibrous materials. The result is a [complex number](https://en.wikipedia.org/wiki/Complex_number) that gives the normalized [impedance](https://en.wikipedia.org/wiki/Acoustic_impedance) of the ground. The code does not enforce the model’s validity range, so check that range for your material.

**How it fits:** Pass the result to [`plane_wave_reflection_coefficient`](#plane_wave_reflection_coefficient) to find how much sound the ground reflects. The next step is [`two_ray_excess_attenuation`](#two_ray_excess_attenuation).

**Inputs:**

- `frequency` (Hz): sound frequency; finite and greater than 0.
- `flow_resistivity` (Pa s/m²): resistance to air flow through the ground; finite and greater than 0.

**Result:** Complex normalized ground impedance, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the one-parameter Delany-Bazley ground model.

### plane_wave_reflection_coefficient

**Sources:** Derived in this repository: see `docs/methods/reflection.md#plane_wave_reflection_coefficient`. <!-- bibliography:begin -->

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**More detail:** When a plane wave hits the ground, part of it reflects. The [reflection coefficient](https://en.wikipedia.org/wiki/Reflection_coefficient) gives the size and [phase](https://en.wikipedia.org/wiki/Phase_(waves)) of the reflected wave compared with the incoming wave. It follows from the ground impedance and the cosine of the angle from the normal. The coefficient can also reverse the wave’s sign, so softness alone does not determine its size.

**How it fits:** Take the impedance from [`delany_bazley_impedance`](#delany_bazley_impedance) and the angle from [`specular_cos_angle`](#specular_cos_angle). [`two_ray_excess_attenuation`](#two_ray_excess_attenuation) uses the result.

**Inputs:**

- `impedance` (no unit): complex normalized surface impedance; finite real part at least 0 and any finite imaginary part.
- `cos_angle` (no unit): cosine of the incoming angle from the surface normal; finite, from 0 to 1 inclusive.

**Result:** Complex reflection coefficient, with no unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the plane-wave impedance relation with stable complex division.

## Ground paths

### path_length_difference

**Sources:** Derived in this repository: see `docs/methods/ground.md#path_length_difference`. <!-- bibliography:begin -->

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**More detail:** Sound from a source reaches the receiver by a direct path and by a path that bounces off the ground. The difference between the two lengths sets the phase shift that decides if the waves add or cancel. The code uses a [quotient](https://en.wikipedia.org/wiki/Quotient) form so that it does not subtract two nearly equal lengths.

**How it fits:** [`two_ray_excess_attenuation`](#two_ray_excess_attenuation) needs this difference for its phase. [`specular_cos_angle`](#specular_cos_angle) uses the same geometry.

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### specular_cos_angle

**Sources:** Derived in this repository: see `docs/methods/ground.md#specular_cos_angle`. <!-- bibliography:begin -->

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**More detail:** At the bounce point the angle of the reflected ray equals the angle of the incoming ray. The [cosine](https://en.wikipedia.org/wiki/Sine_and_cosine) of that angle from the ground normal is the sum of the two heights divided by the reflected path length. The value lies from 0 to 1 for a source and receiver above the ground.

**How it fits:** Pass the result to [`plane_wave_reflection_coefficient`](#plane_wave_reflection_coefficient). The path geometry matches [`path_length_difference`](#path_length_difference).

**Inputs:**

- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the source and receiver heights and the reflected path length.

### two_ray_excess_attenuation

**Sources:** Derived in this repository: see `docs/methods/ground.md#two_ray_excess_attenuation`. <!-- bibliography:begin -->

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**More detail:** The receiver hears a direct wave and a wave reflected by the ground. The code adds the two as [complex numbers](https://en.wikipedia.org/wiki/Complex_number), so the [interference](https://en.wikipedia.org/wiki/Wave_interference) can raise or lower the level. The result is compared with the direct path alone. A negative result means the ground raises the level.

**How it fits:** It builds on [`path_length_difference`](#path_length_difference), [`specular_cos_angle`](#specular_cos_angle) and [`plane_wave_reflection_coefficient`](#plane_wave_reflection_coefficient). [`ground_attenuation_alternative`](#ground_attenuation_alternative) is a simpler way to estimate ground effect.

![A source and a receiver above the ground, joined by a direct path and by a path that bounces off the ground](../images/ground-reflection.svg)

*The direct and reflected paths. Illustration, not to scale.*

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

**Sources:** Boeker, E. R. and others 2008, Integrated Noise Model (INM) Version 7.0 Technical Manual, FAA-AEE-08-01, eq. 3-34, pp. 90-91: formula, read directly. Method: `docs/methods/barrier.md#barrier_path_difference`. <!-- bibliography:begin -->

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**More detail:** A wall forces sound to bend over its top, so the path is longer than the straight line. The result is the length of the path over the top minus the length of the direct line. The code uses [cross products](https://en.wikipedia.org/wiki/Cross_product) of vectors, which keep precision near the direct line. The sign tells you if the top is above or below the direct line.

**How it fits:** Pass the result to [`fresnel_number`](#fresnel_number). The Fresnel number then feeds [`barrier_attenuation`](#barrier_attenuation) and [`kurze_anderson_attenuation`](#kurze_anderson_attenuation).

![A source and a receiver with a wall between them; the sound path over the top of the wall is longer than the blocked straight line](../images/barrier-path.svg)

*The path over a barrier. Illustration, not to scale.*

**Inputs:**

- `source` (m): source coordinates `[x, y]`; each coordinate finite.
- `edge` (m): barrier edge coordinates `[x, y]`; each coordinate finite.
- `receiver` (m): listener coordinates `[x, y]`; each finite, with receiver x greater than source x.

**Result:** Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses cross products to avoid loss of precision near the direct line.

**Uncertainty:** [`barrier_path_difference_u`](#barrier_path_difference) takes one `Measured` for each of the six coordinates (source x and y, edge x and y, receiver x and y). [`barrier_path_difference_propagate`](#barrier_path_difference) takes arrays and gives the gradient. Two of the three points the same give no single slope, so the output is unavailable.

### fresnel_number

**Sources:** Boeker, E. R. and others 2008, Integrated Noise Model (INM) Version 7.0 Technical Manual, FAA-AEE-08-01, eq. 3-36, pp. 90-91: formula, read directly. Method: `docs/methods/barrier.md#fresnel_number`. <!-- bibliography:begin -->

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**More detail:** The [Fresnel number](https://en.wikipedia.org/wiki/Fresnel_number) compares the extra path with the wavelength. A large number means a strong shadow behind the barrier. A negative number means the receiver can see the source, and the code keeps it. The code scales the path difference by the wavelength.

**How it fits:** Take the path difference from [`barrier_path_difference`](#barrier_path_difference). Both [`barrier_attenuation`](#barrier_attenuation) and [`kurze_anderson_attenuation`](#kurze_anderson_attenuation) use the result.

**Inputs:**

- `path_difference` (m): signed extra path length; any finite value.
- `wavelength` (m): sound wavelength, in the same length unit as the path difference; finite and greater than 0.

**Result:** Signed Fresnel number, with no unit; negative values are retained.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Scales the path difference by the wavelength.

### barrier_attenuation

**Sources:** Bundesrepublik Deutschland 2014, Sechzehnte Verordnung zur Durchfuehrung des Bundes-Immissionsschutzgesetzes (16. `BImSchV`), Anlage 2 (Schall 03), section 6, Gl. 21: formula, read directly. Maekawa, Z. 1968, Noise reduction by screens, missing: see-also, not read. Method: `docs/methods/barrier.md#barrier_attenuation`. <!-- bibliography:begin -->

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**More detail:** The loss behind a barrier grows with the [Fresnel number](https://en.wikipedia.org/wiki/Fresnel_number), and it grows slowly at large values. The equation has the form in ISO 9613-2, and you supply its coefficients. The code sets no upper limit, so apply any cap that your standard needs. The result is in dB.

**How it fits:** Use [`fresnel_number`](#fresnel_number) to find the input. [`kurze_anderson_attenuation`](#kurze_anderson_attenuation) is a one-input alternative with fixed coefficients.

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

**Sources:** Boeker, E. R. and others 2008, Integrated Noise Model (INM) Version 7.0 Technical Manual, FAA-AEE-08-01, eq. 3-35, pp. 90-91: formula, read directly. Federal Aviation Administration 2022, Aviation Environmental Design Tool (AEDT) Version 3e Technical Manual, eq. 4-41, p. 206: formula, read directly. Kurze, U. J. and Anderson, G. S. 1971, Sound attenuation by barriers, missing: see-also, not read. Method: `docs/methods/barrier.md#kurze_anderson_attenuation`. <!-- bibliography:begin -->

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**More detail:** Kurze and Anderson fitted a smooth curve to barrier measurements. The curve gives the loss from the [Fresnel number](https://en.wikipedia.org/wiki/Fresnel_number) with one formula. At zero the result is 5 dB, and the code treats this case on its own. It is an approximation, so the result is an estimate.

**How it fits:** Use it with the output of [`fresnel_number`](#fresnel_number). For your own coefficients, use [`barrier_attenuation`](#barrier_attenuation).

**Inputs:**

- `fresnel_number` (no unit): extra path measure relative to the wavelength; finite and at least 0.

**Result:** Barrier attenuation in dB; the value at zero is 5 dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the Kurze-Anderson approximation with a separate zero case.

## Bent sound paths

### ray_radius_of_curvature

**Sources:** Derived in this repository: see `docs/methods/refraction.md#ray_radius_of_curvature`. <!-- bibliography:begin -->

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**More detail:** When sound speed changes with height, sound rays bend by [refraction](https://en.wikipedia.org/wiki/Refraction). For a linear change of speed, a ray follows a circle. The radius of that circle depends on the speed at the launch point, the launch angle and the speed gradient. A larger gradient gives a smaller radius, which means a stronger bend.

**How it fits:** [`ray_height`](#ray_height) uses the same circle to find the ray height. [`shadow_zone_distance`](#shadow_zone_distance) uses the same model.

**Inputs:**

- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.

**Result:** Ray radius in m.

**It fails when:** An input breaks a limit above, the gradient is zero, or the result is not finite.

**Method:** Uses the circular ray relation for a linear sound speed profile.

### ray_height

**Sources:** Derived in this repository: see `docs/methods/refraction.md#ray_height`. <!-- bibliography:begin -->

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**More detail:** The result is how high a ray lies above its launch point after a horizontal distance. The ray follows a circle under [refraction](https://en.wikipedia.org/wiki/Refraction), as in [`ray_radius_of_curvature`](#ray_radius_of_curvature). The code uses a stable form, so a very small gradient gives the straight-ray result. The height can be negative when the ray bends down.

**How it fits:** Use it with [`ray_radius_of_curvature`](#ray_radius_of_curvature) to follow a ray. [`shadow_zone_distance`](#shadow_zone_distance) finds where rays no longer reach the ground.

**Inputs:**

- `sound_speed` (m/s): sound speed at the reference height; finite and greater than 0.
- `gradient` (1/s): change in sound speed per metre of height; any finite value.
- `launch_angle` (rad): initial ray angle above horizontal; finite and strictly between -pi/2 and pi/2.
- `distance` (m): horizontal distance from the launch point; finite and at least 0.

**Result:** Ray height relative to the launch point in m; it can be negative.

**It fails when:** An input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite.

**Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### shadow_zone_distance

**Sources:** Derived in this repository: see `docs/methods/refraction.md#shadow_zone_distance`. <!-- bibliography:begin -->

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**More detail:** In air where sound speed falls with height, [refraction](https://en.wikipedia.org/wiki/Refraction) bends rays up and leaves a shadow zone near the ground. The boundary distance is the sum of the two horizontal distances from the source and receiver to a ray’s ground contact. The code finds it with circular rays for a linear speed profile with a negative gradient. Real weather is less regular, so use the result as an estimate.

**How it fits:** This function uses the same ray model as [`ray_radius_of_curvature`](#ray_radius_of_curvature) and [`ray_height`](#ray_height). [`meteorological_correction`](#meteorological_correction) treats weather in a different way.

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

**Sources:** Bundesrepublik Deutschland 2014, Sechzehnte Verordnung zur Durchfuehrung des Bundes-Immissionsschutzgesetzes (16. `BImSchV`), Anlage 2 (Schall 03), section 6, Gl. 10 and 29: formula, read directly. Method: `docs/methods/budget.md#receiver_level`. <!-- bibliography:begin -->

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**More detail:** The result is the [sound pressure level](https://en.wikipedia.org/wiki/Sound_pressure) at the receiver. It starts from the source power level, adds the direction correction and subtracts the sum of the loss terms that you give. The code does not check what the terms mean, so make sure that they include the spreading and the reference conversion. The structure follows ISO 9613-2.

**How it fits:** Supply the losses from [`attenuation_coefficient`](#attenuation_coefficient), [`barrier_attenuation`](#barrier_attenuation), [`ground_attenuation_alternative`](#ground_attenuation_alternative) and similar calls. [`a_weighted_level`](#a_weighted_level) then combines the bands.

**Inputs:**

- `sound_power_level` (dB re 1 pW): source sound power level; any finite value.
- `directivity_correction` (dB): level change in the receiver direction; any finite value.
- `attenuations` (dB): list of level losses; each entry finite, including negative values; an empty list is valid.

**Result:** Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### meteorological_correction

**Sources:** Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named. <!-- bibliography:begin -->

Withdrawn: see [WITHDRAWN.md](../WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**More detail:** The weather correction converts a favourable-weather [sound pressure level](https://en.wikipedia.org/wiki/Sound_pressure) into a long-term average when you subtract it. The ISO 9613-2 relation reduces the correction as the source and receiver heights grow relative to the distance. You give the constant C0, which states how often the weather helps. The result is in dB.

**How it fits:** Combine it with the other terms in [`receiver_level`](#receiver_level). [`shadow_zone_distance`](#shadow_zone_distance) shows the opposite case of strong bending.

**Inputs:**

- `c0` (dB): caller-supplied weather constant; finite and at least 0.
- `source_height` (m): source height above ground; finite and at least 0.
- `receiver_height` (m): receiver height above ground; finite and at least 0.
- `distance` (m): horizontal source-to-receiver distance; finite and greater than 0.

**Result:** Weather correction in dB.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### a_weighted_level

**Sources:** European Commission 2015, Commission Directive (EU) 2015/996 establishing common noise assessment methods, eq. 2.1.1: formula, read directly. Method: `docs/methods/budget.md#a_weighted_level`. <!-- bibliography:begin -->

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**More detail:** The [A weighting](https://en.wikipedia.org/wiki/A-weighting) approximates the response of the human ear. This function adds the energy of all frequency bands and converts the sum back to dB. The code removes the largest corrected level before it sums, so the exponentials do not [overflow](https://en.wikipedia.org/wiki/Arithmetic_overflow). Levels add as energy, so two equal levels give 3 dB more than one.

**How it fits:** Pass band levels from [`receiver_level`](#receiver_level), one for each band. The result is the single number that rules often use.

**Inputs:**

- `band_levels` (dB): nonempty list of sound levels; each entry finite.
- `a_corrections` (dB): hearing corrections in matching band order; each entry finite and list length equal to `band_levels`.

**Result:** Combined A-weighted level in dB, with the same reference as the band levels.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### ground_attenuation_alternative

**Sources:** Bundesrepublik Deutschland 2014, Sechzehnte Verordnung zur Durchfuehrung des Bundes-Immissionsschutzgesetzes (16. `BImSchV`), Anlage 2 (Schall 03), section 6, Gl. 14: formula, read directly. Method: `docs/methods/budget.md#ground_attenuation_alternative`. <!-- bibliography:begin -->

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**More detail:** This is a simple way to estimate the [attenuation](https://en.wikipedia.org/wiki/Acoustic_attenuation) from grass or soil. The ISO 9613-2 alternative equation uses the average height above ground and the distance. The result is never below 0 dB. It is less detailed than the wave model in [`two_ray_excess_attenuation`](#two_ray_excess_attenuation).

**How it fits:** Use it as a loss term in [`receiver_level`](#receiver_level). Use [`two_ray_excess_attenuation`](#two_ray_excess_attenuation) for a detailed ground model.

**Inputs:**

- `mean_height` (m): mean sound path height above ground; finite and at least 0.
- `distance` (m): distance from the source; finite and greater than 0.

**Result:** Ground attenuation in dB, at least 0.

**It fails when:** An input breaks a limit above, or the result is not finite.

**Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

## Complex numbers

### new

**In plain words:** Stores the two parts of a complex number together. Use Complex::new when you supply a ground impedance or reflection coefficient.

**More detail:** This function builds a [complex number](https://en.wikipedia.org/wiki/Complex_number) from a real part and an imaginary part. It does no calculation. A complex number lets the library keep the size and [phase](https://en.wikipedia.org/wiki/Phase_(waves)) of a wave in one value.

**How it fits:** The ground functions, such as [`delany_bazley_impedance`](#delany_bazley_impedance) and [`plane_wave_reflection_coefficient`](#plane_wave_reflection_coefficient), return this type.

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

**More detail:** This function converts a 64-bit [floating-point](https://en.wikipedia.org/wiki/Floating-point_arithmetic) number to the type that you use. For f64 the value does not change. For f32 the value rounds to the nearest number that fits, and a very large value becomes infinite.

**How it fits:** [`to_f64`](#to_f64) does the reverse. The other numeric methods work on the type that this call returns.

**Inputs:** `v`: any f64 value, including NaN and infinities.

**Result:** Nearest representable value in T; conversion to f32 can round or become infinite.

**It fails when:** No error is returned.

**Method:** Uses a Rust numeric conversion.

### to_f64

**In plain words:** Converts a number to double precision. Use it when a caller needs an f64 value.

**More detail:** This function converts a value to a 64-bit [floating-point](https://en.wikipedia.org/wiki/Floating-point_arithmetic) number. An f32 value converts exactly, because f64 has more precision. Use it when you need to compare or print a result.

**How it fits:** [`from_f64`](#from_f64) does the reverse.

**Inputs:** `self`: any value of T.

**Result:** The value as f64; finite f32 values convert exactly.

**It fails when:** No error is returned.

**Method:** Uses a Rust numeric conversion.

### abs

**In plain words:** Gives the size of a number without its sign. Use it to compare the size of a difference.

**More detail:** The [absolute value](https://en.wikipedia.org/wiki/Absolute_value) drops the sign of a number. The code clears the sign bit through the float type. NaN stays NaN.

**How it fits:** Use it before [`ln`](#ln) or [`sqrt`](#sqrt) when you must meet a domain limit. [`hypot`](#hypot) gives a length from two parts.

**Inputs:** `self`: any value; its unit is retained.

**Result:** Absolute value in the input unit; NaN remains NaN.

**It fails when:** No error is returned.

**Method:** Clears the sign through the float implementation.

### min

**In plain words:** Chooses the smaller of two numbers. Use it to apply an upper bound.

**More detail:** This function returns the smaller of two numbers. It uses an ordered comparison of [floating-point numbers](https://en.wikipedia.org/wiki/Floating-point_arithmetic). When `self` is NaN, it returns `other`, so a NaN does not spread.

**How it fits:** [`max`](#max) gives the larger value. The two together can limit a value to a range.

**Inputs:** `self`, `other`: any values in the same unit.

**Result:** Smaller value in the input unit; returns `other` when `self` is NaN.

**It fails when:** No error is returned.

**Method:** Uses an ordered comparison.

### max

**In plain words:** Chooses the larger of two numbers. Use it to apply a lower bound.

**More detail:** This function returns the larger of two numbers. It uses an ordered comparison of [floating-point numbers](https://en.wikipedia.org/wiki/Floating-point_arithmetic). When `self` is NaN, it returns `other`, so a NaN does not spread.

**How it fits:** [`min`](#min) gives the smaller value. The two together can limit a value to a range.

**Inputs:** `self`, `other`: any values in the same unit.

**Result:** Larger value in the input unit; returns `other` when `self` is NaN.

**It fails when:** No error is returned.

**Method:** Uses an ordered comparison.

### sqrt

**In plain words:** Gives the number whose square matches the input. Use it to recover a length from a squared length.

**More detail:** The [square root](https://en.wikipedia.org/wiki/Square_root) of a number is the value that gives the number when you multiply it by itself. The code calls the libm routine. A negative input has no real result, so check the limit first.

**How it fits:** [`hypot`](#hypot) gives the root of a sum of squares without overflow. [`powf`](#powf) gives other powers.

**Inputs:** `self`: any value; nonnegative values have real roots.

**Result:** Square root; its unit is the square root of the input unit.

**It fails when:** Negative inputs give NaN; no error is returned.

**Method:** Calls libm square root.

### exp

**In plain words:** Gives the natural exponential of a number. Use it when a change follows a steady growth or decay rate.

**More detail:** The [exponential function](https://en.wikipedia.org/wiki/Exponential_function) raises the number e, about 2.718, to the input power. The code calls the libm routine. A large input gives an infinite result.

**How it fits:** [`exp_m1`](#exp_m1) is better for inputs near 0. [`exp10`](#exp10) uses base ten, and [`ln`](#ln) is the inverse.

**Inputs:** `self`: any value, with no unit.

**Result:** Natural exponential, with no unit.

**It fails when:** Overflow gives infinity; no error is returned.

**Method:** Calls libm exponential.

### exp_m1

**In plain words:** Gives the change from one in a natural exponential. Use it to keep small changes accurate.

**More detail:** This function computes the natural [exponential](https://en.wikipedia.org/wiki/Exponential_function) of the input, minus one. For a small input, the plain form loses digits in the subtraction, so this form keeps them. The code calls the libm routine.

**How it fits:** Use it in place of [`exp`](#exp) when the input is near 0. [`ln_1p`](#ln_1p) is the inverse.

**Inputs:** `self`: any value, with no unit.

**Result:** Natural exponential minus one, with no unit.

**It fails when:** Overflow gives infinity; no error is returned.

**Method:** Calls the libm exponential-minus-one function.

### ln

**In plain words:** Gives the natural logarithm of a number. Use it to work with ratios on a logarithmic scale.

**More detail:** The natural [logarithm](https://en.wikipedia.org/wiki/Natural_logarithm) answers the question: to what power must e be raised to give the input? The code calls the libm routine. The input must be above 0 for a finite result.

**How it fits:** [`exp`](#exp) is the inverse. [`log10`](#log10) gives base ten, which suits dB, and [`ln_1p`](#ln_1p) suits inputs near 0.

**Inputs:** `self`: any value, with no unit; positive values have finite real logarithms.

**Result:** Natural logarithm, with no unit.

**It fails when:** Zero gives negative infinity and negative values give NaN; no error is returned.

**Method:** Calls libm natural logarithm.

### ln_1p

**In plain words:** Gives the natural logarithm of one plus a number. Use it to keep a small change from one accurate.

**More detail:** This function computes the natural [logarithm](https://en.wikipedia.org/wiki/Natural_logarithm) of one plus the input. For a small input, adding 1 first loses digits, so this form keeps them. The code calls the libm routine.

**How it fits:** Use it in place of [`ln`](#ln) when the input is near 0. [`exp_m1`](#exp_m1) is the inverse.

**Inputs:** `self`: any value, with no unit; finite values greater than -1 have finite real results.

**Result:** Natural logarithm of one plus the input, with no unit.

**It fails when:** Minus one gives negative infinity and values below -1 give NaN; no error is returned.

**Method:** Calls the libm logarithm-of-one-plus function.

### log10

**In plain words:** Gives the power of ten that matches a number. Use it to convert a positive ratio to a sound level.

**More detail:** The base-ten [logarithm](https://en.wikipedia.org/wiki/Common_logarithm) counts how many times you multiply 10 to reach the input. Decibel levels use this function. The code calls the libm routine. The input must be above 0 for a finite result.

**How it fits:** [`exp10`](#exp10) is the inverse. [`ln`](#ln) gives the natural logarithm.

**Inputs:** `self`: any value, with no unit; positive values have finite real logarithms.

**Result:** Base-ten logarithm, with no unit.

**It fails when:** Zero gives negative infinity and negative values give NaN; no error is returned.

**Method:** Calls libm base-ten logarithm.

### exp10

**In plain words:** Raises ten to the input power. Use it to convert a logarithmic value back to a ratio.

**More detail:** This function raises 10 to the input power. It undoes the base-ten [logarithm](https://en.wikipedia.org/wiki/Common_logarithm) in [`log10`](#log10). The code calls the libm routine.

**How it fits:** [`log10`](#log10) is the inverse. [`exp`](#exp) uses base e.

**Inputs:** `self`: any value, with no unit.

**Result:** Power of ten, with no unit.

**It fails when:** Overflow gives infinity; no error is returned.

**Method:** Calls libm base-ten exponential.

### powf

**In plain words:** Raises a number to a chosen power. Use it for a model that needs a power that is not a whole number.

**More detail:** This function raises a base to a real power. The code calls the libm routine. A negative base with a non-whole power gives NaN, as the [domain](https://en.wikipedia.org/wiki/Domain_of_a_function) has no real result there.

**How it fits:** [`exp`](#exp) and [`ln`](#ln) give another route to powers. [`sqrt`](#sqrt) is the power one half.

**Inputs:** `self`, `y`: any values; use a base with no unit for a general real power.

**Result:** The base `self` raised to `y`.

**It fails when:** Some negative-base powers give NaN and overflow can give infinity; no error is returned.

**Method:** Calls libm real power.

### sin

**In plain words:** Gives the sine of an angle. Use it to find the vertical part of a direction.

**More detail:** The [sine](https://en.wikipedia.org/wiki/Sine_and_cosine) of an angle in radians gives the height of a point on a unit circle. The code calls the libm routine. The result is from -1 to 1.

**How it fits:** [`cos`](#cos) is the partner function, and [`atan2`](#atan2) finds an angle from two coordinates.

**Inputs:** `self` (rad): any value; finite angles have real results.

**Result:** Sine, with no unit.

**It fails when:** Infinite angles give NaN; no error is returned.

**Method:** Calls libm sine.

### cos

**In plain words:** Gives the cosine of an angle. Use it to find the horizontal part of a direction.

**More detail:** The [cosine](https://en.wikipedia.org/wiki/Sine_and_cosine) of an angle in radians gives the horizontal position of a point on a unit circle. The code calls the libm routine. The result is from -1 to 1.

**How it fits:** [`sin`](#sin) is the partner function. [`specular_cos_angle`](#specular_cos_angle) finds a cosine for the ground model.

**Inputs:** `self` (rad): any value; finite angles have real results.

**Result:** Cosine, with no unit.

**It fails when:** Infinite angles give NaN; no error is returned.

**Method:** Calls libm cosine.

### tanh

**In plain words:** Gives the hyperbolic tangent of a number. Use it in the barrier approximation.

**More detail:** The [hyperbolic tangent](https://en.wikipedia.org/wiki/Hyperbolic_functions) grows from -1 to 1 as the input goes from very negative to very positive. It is 0 at 0. The code calls the libm routine.

**How it fits:** [`exp`](#exp) is the building block of this function. [`sin`](#sin) and [`cos`](#cos) are the circular functions.

**Inputs:** `self`: any value, with no unit.

**Result:** Hyperbolic tangent, with no unit.

**It fails when:** NaN propagates; no error is returned.

**Method:** Calls libm hyperbolic tangent.

### atan2

**In plain words:** Gives the direction angle of a point from its two coordinates. Use it to preserve the correct quadrant.

**More detail:** This function finds the angle of a point from its two coordinates. It uses the signs of both to pick the right [quadrant](https://en.wikipedia.org/wiki/Quadrant_(plane_geometry)). The result is in radians, from -pi to pi. The code calls the libm routine.

**How it fits:** [`sin`](#sin) and [`cos`](#cos) go the other way, from angle to coordinates. [`hypot`](#hypot) gives the length of the same vector.

**Inputs:** `self`: vertical coordinate; `other`: horizontal coordinate; any values in the same unit.

**Result:** Angle in rad, from -pi to pi inclusive.

**It fails when:** NaN inputs give NaN; no error is returned.

**Method:** Calls libm two-coordinate inverse tangent.

### hypot

**In plain words:** Gives the straight distance from two perpendicular distances. Use it without first squaring very large or small numbers.

**More detail:** This function gives the length of a vector with two parts, the [hypotenuse](https://en.wikipedia.org/wiki/Hypotenuse). It avoids [overflow](https://en.wikipedia.org/wiki/Arithmetic_overflow) and underflow in the squares. The code calls the libm routine.

**How it fits:** [`atan2`](#atan2) gives the angle of the same vector. [`sqrt`](#sqrt) is the plain way when no overflow is possible.

**Inputs:** `self`, `other`: any values in the same length unit.

**Result:** Distance in the input unit.

**It fails when:** A result too large gives infinity; no error is returned.

**Method:** Calls libm hypotenuse.

### is_nan

**In plain words:** Tells you whether a number is marked as not a number. Use it to detect an invalid numerical result.

**More detail:** [NaN](https://en.wikipedia.org/wiki/NaN) means a result that is not a number, such as zero divided by zero. A NaN is never equal to any value, including itself, so this test is the safe check. The code tests the floating-point property.

**How it fits:** [`is_finite`](#is_finite) also catches infinities.

**Inputs:** `self`: any value, in any unit.

**Result:** Boolean: true for NaN, false otherwise.

**It fails when:** It does not fail.

**Method:** Tests the floating-point NaN property.

### is_finite

**In plain words:** Tells you whether a number is finite. Use it before accepting a calculated value.

**More detail:** A finite number is neither [NaN](https://en.wikipedia.org/wiki/NaN) nor an infinity. The library uses this test to check inputs and results. The code tests the floating-point property.

**How it fits:** [`is_nan`](#is_nan) tests for NaN only.

**Inputs:** `self`: any value, in any unit.

**Result:** Boolean: false for NaN or either infinity, true otherwise.

**It fails when:** It does not fail.

**Method:** Tests the floating-point finite property.

## Uncertain numbers

Each function below has a form `_u` for measured inputs. It takes one `Measured` number (value and standard deviation) for each input, in the order of the plain call, and gives a result with a standard deviation and an optional warning. The value has the same bits as the plain call. Each also has a form `_propagate` with arrays of values and standard deviations, an optional correlation matrix and the full gradient. The `_propagate` forms are in the module `uncertain` and beside each plain function.

- `saturation_pressure_ratio_u`: warning near_limit when `temperature` minus 2 standard deviations is not above 0.
- `molar_concentration_water_vapour_u`: warning near_limit near 0 or 100 percent of `relative_humidity`, and near 0 of `temperature` and `pressure`.
- `relaxation_frequency_oxygen_u`, `relaxation_frequency_nitrogen_u`: warning near_limit near 0 of an input.
- `attenuation_coefficient_u`: warning near_limit near 0 of `frequency`, `temperature` or `pressure`, and near 0 or 100 percent of `relative_humidity`.
- `fresnel_number_u`: warning near_limit near 0 of `wavelength`.
- `barrier_attenuation_u`: warning near_limit near the limits of `meteorological_factor` (0 and 1) and near 0 of `wavelength`, `c2` and `c3`.
- `kurze_anderson_attenuation_u`: corner at `fresnel_number = 0` (5 dB): warning near_limit; the standard deviation is the one of the full slope of the right side.
- `meteorological_correction_u`: corner at `distance = 10 (source_height + receiver_height)`: warning near_limit.
- `ground_attenuation_alternative_u`: corner at the clamp of the result at 0: warning near_limit.
- `a_weighted_level_u`: measured band levels and A corrections, with caller work space; value and standard deviation in dB. Precision: analytic energy-fraction slopes in `f64`, rounded once for `f32`.
- `receiver_level_u`: one `Measured` for each input and a slice of `Measured` losses; no warning.
- `path_length_difference_u`: warning near_limit near 0 of an input.

- `specular_cos_angle_u`: warning near_limit near 0 of a height and of `distance`.
- `two_ray_excess_attenuation_u`: warning near_limit near 0 of a height, `distance` or `wavenumber`. The reflection coefficient is two `Measured` parts.
- `delany_bazley_impedance_u`: warning near_limit near 0 of `frequency` or `flow_resistivity`. The result has a real and an imaginary part, each with its own standard deviation.
- `plane_wave_reflection_coefficient_u`: warning near_limit near 0 of the real part of the impedance and near 0 or 1 of `cos_angle`. The result has a real and an imaginary part, each with its own standard deviation.
- `ray_radius_of_curvature_u`: warning near_limit near a `gradient` of 0 and near a `launch_angle` of plus or minus pi/2.
- `ray_height_u`: warning near_limit where the ray turns vertical within 2 standard deviations. At the turning point the slope is infinite: the output is unavailable when an input with a standard deviation above 0 has no finite slope there.
- `shadow_zone_distance_u`: warning near_limit near a height of 0, near the zero sound speed height and near a `gradient` of 0. A height of exactly 0 with a standard deviation above 0 is unavailable, with the reason that names the input (the slope of a square root at 0 is infinite); an exact height of 0 is allowed.
- `point_source_level_u`, `divergence_between_u`, `line_source_level_u`: warning near_limit near 0 of `directivity_factor` or of a distance.
- `finite_line_source_level_u`: warning near_limit near 0 of `distance` and where `end` is within 2 standard deviations of `start`.

In Excel the form is a separate function with `_U` at the end of the name: the arguments are the inputs, then one standard deviation for each input, and the result is a row of value, standard deviation and note for each output.

No function of this part has a jump of the value, so no output is unavailable except at a point with an infinite slope (see `ray_height_u` and `shadow_zone_distance_u`). A negative, infinite or NaN standard deviation is an error.

Functions that are not in scope take plain numbers only: the batch functions, the number-type helpers (`new`, `from_f64`, `abs`, `sqrt`, `ln` and the rest of that group) and the checks `is_nan` and `is_finite`. [The guide](../guide/numbers-with-an-uncertainty.md) shows the plain and the uncertain call side by side.

The measured-value types (`Measured`, `Uncertain`, `Warning`, `WarningKind`, `Unavailable`, `Field`) are shared by the ricemath libraries: they come from `ricemath-core` (`num_core::measured`) and this library re-exports them at `uncertain::`. A `Measured` value of another ricemath library goes into a `_u` function with no conversion; `Measured::from_fraction` makes an input with no uncertainty.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
