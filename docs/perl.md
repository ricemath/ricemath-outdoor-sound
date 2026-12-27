# Outdoor sound in Perl

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

`ricemath-outdoor-sound` helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
You can use it to build noise tools. For example, you can estimate how much a pump can be heard at a nearby house.
You give the sound from the pump, the distances, and the air conditions.
You can then compare the result with a case that has a wall between the pump and the house.

The Perl module is `Math::RiceMath::OutdoorSound`. It has 25 functions.
Each function also has a single-precision form with the suffix `_f32`.

## Install

It needs Perl 5.20 or later. It runs on the platforms where the C library and `FFI::Platypus` run, such as Linux and macOS.

The package is not on CPAN yet. Until then, build it from the source. Use a copy of the repository:

1. Build the C library: `cargo build --release -p ricemath-outdoor-sound-capi`.
2. Install `FFI::Platypus` 2.00 or later: `cpanm FFI::Platypus`.
3. Install `Test2::V0` if you want to run the tests: `cpanm Test2::Suite`.
4. Set `PERL5LIB` to the folder `perl/lib` of the copy, or run your program with `perl -Iperl/lib program.pl`.
5. Set the environment variable `RICEMATH_OUTDOOR_SOUND_LIB` to the full path of the shared library, if the module does not find it.

