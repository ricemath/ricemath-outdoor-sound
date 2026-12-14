# C library

The C library in `capi/` is a thin boundary around the Rust core. It has no formulas
of its own: a successful call returns the bits of the corresponding Rust result.
There are 50 numeric C functions (25 operations, each in double and single precision)
and three query functions. The C library is not published.

## Build and link

From the repository root, build with Cargo:

```sh
cargo build --release -p ricemath-outdoor-sound-capi
```

The header is [ricemath_outdoorsound.h](../capi/include/ricemath_outdoorsound.h).
Generate it with `python3 -I tools/gen_capi.py`; check that it is current with
`python3 -I tools/gen_capi.py --check`. Do not edit the generated header.
It supports C99 and C++11, with C linkage for C++ callers.

On Linux, link the [example program](../capi/examples/example.c) with the static library:

```sh
cc -std=c99 -I capi/include capi/examples/example.c \
  target/release/libricemath_outdoor_sound_capi.a -ldl -lpthread -lm -o target/example-static
./target/example-static
```

Or link with the shared library, and supply its directory to the runtime loader:

```sh
cc -std=c99 -I capi/include capi/examples/example.c \
  -L target/release -lricemath_outdoor_sound_capi \
  -Wl,-rpath,"$PWD/target/release" -o target/example-shared
./target/example-shared
```

These commands use Linux library names and system libraries. Other targets use their
platform's library suffixes, linker options and loader search rules.

## Prebuilt archives

