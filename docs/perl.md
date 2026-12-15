# Perl binding

## Status

The dist `Math::RiceMath::OutdoorSound` (directory `perl/`) is not on CPAN. Use it from a checkout of this repository.

## Why this route

The Perl code does not repeat any formula. It calls the C library (`capi/`, see [c-api.md](c-api.md)) through FFI::Platypus, so a Perl result has the same bits, status codes and detail fields as the Rust core.

## Install

Download the prebuilt C library for your platform from [GitHub Releases](https://github.com/ricemath/ricemath-outdoor-sound/releases).
Extract the archive. Set `RICEMATH_OUTDOOR_SOUND_LIB` to the full path of the shared library.
You can install the library in a system search path instead.

Install the Perl module from CPAN with this command:

```sh
cpanm Math::RiceMath::OutdoorSound
```

See the [Math::RiceMath::OutdoorSound documentation on MetaCPAN](https://metacpan.org/pod/Math::RiceMath::OutdoorSound).

## Build from source

1. Build the C library: `cargo build --release -p ricemath-outdoor-sound-capi`.
2. Install FFI::Platypus 2.00 or later and Test2::V0 (for the tests).
3. Run with `perl -Iperl/lib`. The library is read from `target/release`, or from the path in the environment variable `RICEMATH_OUTDOOR_SOUND_LIB`.

## API

Import names with `use Math::RiceMath::OutdoorSound qw(name ...)`. Each name also exists with the suffix `_f32` (single precision). A call with a wrong number of arguments dies. Points and slices are array references. Complex values are `[re, im]`.

| Function | Arguments | Result |
| --- | --- | --- |
| `saturation_pressure_ratio` | temperature | number |
| `molar_concentration_water_vapour` | relative_humidity, temperature, pressure | number |
| `relaxation_frequency_oxygen` | molar_concentration, pressure | number |
| `relaxation_frequency_nitrogen` | molar_concentration, temperature, pressure | number |
| `attenuation_coefficient` | frequency, temperature, relative_humidity, pressure | number |
| `barrier_path_difference` | source, edge, receiver | number |
| `fresnel_number` | path_difference, wavelength | number |
| `barrier_attenuation` | path_difference, wavelength, c2, c3, meteorological_factor | number |
| `kurze_anderson_attenuation` | fresnel_number | number |
| `receiver_level` | sound_power_level, directivity_correction, attenuations | number |
| `meteorological_correction` | c0, source_height, receiver_height, distance | number |
| `a_weighted_level` | band_levels, a_corrections | number |
| `ground_attenuation_alternative` | mean_height, distance | number |
| `path_length_difference` | source_height, receiver_height, distance | number |
| `specular_cos_angle` | source_height, receiver_height, distance | number |
| `two_ray_excess_attenuation` | source_height, receiver_height, distance, wavenumber, reflection | number |
| `delany_bazley_impedance` | frequency, flow_resistivity | `[re, im]` |
| `plane_wave_reflection_coefficient` | impedance, cos_angle | `[re, im]` |
| `ray_radius_of_curvature` | sound_speed, gradient, launch_angle | number |
| `ray_height` | sound_speed, gradient, launch_angle, distance | number |
| `shadow_zone_distance` | source_height, receiver_height, sound_speed, gradient | number |
| `point_source_level` | sound_power_level, directivity_factor, distance | number |
| `divergence_between` | reference_distance, distance | number |
| `line_source_level` | sound_power_level, distance | number |
| `finite_line_source_level` | sound_power_level, distance, start, end | number |

Every row also exists as `<name>_f32`.

## Errors

A failed call dies with an object of a subclass of `Math::RiceMath::OutdoorSound::Error`: `InvalidInput`, `NoValue`, `NullPointer`, `Panic`, `UnknownError` or `LibraryNotFound`. Test it with `->isa`. The accessors are `status`, `kind`, `kind_name`, `field`, `reason`, `position`, `expected`, `found`, `index`, `expected_value` and `found_value`. A field that is absent is `undef`. The object turns into a message in a string.

## Lint and tests

`tools/gate.sh` runs these Perl steps: `perl -c` and `podchecker`; `perlcritic` at severity 3 with `perl/.perlcriticrc`; `perltidy` with `perl/.perltidyrc` (no change allowed); `prove -I perl/lib -r perl/t`. A missing tool fails the step and names the tool.

A lint exception is written on its line as `## no critic (Policy::Name) -- reason`. The policy name and the reason are both required.

## Example

The script `perl/examples/example.pl`:

```perl
package main;

use 5.020;
use strict;
use warnings;
use Math::RiceMath::OutdoorSound qw(
    saturation_pressure_ratio fresnel_number point_source_level
    divergence_between delany_bazley_impedance
);

printf "saturation_pressure_ratio: %.6f\n", saturation_pressure_ratio(293.15);
printf "fresnel_number: %.6f\n",            fresnel_number( 0.5, 0.34 );
printf "point_source_level: %.4f\n",        point_source_level( 100, 1, 50 );
printf "divergence_between: %.4f\n",        divergence_between( 10, 100 );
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
saturation_pressure_ratio: 0.023061
fresnel_number: 2.941176
point_source_level: 55.0285
divergence_between: 20.0000
delany_bazley_impedance: 1.4829 -0.6844
error kind: invalid_input
```