The module reads the C library from `target/release`. To use another path, set `RICEMATH_OUTDOOR_SOUND_LIB` to the file.
You can also download a prebuilt C library from [GitHub Releases](https://github.com/ricemath/ricemath-outdoor-sound/releases) when a release has one. Extract the archive and set `RICEMATH_OUTDOOR_SOUND_LIB` to the shared library.

Without the C library, a call dies with one sentence that names the missing file, the variable `RICEMATH_OUTDOOR_SOUND_LIB` and the release page. The tests that call the library are skipped with the reason "C library not installed", so `make test` of an unpacked package passes with no C library and with one.

When the package is on CPAN, this command installs it:

```sh
cpanm Math::RiceMath::OutdoorSound
```

Import the functions that you need:

```sh
perl -Iperl/lib -e 'use Math::RiceMath::OutdoorSound qw(fresnel_number); print fresnel_number(0.5, 0.34), "\n"'
```

In a program, write `use Math::RiceMath::OutdoorSound qw(name ...);`.

## Quick start

This program runs five functions and then catches one error. It is the file `perl/examples/example.pl`.

```perl
package main;

use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(
    molar_concentration_water_vapour fresnel_number point_source_level
    divergence_between delany_bazley_impedance
);

printf "molar_concentration_water_vapour: %.6f\n",
    molar_concentration_water_vapour( 50, 293.15, 101325 );
printf "fresnel_number: %.6f\n",     fresnel_number( 0.5, 0.34 );
printf "point_source_level: %.4f\n", point_source_level( 100, 1, 50 );
printf "divergence_between: %.4f\n", divergence_between( 10, 100 );
my $impedance = delany_bazley_impedance( 1000, 20_000 );
printf "delany_bazley_impedance: %.4f %.4f\n", @{$impedance};

my $ok    = eval { fresnel_number( 0.5, 0 ); 1 };
my $error = $@;
if ( !$ok && ref $error && $error->isa('Math::RiceMath::OutdoorSound::Error') ) {
    printf "error kind: %s\n", $error->kind_name;
}
else { print "no error\n"; }

1;
```

<!-- expected output of perl/examples/example.pl -->

```text
molar_concentration_water_vapour: 1.153037
fresnel_number: 2.941176
point_source_level: 55.0285
divergence_between: 20.0000
delany_bazley_impedance: 1.4829 -0.6844
error kind: invalid_input
```

This shorter program shows how to catch an error. A zero wavelength is not valid, so the call dies.

```sh
perl -Iperl/lib -e '
use Math::RiceMath::OutdoorSound qw(fresnel_number);
my $ok = eval { fresnel_number(0.5, 0); 1 };
print $@->field, ": ", $@->reason, "\n" if !$ok;
'
```

## Functions

Points and slices are array references. A complex value is an array reference `[re, im]`. A call with the wrong number of arguments dies.

| Function | What it does |
| --- | --- |
| [`saturation_pressure_ratio`](#saturation_pressure_ratio) | Tells you how much water vapour the air can hold at a given temperature. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`molar_concentration_water_vapour`](#molar_concentration_water_vapour) | Tells you what share of the air molecules are water. |
| [`relaxation_frequency_oxygen`](#relaxation_frequency_oxygen) | Tells you the frequency that describes how oxygen takes up sound energy. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`relaxation_frequency_nitrogen`](#relaxation_frequency_nitrogen) | Tells you the frequency that describes how nitrogen takes up sound energy. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`attenuation_coefficient`](#attenuation_coefficient) | Tells you how much sound the air removes per metre at one frequency. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`point_source_level`](#point_source_level) | Tells you the sound level at a chosen distance from a small source. |
| [`divergence_between`](#divergence_between) | Tells you how much the level from a small source drops when the listener moves. |
| [`line_source_level`](#line_source_level) | Tells you the sound level beside a very long line of sources. |
| [`finite_line_source_level`](#finite_line_source_level) | Tells you the sound level beside a line of sources with two ends. |
| [`delany_bazley_impedance`](#delany_bazley_impedance) | Estimates how a porous ground surface responds to sound. |
| [`plane_wave_reflection_coefficient`](#plane_wave_reflection_coefficient) | Tells you how much of a wave a ground surface reflects and how its timing changes. |
| [`path_length_difference`](#path_length_difference) | Tells you how much farther sound travels when it reflects from flat ground. |
| [`specular_cos_angle`](#specular_cos_angle) | Tells you the angle measure needed to calculate a flat ground reflection. |
| [`two_ray_excess_attenuation`](#two_ray_excess_attenuation) | Tells you how a ground reflection changes the sound level at a listener. |
| [`barrier_path_difference`](#barrier_path_difference) | Tells you how much farther sound must travel over a wall edge. |
| [`fresnel_number`](#fresnel_number) | Tells you how large the detour over an edge is compared with a sound wave. |
| [`barrier_attenuation`](#barrier_attenuation) | Estimates how much a barrier reduces sound at the listener. |
| [`kurze_anderson_attenuation`](#kurze_anderson_attenuation) | Estimates the sound reduction from a screen. |
| [`ray_radius_of_curvature`](#ray_radius_of_curvature) | Tells you how tightly a sound path bends when sound speed changes steadily with height. |
| [`ray_height`](#ray_height) | Tells you how far a sound path rises or falls at a chosen distance. |
| [`shadow_zone_distance`](#shadow_zone_distance) | Tells you where direct sound stops reaching the ground-level region in the upward-bending model. |
| [`receiver_level`](#receiver_level) | Tells you the level left at the listener after the losses you supply. |
| [`meteorological_correction`](#meteorological_correction) | Tells you the weather correction for a source and listener at a chosen distance. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`a_weighted_level`](#a_weighted_level) | Combines sound levels from several frequency bands into one level adjusted for human hearing. |
| [`ground_attenuation_alternative`](#ground_attenuation_alternative) | Estimates the sound reduction due to ground with a simple height-and-distance model. |

### `saturation_pressure_ratio`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Call:** `Math::RiceMath::OutdoorSound::saturation_pressure_ratio($temperature)`, or import `saturation_pressure_ratio` and call it by name. The form `saturation_pressure_ratio_f32` uses single precision. The call needs exactly 1 argument.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `temperature` | number | K | air temperature | finite and greater than 0 |

**Result:** The call returns one number. Saturation pressure divided by 101325 Pa, with no unit.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(saturation_pressure_ratio);

printf "%.6f\n", saturation_pressure_ratio(293.15);
```

Output:

```text
0.023061
```

**Method:** Uses the saturation pressure equation of ISO 9613-1.

### `molar_concentration_water_vapour`

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Call:** `Math::RiceMath::OutdoorSound::molar_concentration_water_vapour($relative_humidity, $temperature, $pressure)`, or import `molar_concentration_water_vapour` and call it by name. The form `molar_concentration_water_vapour_f32` uses single precision. The call needs exactly 3 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `relative_humidity` | number | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `temperature` | number | K | air temperature | finite and greater than 0 |
| `pressure` | number | Pa | air pressure | finite and greater than 0 |

**Result:** The call returns one number. Water vapour molar concentration, in percent.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(molar_concentration_water_vapour);

printf "%.4f\n", molar_concentration_water_vapour(50, 293.15, 101325);
```

Output:

```text
1.1530
```

**Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### `relaxation_frequency_oxygen`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `Math::RiceMath::OutdoorSound::relaxation_frequency_oxygen($molar_concentration, $pressure)`, or import `relaxation_frequency_oxygen` and call it by name. The form `relaxation_frequency_oxygen_f32` uses single precision. The call needs exactly 2 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molar_concentration` | number | % | water molecule share | finite and at least 0 |
| `pressure` | number | Pa | air pressure | finite and greater than 0 |

**Result:** The call returns one number. Oxygen relaxation frequency, in Hz.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(relaxation_frequency_oxygen);

printf "%.2f\n", relaxation_frequency_oxygen(1.0, 101325);
```

Output:

```text
29648.73
```

**Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### `relaxation_frequency_nitrogen`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `Math::RiceMath::OutdoorSound::relaxation_frequency_nitrogen($molar_concentration, $temperature, $pressure)`, or import `relaxation_frequency_nitrogen` and call it by name. The form `relaxation_frequency_nitrogen_f32` uses single precision. The call needs exactly 3 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `molar_concentration` | number | % | water molecule share | finite and at least 0 |
| `temperature` | number | K | air temperature | finite and greater than 0 |
| `pressure` | number | Pa | air pressure | finite and greater than 0 |

**Result:** The call returns one number. Nitrogen relaxation frequency, in Hz.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(relaxation_frequency_nitrogen);

printf "%.2f\n", relaxation_frequency_nitrogen(1.0, 293.15, 101325);
```

Output:

```text
289.00
```

**Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### `attenuation_coefficient`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Call:** `Math::RiceMath::OutdoorSound::attenuation_coefficient($frequency, $temperature, $relative_humidity, $pressure)`, or import `attenuation_coefficient` and call it by name. The form `attenuation_coefficient_f32` uses single precision. The call needs exactly 4 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | number | Hz | sound frequency | finite and greater than 0 |
| `temperature` | number | K | air temperature | finite and greater than 0 |
| `relative_humidity` | number | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `pressure` | number | Pa | air pressure | finite and greater than 0 |

**Result:** The call returns one number. Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(attenuation_coefficient);

printf "%.6f\n", attenuation_coefficient(1000, 293.15, 50, 101325);
```

Output:

```text
0.004665
```

**Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

## Spreading

### `point_source_level`

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Call:** `Math::RiceMath::OutdoorSound::point_source_level($sound_power_level, $directivity_factor, $distance)`, or import `point_source_level` and call it by name. The form `point_source_level_f32` uses single precision. The call needs exactly 3 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_power_level` | number | dB re 1 pW | source sound power level | any finite value |
| `directivity_factor` | number | none | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| `distance` | number | m | distance from the source | finite and greater than 0 |

**Result:** The call returns one number. Sound pressure level in dB re 20 micropascals.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(point_source_level);

printf "%.4f\n", point_source_level(100, 1, 50);
```

Output:

```text
55.0285
```

**Method:** Uses spherical spreading with the supplied directivity factor.

### `divergence_between`

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Call:** `Math::RiceMath::OutdoorSound::divergence_between($reference_distance, $distance)`, or import `divergence_between` and call it by name. The form `divergence_between_f32` uses single precision. The call needs exactly 2 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `reference_distance` | number | m | starting source-to-receiver distance | finite and greater than 0 |
| `distance` | number | m | distance from the source | finite and greater than 0 |

**Result:** The call returns one number. Spreading loss in dB; negative when the new distance is smaller.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(divergence_between);

printf "%.4f\n", divergence_between(10, 100);
```

Output:

```text
20.0000
```

**Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### `line_source_level`

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Call:** `Math::RiceMath::OutdoorSound::line_source_level($sound_power_level, $distance)`, or import `line_source_level` and call it by name. The form `line_source_level_f32` uses single precision. The call needs exactly 2 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_power_level` | number | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | number | m | perpendicular distance to the line | finite and greater than 0 |

**Result:** The call returns one number. Sound pressure level in dB re 20 micropascals.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(line_source_level);

printf "%.4f\n", line_source_level(90, 50);
```

Output:

```text
66.9897
```

**Method:** Adds the sound energy of an infinite line of independent point sources.

### `finite_line_source_level`

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Call:** `Math::RiceMath::OutdoorSound::finite_line_source_level($sound_power_level, $distance, $start, $end)`, or import `finite_line_source_level` and call it by name. The form `finite_line_source_level_f32` uses single precision. The call needs exactly 4 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_power_level` | number | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | number | m | perpendicular distance to the line | finite and greater than 0 |
| `start` | number | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| `end` | number | m | second endpoint in the same coordinates | finite and greater than `start` |

**Result:** The call returns one number. Sound pressure level in dB re 20 micropascals.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(finite_line_source_level);

printf "%.4f\n", finite_line_source_level(90, 50, -100, 100);
```

Output:

```text
65.4706
```

**Method:** Adds the sound energy over the segment using a stable angle difference.

## Ground reflection

### `delany_bazley_impedance`

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Call:** `Math::RiceMath::OutdoorSound::delany_bazley_impedance($frequency, $flow_resistivity)`, or import `delany_bazley_impedance` and call it by name. The form `delany_bazley_impedance_f32` uses single precision. The call needs exactly 2 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `frequency` | number | Hz | sound frequency | finite and greater than 0 |
| `flow_resistivity` | number | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |

**Result:** The call returns an array reference `[re, im]`: the real part and the imaginary part. Complex normalized ground impedance, with no unit.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(delany_bazley_impedance);

my $value = delany_bazley_impedance(1000, 20000);
printf "%.4f %.4f\n", @{$value};
```

Output:

```text
1.4829 -0.6844
```

**Method:** Uses the one-parameter Delany-Bazley ground model.

### `plane_wave_reflection_coefficient`

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Call:** `Math::RiceMath::OutdoorSound::plane_wave_reflection_coefficient($impedance, $cos_angle)`, or import `plane_wave_reflection_coefficient` and call it by name. The form `plane_wave_reflection_coefficient_f32` uses single precision. The call needs exactly 2 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `impedance` | arrayref `[re, im]` | none | complex normalized surface impedance | finite real part at least 0 and any finite imaginary part |
| `cos_angle` | number | none | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |

**Result:** The call returns an array reference `[re, im]`: the real part and the imaginary part. Complex reflection coefficient, with no unit.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(plane_wave_reflection_coefficient);

my $value = plane_wave_reflection_coefficient([1.5, -0.7], 0.5);
printf "%.4f %.4f\n", @{$value};
```

Output:

```text
-0.0989 -0.2198
```

**Method:** Uses the plane-wave impedance relation with stable complex division.

## Ground paths

### `path_length_difference`

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Call:** `Math::RiceMath::OutdoorSound::path_length_difference($source_height, $receiver_height, $distance)`, or import `path_length_difference` and call it by name. The form `path_length_difference_f32` uses single precision. The call needs exactly 3 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source_height` | number | m | source height above ground | finite and at least 0 |
| `receiver_height` | number | m | receiver height above ground | finite and at least 0 |
| `distance` | number | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** The call returns one number. Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(path_length_difference);

printf "%.6f\n", path_length_difference(1.5, 1.5, 100);
```

Output:

```text
0.044990
```

**Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### `specular_cos_angle`

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Call:** `Math::RiceMath::OutdoorSound::specular_cos_angle($source_height, $receiver_height, $distance)`, or import `specular_cos_angle` and call it by name. The form `specular_cos_angle_f32` uses single precision. The call needs exactly 3 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source_height` | number | m | source height above ground | finite and at least 0 |
| `receiver_height` | number | m | receiver height above ground | finite and at least 0 |
| `distance` | number | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** The call returns one number. Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(specular_cos_angle);

printf "%.6f\n", specular_cos_angle(1.5, 1.5, 100);
```

Output:

```text
0.029987
```

**Method:** Uses the source and receiver heights and the reflected path length.

### `two_ray_excess_attenuation`

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Call:** `Math::RiceMath::OutdoorSound::two_ray_excess_attenuation($source_height, $receiver_height, $distance, $wavenumber, $reflection)`, or import `two_ray_excess_attenuation` and call it by name. The form `two_ray_excess_attenuation_f32` uses single precision. The call needs exactly 5 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source_height` | number | m | source height above ground | finite and at least 0 |
| `receiver_height` | number | m | receiver height above ground | finite and at least 0 |
| `distance` | number | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `wavenumber` | number | rad/m | phase change per metre of travel | finite and greater than 0 |
| `reflection` | arrayref `[re, im]` | none | complex reflected-wave coefficient | each part can be any finite value |

**Result:** The call returns one number. Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, the waves cancel exactly, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(two_ray_excess_attenuation);

printf "%.4f\n", two_ray_excess_attenuation(1.5, 1.5, 100, 7.3, [-0.5, 0.1]);
```

Output:

```text
4.2237
```

**Method:** Adds the direct and reflected complex waves using a stable path difference.

## Barriers

### `barrier_path_difference`

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Call:** `Math::RiceMath::OutdoorSound::barrier_path_difference($source, $edge, $receiver)`, or import `barrier_path_difference` and call it by name. The form `barrier_path_difference_f32` uses single precision. The call needs exactly 3 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source` | arrayref `[x, y]` | m | source coordinates `[x, y]` | each coordinate finite |
| `edge` | arrayref `[x, y]` | m | barrier edge coordinates `[x, y]` | each coordinate finite |
| `receiver` | arrayref `[x, y]` | m | listener coordinates `[x, y]` | each finite, with receiver x greater than source x |

**Result:** The call returns one number. Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(barrier_path_difference);

printf "%.4f\n", barrier_path_difference([0, 1], [10, 5], [30, 1.5]);
```

Output:

```text
1.0701
```

**Method:** Uses cross products to avoid loss of precision near the direct line.

### `fresnel_number`

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Call:** `Math::RiceMath::OutdoorSound::fresnel_number($path_difference, $wavelength)`, or import `fresnel_number` and call it by name. The form `fresnel_number_f32` uses single precision. The call needs exactly 2 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `path_difference` | number | m | signed extra path length | any finite value |
| `wavelength` | number | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |

**Result:** The call returns one number. Signed Fresnel number, with no unit; negative values are retained.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(fresnel_number);

printf "%.6f\n", fresnel_number(0.5, 0.34);
```

Output:

```text
2.941176
```

**Method:** Scales the path difference by the wavelength.

### `barrier_attenuation`

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Call:** `Math::RiceMath::OutdoorSound::barrier_attenuation($path_difference, $wavelength, $c2, $c3, $meteorological_factor)`, or import `barrier_attenuation` and call it by name. The form `barrier_attenuation_f32` uses single precision. The call needs exactly 5 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `path_difference` | number | m | signed extra path length | any finite value |
| `wavelength` | number | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `c2` | number | none | caller-supplied barrier coefficient | finite and greater than 0 |
| `c3` | number | none | caller-supplied barrier coefficient | finite and greater than 0 |
| `meteorological_factor` | number | none | caller-supplied weather factor | finite, greater than 0 and at most 1 |

**Result:** The call returns one number. Barrier attenuation in dB; no upper limit is applied.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, the logarithm input is not positive, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(barrier_attenuation);

printf "%.4f\n", barrier_attenuation(0.5, 0.34, 20, 40, 1.0);
```

Output:

```text
30.7169
```

**Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### `kurze_anderson_attenuation`

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Call:** `Math::RiceMath::OutdoorSound::kurze_anderson_attenuation($fresnel_number)`, or import `kurze_anderson_attenuation` and call it by name. The form `kurze_anderson_attenuation_f32` uses single precision. The call needs exactly 1 argument.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `fresnel_number` | number | none | extra path measure relative to the wavelength | finite and at least 0 |

**Result:** The call returns one number. Barrier attenuation in dB; the value at zero is 5 dB.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(kurze_anderson_attenuation);

printf "%.4f\n", kurze_anderson_attenuation(2.0);
```

Output:

```text
16.0066
```

**Method:** Uses the Kurze-Anderson approximation with a separate zero case.

## Bent sound paths

### `ray_radius_of_curvature`

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Call:** `Math::RiceMath::OutdoorSound::ray_radius_of_curvature($sound_speed, $gradient, $launch_angle)`, or import `ray_radius_of_curvature` and call it by name. The form `ray_radius_of_curvature_f32` uses single precision. The call needs exactly 3 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_speed` | number | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | number | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | number | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |

**Result:** The call returns one number. Ray radius in m.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, the gradient is zero, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(ray_radius_of_curvature);

printf "%.2f\n", ray_radius_of_curvature(340, -0.1, 0.0);
```

Output:

```text
3400.00
```

**Method:** Uses the circular ray relation for a linear sound speed profile.

### `ray_height`

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Call:** `Math::RiceMath::OutdoorSound::ray_height($sound_speed, $gradient, $launch_angle, $distance)`, or import `ray_height` and call it by name. The form `ray_height_f32` uses single precision. The call needs exactly 4 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_speed` | number | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | number | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | number | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `distance` | number | m | horizontal distance from the launch point | finite and at least 0 |

**Result:** The call returns one number. Ray height relative to the launch point in m; it can be negative.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, the ray turns vertical before the chosen distance, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(ray_height);

printf "%.4f\n", ray_height(340, -0.1, 0.05, 100);
```

Output:

```text
6.4809
```

**Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### `shadow_zone_distance`

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Call:** `Math::RiceMath::OutdoorSound::shadow_zone_distance($source_height, $receiver_height, $sound_speed, $gradient)`, or import `shadow_zone_distance` and call it by name. The form `shadow_zone_distance_f32` uses single precision. The call needs exactly 4 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `source_height` | number | m | source height above ground | finite and at least 0 |
| `receiver_height` | number | m | receiver height above ground | finite and at least 0 |
| `sound_speed` | number | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | number | 1/s | change in sound speed per metre of height | any finite value |

**Result:** The call returns one number. Start distance of the shadow zone in m.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(shadow_zone_distance);

printf "%.2f\n", shadow_zone_distance(2, 1.5, 340, -0.1);
```

Output:

```text
217.59
```

**Method:** Uses the limiting circular rays for a linear sound speed profile.

## Combined sound levels

### `receiver_level`

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Call:** `Math::RiceMath::OutdoorSound::receiver_level($sound_power_level, $directivity_correction, $attenuations)`, or import `receiver_level` and call it by name. The form `receiver_level_f32` uses single precision. The call needs exactly 3 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `sound_power_level` | number | dB re 1 pW | source sound power level | any finite value |
| `directivity_correction` | number | dB | level change in the receiver direction | any finite value |
| `attenuations` | arrayref of numbers | dB | list of level losses | each entry finite, including negative values; an empty list is valid |

**Result:** The call returns one number. Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(receiver_level);

printf "%.4f\n", receiver_level(100, 0, [11, 0.5, 2]);
```

Output:

```text
86.5000
```

**Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### `meteorological_correction`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Call:** `Math::RiceMath::OutdoorSound::meteorological_correction($c0, $source_height, $receiver_height, $distance)`, or import `meteorological_correction` and call it by name. The form `meteorological_correction_f32` uses single precision. The call needs exactly 4 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `c0` | number | dB | caller-supplied weather constant | finite and at least 0 |
| `source_height` | number | m | source height above ground | finite and at least 0 |
| `receiver_height` | number | m | receiver height above ground | finite and at least 0 |
| `distance` | number | m | horizontal source-to-receiver distance | finite and greater than 0 |

**Result:** The call returns one number. Weather correction in dB.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(meteorological_correction);

printf "%.4f\n", meteorological_correction(2.0, 1.5, 1.5, 200);
```

Output:

```text
1.7000
```

**Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### `a_weighted_level`

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Call:** `Math::RiceMath::OutdoorSound::a_weighted_level($band_levels, $a_corrections)`, or import `a_weighted_level` and call it by name. The form `a_weighted_level_f32` uses single precision. The call needs exactly 2 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `band_levels` | arrayref of numbers | dB | nonempty list of sound levels | each entry finite |
| `a_corrections` | arrayref of numbers | dB | hearing corrections in matching band order | each entry finite and list length equal to `band_levels` |

**Result:** The call returns one number. Combined A-weighted level in dB, with the same reference as the band levels.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(a_weighted_level);

printf "%.4f\n", a_weighted_level([70, 65, 60], [-3, -2, -1]);
```

Output:

```text
68.9218
```

**Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### `ground_attenuation_alternative`

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Call:** `Math::RiceMath::OutdoorSound::ground_attenuation_alternative($mean_height, $distance)`, or import `ground_attenuation_alternative` and call it by name. The form `ground_attenuation_alternative_f32` uses single precision. The call needs exactly 2 arguments.

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
| --- | --- | --- | --- | --- |
| `mean_height` | number | m | mean sound path height above ground | finite and at least 0 |
| `distance` | number | m | distance from the source | finite and greater than 0 |

**Result:** The call returns one number. Ground attenuation in dB, at least 0.

**Errors:** The call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. `InvalidInput` means that an input breaks a limit; the accessors `field` and `reason` name the input. `NoValue` means that the inputs are valid but the function has no finite result. Cause: an input breaks a limit above, or the result is not finite. To fix it, change the input to meet the limits in the table. Catch it with `eval` and test it with `->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput')`. A wrong number of arguments, or a value that is not an array reference where one is needed, dies with a plain message.

**Example:**

```perl
use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(ground_attenuation_alternative);

printf "%.4f\n", ground_attenuation_alternative(1.5, 200);
```

Output:

```text
4.5225
```

**Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

## Numbers with an uncertainty

Plain calls do not change. Their names, argument order, errors, result and result bits stay the same.
A function can also take a measurement record `{ value => ..., std_dev => ... }` in place of any number, with the same names and the same argument order. Plain numbers and records can be mixed. A plain number has no deviation. The module inspects records only when a plain number check fails, so a plain call has no extra work. `receiver_level` and `a_weighted_level` take no records.

```perl
my $plain = divergence_between( 10, 100 );
my $result = divergence_between( { value => 10, std_dev => 0.5 }, { value => 100, std_dev => 5 } );
# $result->{value}, $result->{std_dev}, $result->{gradient}
```

The `value` has the bits of the plain call. The inputs are independent: `std_dev` is the square root of the sum of `gradient[i]^2 * std_dev[i]^2`. For inputs that are correlated, use the `gradient` (one slope for each input, in argument order) and combine it yourself:

```perl
my @g = @{ $result->{gradient} };
my $var = $g[0]**2 * $s0**2 + $g[1]**2 * $s1**2 + 2 * $rho * $g[0] * $g[1] * $s0 * $s1;
```

A function with a complex result gives `{ re => {...}, im => {...} }`. A point or a complex input holds a number or a record in each part, for example `[ { value => 1, std_dev => 0.1 }, 0 ]`.

- A negative, infinite or NaN `std_dev` dies with `BadStdDev`; the field is `std_dev`.
- A RiceMath `Uncertain` object dies with a plain error. It is rejected because the conversion would lose its correlations.
- A nominal value in range with an interval of two `std_dev` that leaves its range, or a corner, gives the full result and a `carp` warning `near_limit: <input name>`.
- A jump gives `undef` for each affected output, with the reason in its `unavailable` key. Other outputs stay. If no output remains the call dies with `Unavailable`.

## Errors

A failed call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`. The subclasses are `InvalidInput`, `NoValue`, `NullPointer`, `Panic`, `UnknownError`, `BadStdDev`, `BadCorrelation`, `Unavailable` and `LibraryNotFound`.
`LibraryNotFound` means that the C library file does not exist at the expected path.
Catch an error with `eval`, then test the object with `->isa`.
The accessors are `status`, `kind`, `kind_name`, `field`, `reason`, `position`, `expected`, `found`, `index`, `expected_value` and `found_value`.
An accessor with no value returns `undef`. The object turns into a message when you use it as a string.

```perl
my $ok = eval { fresnel_number( 0.5, 0 ); 1 };
if ( !$ok && ref $@ && $@->isa('Math::RiceMath::OutdoorSound::Error::InvalidInput') ) {
    print 'Bad input: ', $@->field, "\n";
}
```

## Number types

A number is a Perl number. The module passes it to the C library as a 64-bit float (`double`).
Each function also exists with the suffix `_f32`. It uses a 32-bit float (`float`) and gives less precise results.
A complex value is a two-item array reference `[re, im]`.

## Accuracy

The Perl module does not repeat any formula. It calls the C library, so a result has the same bits, status codes and detail fields as the Rust core.

## Release notes

Version 0.1.1: the Perl module gives access to all 25 functions, each in double and single precision.

## Help

To report a fault or ask a question, open an issue in the repository at https://github.com/ricemath/ricemath-outdoor-sound.
Give the function name, your inputs and the message of the error.

## Technical notes

**Route.** The module calls the C library (see [c-api.md](c-api.md)) through FFI::Platypus.

**Checks.** The gate runs `perl -c` and `podchecker`, `perlcritic` at severity 3 with `perl/.perlcriticrc`, `perltidy` with `perl/.perltidyrc`, and `prove -I perl/lib -r perl/t`.
A lint exception is written on its line as `## no critic (Policy::Name) -- reason`. The policy name and the reason are both required.

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite


---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