Get the archives from [GitHub Releases](https://github.com/ricemath/ricemath-outdoor-sound/releases).
The C archive workflow builds these targets:

| Target | Archive type |
|---|---|
| `x86_64-unknown-linux-gnu` | `.tar.gz` |
| `aarch64-unknown-linux-gnu` | `.tar.gz` |
| `x86_64-apple-darwin` | `.tar.gz` |
| `aarch64-apple-darwin` | `.tar.gz` |
| `x86_64-pc-windows-msvc` | `.zip` |

The name is `ricemath-outdoor-sound-capi-<version>-<target>.tar.gz`.
Windows uses `ricemath-outdoor-sound-capi-<version>-<target>.zip`.
Each archive has an `include/` folder and a `lib/` folder.
The header is `ricemath_outdoorsound.h`.
The archive also includes a copy named `ricemath_outdoor_sound.h`.
Linux and macOS include shared and static libraries.
Windows includes the DLL, its import library, and the static library.
Each archive includes `LICENSE-MIT` and `NOTICE`.

Download all five archives and `SHA256SUMS.txt` from the same release.
Run this command in the download folder:

```sh
sha256sum -c SHA256SUMS.txt
```

Check that each file has an `OK` result before you extract an archive.
Use a SHA-256 tool with checksum-file support if `sha256sum` is not available.
Tag pushes for `v*` and `c-v*` attach the archives to a release.
A manual workflow run only builds workflow artifacts.

## Names, arguments and results

A Rust operation `name` becomes `rm_outdoorsound_name` for `double` and
`rm_outdoorsound_name_f32` for `float`. Both return an `int32_t` status code;
the numeric result goes through `out`, followed by the optional `detail` pointer.
Use SI units: Hz, K, Pa, m, m/s and radians. Relative humidity and molar
concentration use percent; levels and attenuations use dB, absorption uses dB/m.
The core function documentation in [README.md](../README.md#functions) gives input
ranges and model limits. Table coefficients, band corrections and limits are caller inputs.

A slice is a `const double *` (or `const float *`) and a `size_t` length. Its
pointer must be non-null even for length zero. It must address readable, aligned
storage in one allocation, and its byte size must not exceed `isize::MAX` on the
Rust target. Points address two consecutive floats, `[x, y]`. Complex inputs
address two consecutive floats, `[re, im]`; complex outputs use
`rm_outdoorsound_complex { double re; double im; }`, or
`rm_outdoorsound_complex_f32 { float re; float im; }`.

Output pointers must address aligned writable storage. Outputs and detail must not
overlap. Null required pointers return an error; other invalid pointers cannot be
validated by the library. Outputs are written only on success, before detail is
written. A failed call leaves numeric outputs unchanged. Always check the status
before using a result.

## Status codes and details

Success is `RM_OUTDOORSOUND_OK` (0). For a known C parameter position `p`, counted
from zero, the full error code is `kind + 256 * (p + 1)`. Decode `kind` with
`rm_outdoorsound_error_kind(code)` (the low byte). When `code / 256` is nonzero,
`code / 256 - 1` gives the zero-based C parameter position, including pointer and
length parameters. Otherwise the position is unknown; do not interpret it as an
argument index. Compare the decoded kind with a kind constant, rather than comparing
the full code with that constant.

| Constant suffix (`RM_OUTDOORSOUND_`) | Kind | Kind name | Meaning |
|---|---|---|---|
| `OK` | 0 | `ok` | Success |
| `INVALID_INPUT` | 1 | `invalid_input` | Core input validation failed |
| `NO_VALUE` | 2 | `no_value` | No finite result for valid inputs |
| `NULL_POINTER` | 3 | `null_pointer` | Required C pointer is null |
| `PANIC` | 4 | `panic` | Internal Rust panic caught by a build with `std` |
| `UNKNOWN_ERROR` | 5 | `unknown_error` | Unrecognized core error |

`rm_outdoorsound_error_kind_name(code)` accepts the full code and returns a static,
zero-terminated string; an unrecognized low byte gives `unknown`.
`rm_outdoorsound_version()` returns the static, zero-terminated core version.
Do not free or modify either string. These three queries have no detail argument.
The default build catches unwinding Rust panics. A build without `std` does not
catch panics; a process-aborting panic cannot become a status code.

The last argument of each numeric function can be `NULL`, or a pointer to this
caller-owned structure from the header:

```c
typedef struct {
    int32_t code;
    uint32_t set;
    uint64_t expected;
    uint64_t found;
    uint64_t index;
    double expected_value;
    double found_value;
    char field[32];
    char reason[128];
} rm_outdoorsound_error_detail;
```

`code` is the full return code. `field` names the failing core argument or null C
argument; it is empty when no argument is known. `reason` describes the failure.
Both arrays hold zero-terminated UTF-8, truncated at a character boundary when needed.
`set` contains numeric presence bits, with the prefix `RM_OUTDOORSOUND_DETAIL_`:

| Suffix | Bit value | Field present |
|---|---|---|
| `EXPECTED` | 1 | `expected` (count) |
| `FOUND` | 2 | `found` (count) |
| `INDEX` | 4 | `index` |
| `EXPECTED_VALUE` | 8 | `expected_value` |
| `FOUND_VALUE` | 16 | `found_value` |

Only numeric fields present in a core error set their bits. The current core errors
carry names and reasons, so these numeric fields and bits remain zero. Each call
writes the whole detail once; success clears every field, including both text arrays.

## Threads

There is no stored error state or last-error query. Calls can run concurrently with
separate output and detail storage. Callers must prevent races on shared writable
storage and keep inputs valid throughout a call. Version and kind-name strings are
immutable static data.

## Function table

Each numeric row also has an `_f32` C function. In that form, replace `double` with
`float` and the complex output type with `rm_outdoorsound_complex_f32`. The argument
column lists inputs in C order. Every numeric row then takes the output pointer and
`rm_outdoorsound_error_detail *detail`, and returns `int32_t`. Rust names are free
functions exported at the crate root; `T` is the matching precision.

| C function | Input arguments | Output (`out`) | Rust function |
|---|---|---|---|
| `rm_outdoorsound_saturation_pressure_ratio` | `double temperature` | `double * out` | `saturation_pressure_ratio::<T>` |
| `rm_outdoorsound_molar_concentration_water_vapour` | `double relative_humidity, double temperature, double pressure` | `double * out` | `molar_concentration_water_vapour::<T>` |
| `rm_outdoorsound_relaxation_frequency_oxygen` | `double molar_concentration, double pressure` | `double * out` | `relaxation_frequency_oxygen::<T>` |
| `rm_outdoorsound_relaxation_frequency_nitrogen` | `double molar_concentration, double temperature, double pressure` | `double * out` | `relaxation_frequency_nitrogen::<T>` |
| `rm_outdoorsound_attenuation_coefficient` | `double frequency, double temperature, double relative_humidity, double pressure` | `double * out` | `attenuation_coefficient::<T>` |
| `rm_outdoorsound_barrier_path_difference` | `const double * source, const double * edge, const double * receiver` | `double * out` | `barrier_path_difference::<T>` |
| `rm_outdoorsound_fresnel_number` | `double path_difference, double wavelength` | `double * out` | `fresnel_number::<T>` |
| `rm_outdoorsound_barrier_attenuation` | `double path_difference, double wavelength, double c2, double c3, double meteorological_factor` | `double * out` | `barrier_attenuation::<T>` |
| `rm_outdoorsound_kurze_anderson_attenuation` | `double fresnel_number` | `double * out` | `kurze_anderson_attenuation::<T>` |
| `rm_outdoorsound_receiver_level` | `double sound_power_level, double directivity_correction, const double * attenuations, size_t attenuations_len` | `double * out` | `receiver_level::<T>` |
| `rm_outdoorsound_meteorological_correction` | `double c0, double source_height, double receiver_height, double distance` | `double * out` | `meteorological_correction::<T>` |
| `rm_outdoorsound_a_weighted_level` | `const double * band_levels, size_t band_levels_len, const double * a_corrections, size_t a_corrections_len` | `double * out` | `a_weighted_level::<T>` |
| `rm_outdoorsound_ground_attenuation_alternative` | `double mean_height, double distance` | `double * out` | `ground_attenuation_alternative::<T>` |
| `rm_outdoorsound_path_length_difference` | `double source_height, double receiver_height, double distance` | `double * out` | `path_length_difference::<T>` |
| `rm_outdoorsound_specular_cos_angle` | `double source_height, double receiver_height, double distance` | `double * out` | `specular_cos_angle::<T>` |
| `rm_outdoorsound_two_ray_excess_attenuation` | `double source_height, double receiver_height, double distance, double wavenumber, const double * reflection` | `double * out` | `two_ray_excess_attenuation::<T>` |
| `rm_outdoorsound_delany_bazley_impedance` | `double frequency, double flow_resistivity` | `rm_outdoorsound_complex * out` | `delany_bazley_impedance::<T>` |
| `rm_outdoorsound_plane_wave_reflection_coefficient` | `const double * impedance, double cos_angle` | `rm_outdoorsound_complex * out` | `plane_wave_reflection_coefficient::<T>` |
| `rm_outdoorsound_ray_radius_of_curvature` | `double sound_speed, double gradient, double launch_angle` | `double * out` | `ray_radius_of_curvature::<T>` |
| `rm_outdoorsound_ray_height` | `double sound_speed, double gradient, double launch_angle, double distance` | `double * out` | `ray_height::<T>` |
| `rm_outdoorsound_shadow_zone_distance` | `double source_height, double receiver_height, double sound_speed, double gradient` | `double * out` | `shadow_zone_distance::<T>` |
| `rm_outdoorsound_point_source_level` | `double sound_power_level, double directivity_factor, double distance` | `double * out` | `point_source_level::<T>` |
| `rm_outdoorsound_divergence_between` | `double reference_distance, double distance` | `double * out` | `divergence_between::<T>` |
| `rm_outdoorsound_line_source_level` | `double sound_power_level, double distance` | `double * out` | `line_source_level::<T>` |
| `rm_outdoorsound_finite_line_source_level` | `double sound_power_level, double distance, double start, double end` | `double * out` | `finite_line_source_level::<T>` |
| `rm_outdoorsound_error_kind` | `int32_t code` | Return: `int32_t` kind | C boundary query |
| `rm_outdoorsound_error_kind_name` | `int32_t code` | Return: `const char *` | C boundary query |
| `rm_outdoorsound_version` | None | Return: `const char *` | `VERSION` |

## Example

The [C99 program](../capi/examples/example.c) prints five values from different
modules and one failed call with its code, kind, name, position, field and reason.
It checks each successful status before printing a value. The `_f32` value is
explicitly promoted to `double` for `printf`. The gate builds and runs both link
forms and compares their output with this block:

<!-- expected output of capi/examples/example.c -->
```text
air: 0.00466473187382148 dB/m
point source: 55.0285012730587 dB
ground path: 0.0599812614802737 m
barrier: 16.0065789114176 dB
ray radius f32: 3400 m
error: code=769 kind=1 name=invalid_input position=2 field=relative_humidity reason=must be in the stated closed range
```
