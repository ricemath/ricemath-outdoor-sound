# C user guide: ricemath-outdoor-sound

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library helps you estimate how much sound reaches a place outdoors.
It calculates how sound changes as it crosses air, passes over ground, or meets a wall.
Engineers and programmers can use it to build noise tools.
For example, you can estimate how much a pump can be heard at a nearby house.
You supply the sound from the pump, the distances, and the air conditions.
You can then compare the result with a case that has a wall between the pump and the house.

The C library is a thin layer around the Rust library. It has 25 operations.
Each operation has a `double` form and a `float` form (the name ends in `_f32`).
The header is written in C99. The header also compiles as C++11.
See [the function reference](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/functions.md) for the shared plain-language descriptions.

## Install

The C library works on Linux, macOS and Windows. It is not on a package registry.
You build it from source, or you use a prebuilt archive. In your code, add this line:

```c
#include "ricemath_outdoorsound.h"
```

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

### Prebuilt archives

Get the archives from [GitHub Releases](https://github.com/ricemath/ricemath-outdoor-sound/releases).
The C archive workflow builds these targets:

| Target | Level | Archive type | Note |
|---|---|---|---|
| `x86_64-unknown-linux-gnu` | baseline | `.tar.gz` | normal, recommended |
| `aarch64-unknown-linux-gnu` | baseline | `.tar.gz` | normal, recommended |
| `x86_64-apple-darwin` | baseline | `.tar.gz` | normal, recommended |
| `aarch64-apple-darwin` | baseline | `.tar.gz` | normal, recommended |
| `x86_64-pc-windows-msvc` | baseline | `.zip` | normal, recommended |
| `aarch64-pc-windows-msvc` | baseline | `.zip` | normal, recommended |
| `x86_64-unknown-linux-gnu` | x86-64-v3 | `.tar.gz` | for a processor with AVX2 |
| `x86_64-unknown-linux-gnu` | x86-64-v4 | `.tar.gz` | for a processor with AVX-512 |
| `x86_64-pc-windows-msvc` | x86-64-v3 | `.zip` | for a processor with AVX2 |
| `x86_64-pc-windows-msvc` | x86-64-v4 | `.zip` | for a processor with AVX-512 |

Use the baseline archive unless you know the level of your processor. The level archives are named
`ricemath-outdoor-sound-capi-<version>-<target>-<level>`. They are built with `-C target-feature=-fma`,
so that no fused multiply-add changes a result bit. A program stops on a processor below the level of its archive.
On Linux, `/lib64/ld-linux-x86-64.so.2 --help` lists the levels that the processor supports.
A level archive that the build runner could not run has a line `<target> <level>: built and not run` in the release text.

The name is `ricemath-outdoor-sound-capi-<version>-<target>.tar.gz`.
Windows uses `ricemath-outdoor-sound-capi-<version>-<target>.zip`.
Each archive has an `include/` folder and a `lib/` folder.
The header is `ricemath_outdoorsound.h`.
The archive also includes a copy named `ricemath_outdoor_sound.h`.
Linux and macOS include shared and static libraries.
A program finds the shared library by its name, not by the build folder: on Linux the SONAME is `libricemath_outdoor_sound_capi.so`, and on macOS the install name is `@rpath/libricemath_outdoor_sound_capi.dylib`, so link with `-Wl,-rpath` to a folder that holds it, or put it in a standard library folder.
Windows includes the DLL, its import library, and the static library.
Each archive includes `LICENSE-MIT` and `NOTICE`.

Download all ten archives and `SHA256SUMS.txt` from the same release.
Run this command in the download folder:

```sh
sha256sum -c SHA256SUMS.txt
```

Check that each file has an `OK` result before you extract an archive.
Use a SHA-256 tool with checksum-file support if `sha256sum` is not available.
Tag pushes for `v*` and `c-v*` attach the archives to a release.
A manual workflow run only builds workflow artifacts.

## Quick start

This program calculates air loss, spreading loss and barrier loss, and combines them.
Compile it with the commands in the Install section.

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double air = 0.0;
    double spread = 0.0;
    double barrier = 0.0;
    double level = 0.0;
    double total_loss[3];

    /* Air loss in dB per metre. You give this number; here it is 0.005. */
    air = 0.005;
    /* Level of a 100 dB source with no directivity, 50 m away. */
    if (rm_outdoorsound_point_source_level(100.0, 1.0, 50.0, &spread, NULL) != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    /* Extra loss of a barrier with Fresnel number 2. */
    if (rm_outdoorsound_kurze_anderson_attenuation(2.0, &barrier, NULL) != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    total_loss[0] = air * 50.0;
    total_loss[1] = barrier;
    total_loss[2] = 100.0 - spread;
    if (rm_outdoorsound_receiver_level(100.0, 0.0, total_loss, 3, &level, NULL)
        != RM_OUTDOORSOUND_OK) {
        return EXIT_FAILURE;
    }
    (void)printf("air loss over 50 m: %.4f dB\n", total_loss[0]);
    (void)printf("point source level: %.4f dB\n", spread);
    (void)printf("barrier loss: %.4f dB\n", barrier);
    (void)printf("receiver level: %.4f dB\n", level);
    return EXIT_SUCCESS;
}
```

It prints:

```text
air loss over 50 m: 0.2332 dB
point source level: 55.0285 dB
barrier loss: 16.0066 dB
receiver level: 38.7887 dB
```

This short program shows how to catch an error. The humidity 150 % is above the limit of 100 %.

```c
#include <stdio.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value = 0.0;
    rm_outdoorsound_error_detail detail;
    int32_t code = rm_outdoorsound_molar_concentration_water_vapour(150.0, 293.15, 101325.0,
                                                                      &value, &detail);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)printf("kind=%d name=%s field=%s reason=%s\n",
                     (int)rm_outdoorsound_error_kind(code),
                     rm_outdoorsound_error_kind_name(code), detail.field, detail.reason);
        return 1;
    }
    (void)printf("%.15g\n", value);
    return 0;
}
```

It prints:

```text
kind=1 name=invalid_input field=relative_humidity reason=must be in the stated closed range
```

## Functions

| Function | What it does |
|---|---|
| [`rm_outdoorsound_saturation_pressure_ratio`](#rm_outdoorsound_saturation_pressure_ratio) | Tells you how much water vapour the air can hold at a given temperature. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`rm_outdoorsound_molar_concentration_water_vapour`](#rm_outdoorsound_molar_concentration_water_vapour) | Tells you what share of the air molecules are water. |
| [`rm_outdoorsound_relaxation_frequency_oxygen`](#rm_outdoorsound_relaxation_frequency_oxygen) | Tells you the frequency that describes how oxygen takes up sound energy. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`rm_outdoorsound_relaxation_frequency_nitrogen`](#rm_outdoorsound_relaxation_frequency_nitrogen) | Tells you the frequency that describes how nitrogen takes up sound energy. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`rm_outdoorsound_attenuation_coefficient`](#rm_outdoorsound_attenuation_coefficient) | Tells you how much sound the air removes per metre at one frequency. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`rm_outdoorsound_barrier_path_difference`](#rm_outdoorsound_barrier_path_difference) | Tells you how much farther sound must travel over a wall edge. |
| [`rm_outdoorsound_fresnel_number`](#rm_outdoorsound_fresnel_number) | Tells you how large the detour over an edge is compared with a sound wave. |
| [`rm_outdoorsound_barrier_attenuation`](#rm_outdoorsound_barrier_attenuation) | Estimates how much a barrier reduces sound at the listener. |
| [`rm_outdoorsound_kurze_anderson_attenuation`](#rm_outdoorsound_kurze_anderson_attenuation) | Estimates the sound reduction from a screen. |
| [`rm_outdoorsound_receiver_level`](#rm_outdoorsound_receiver_level) | Tells you the level left at the listener after the losses you supply. |
| [`rm_outdoorsound_meteorological_correction`](#rm_outdoorsound_meteorological_correction) | Tells you the weather correction for a source and listener at a chosen distance. Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md). |
| [`rm_outdoorsound_a_weighted_level`](#rm_outdoorsound_a_weighted_level) | Combines sound levels from several frequency bands into one level adjusted for human hearing. |
| [`rm_outdoorsound_ground_attenuation_alternative`](#rm_outdoorsound_ground_attenuation_alternative) | Estimates the sound reduction due to ground with a simple height-and-distance model. |
| [`rm_outdoorsound_path_length_difference`](#rm_outdoorsound_path_length_difference) | Tells you how much farther sound travels when it reflects from flat ground. |
| [`rm_outdoorsound_specular_cos_angle`](#rm_outdoorsound_specular_cos_angle) | Tells you the angle measure needed to calculate a flat ground reflection. |
| [`rm_outdoorsound_two_ray_excess_attenuation`](#rm_outdoorsound_two_ray_excess_attenuation) | Tells you how a ground reflection changes the sound level at a listener. |
| [`rm_outdoorsound_delany_bazley_impedance`](#rm_outdoorsound_delany_bazley_impedance) | Estimates how a porous ground surface responds to sound. |
| [`rm_outdoorsound_plane_wave_reflection_coefficient`](#rm_outdoorsound_plane_wave_reflection_coefficient) | Tells you how much of a wave a ground surface reflects and how its timing changes. |
| [`rm_outdoorsound_ray_radius_of_curvature`](#rm_outdoorsound_ray_radius_of_curvature) | Tells you how tightly a sound path bends when sound speed changes steadily with height. |
| [`rm_outdoorsound_ray_height`](#rm_outdoorsound_ray_height) | Tells you how far a sound path rises or falls at a chosen distance. |
| [`rm_outdoorsound_shadow_zone_distance`](#rm_outdoorsound_shadow_zone_distance) | Tells you where direct sound stops reaching the ground-level region in the upward-bending model. |
| [`rm_outdoorsound_point_source_level`](#rm_outdoorsound_point_source_level) | Tells you the sound level at a chosen distance from a small source. |
| [`rm_outdoorsound_divergence_between`](#rm_outdoorsound_divergence_between) | Tells you how much the level from a small source drops when the listener moves. |
| [`rm_outdoorsound_line_source_level`](#rm_outdoorsound_line_source_level) | Tells you the sound level beside a very long line of sources. |
| [`rm_outdoorsound_finite_line_source_level`](#rm_outdoorsound_finite_line_source_level) | Tells you the sound level beside a line of sources with two ends. |
| [`rm_outdoorsound_error_kind`](#rm_outdoorsound_error_kind) | Reads the kind from a full status code. |
| [`rm_outdoorsound_error_kind_name`](#rm_outdoorsound_error_kind_name) | Gives the name of a status kind. |
| [`rm_outdoorsound_version`](#rm_outdoorsound_version) | Gives the library version text. |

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

### `rm_outdoorsound_saturation_pressure_ratio`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you how much water vapour the air can hold at a given temperature. Use it when you need the saturation pressure relative to a fixed air pressure.

**Call:** `rm_outdoorsound_saturation_pressure_ratio` takes `double` values. The `_f32` form `rm_outdoorsound_saturation_pressure_ratio_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_saturation_pressure_ratio(double temperature,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `temperature` | `double` | K | air temperature | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Saturation pressure divided by 101325 Pa, with no unit.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_saturation_pressure_ratio(293.15, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
0.0230607495975933
```

**Method:** Uses the saturation pressure equation of ISO 9613-1.

### `rm_outdoorsound_molar_concentration_water_vapour`

**In plain words:** Tells you what share of the air molecules are water. Use it to turn a humidity reading into an input for the gas calculations.

**Call:** `rm_outdoorsound_molar_concentration_water_vapour` takes `double` values. The `_f32` form `rm_outdoorsound_molar_concentration_water_vapour_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_molar_concentration_water_vapour(double relative_humidity,
    double temperature,
    double pressure,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `relative_humidity` | `double` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `temperature` | `double` | K | air temperature | finite and greater than 0 |
| `pressure` | `double` | Pa | air pressure | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Water vapour molar concentration, in percent.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_molar_concentration_water_vapour(50.0, 293.15, 101325.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
1.15303747987967
```

**Method:** Uses the humidity and saturation pressure relation of ISO 9613-1.

### `rm_outdoorsound_relaxation_frequency_oxygen`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how oxygen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `rm_outdoorsound_relaxation_frequency_oxygen` takes `double` values. The `_f32` form `rm_outdoorsound_relaxation_frequency_oxygen_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_relaxation_frequency_oxygen(double molar_concentration,
    double pressure,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molar_concentration` | `double` | % | water molecule share | finite and at least 0 |
| `pressure` | `double` | Pa | air pressure | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Oxygen relaxation frequency, in Hz.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_relaxation_frequency_oxygen(1.0, 101325.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
29648.7304097771
```

**Method:** Uses the oxygen relaxation equation of ISO 9613-1.

### `rm_outdoorsound_relaxation_frequency_nitrogen`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the frequency that describes how nitrogen takes up sound energy. Use it to calculate the sound lost in air.

**Call:** `rm_outdoorsound_relaxation_frequency_nitrogen` takes `double` values. The `_f32` form `rm_outdoorsound_relaxation_frequency_nitrogen_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_relaxation_frequency_nitrogen(double molar_concentration,
    double temperature,
    double pressure,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `molar_concentration` | `double` | % | water molecule share | finite and at least 0 |
| `temperature` | `double` | K | air temperature | finite and greater than 0 |
| `pressure` | `double` | Pa | air pressure | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Nitrogen relaxation frequency, in Hz.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_relaxation_frequency_nitrogen(1.0, 293.15, 101325.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
289
```

**Method:** Uses the nitrogen relaxation equation of ISO 9613-1.

### `rm_outdoorsound_attenuation_coefficient`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you how much sound the air removes per metre at one frequency. Use it to estimate the air loss between a source and a listener.

**Call:** `rm_outdoorsound_attenuation_coefficient` takes `double` values. The `_f32` form `rm_outdoorsound_attenuation_coefficient_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_attenuation_coefficient(double frequency,
    double temperature,
    double relative_humidity,
    double pressure,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | `double` | Hz | sound frequency | finite and greater than 0 |
| `temperature` | `double` | K | air temperature | finite and greater than 0 |
| `relative_humidity` | `double` | % | air moisture relative to saturation | finite, from 0 to 100 inclusive |
| `pressure` | `double` | Pa | air pressure | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Air attenuation in dB/m; multiply by the path length in m to get loss in dB.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_molar_concentration_water_vapour(50.0, 293.15, 101325.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
0.00466473187382148
```

**Method:** Uses the ISO 9613-1 absorption equation with stable forms for its frequency terms.

### Measured calls: `rm_outdoor_sound_<name>_u` and `rm_outdoor_sound_<name>_f32_u`

**In plain words:** Each function that can take uncertain numbers has two measured calls. Include `ricemath_outdoor_sound_uncertain.h` to see them. Each real input becomes a measured pair (`value`, `std_dev`) in the same order as the plain call. A pointer input of the plain call (a complex number, or a point of `barrier_path_difference`) becomes a pointer to measured pairs. A complex result is a struct of two results, real part first. The return value and the error detail follow the plain call; a bad `std_dev` gives status 6 and names the input. The outputs are written only when the return value is 0.

**Always check the `note` of each result.** A note that is not 0 means near_limit (kind 1, plus 256 times the one-based input) or unavailable (kind 2). Read it with `rm_outdoor_sound_note_text`. The plain header and the plain calls do not change.

### `rm_outdoorsound_barrier_path_difference_propagate`

**In plain words:** Propagates uncertainty through `barrier_path_difference`: 6 inputs (source x and y, edge x and y, receiver x and y), 1 output. The `_f32` form takes `float` values. The value has the bits of `rm_outdoorsound_barrier_path_difference`; two of the three points the same gives an unavailable output.

### `rm_outdoorsound_barrier_path_difference`

**In plain words:** Tells you how much farther sound must travel over a wall edge. Use it to describe the wall position before you calculate its effect.

**Call:** `rm_outdoorsound_barrier_path_difference` takes `double` values. The `_f32` form `rm_outdoorsound_barrier_path_difference_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_barrier_path_difference(const double * source,
    const double * edge,
    const double * receiver,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source` | `const double *` | m | source coordinates `[x, y]` (two values: `[x, y]`, in m) | each coordinate finite. Must not be `NULL`; must point to readable, aligned storage. |
| `edge` | `const double *` | m | barrier edge coordinates `[x, y]` (two values: `[x, y]`, in m) | each coordinate finite. Must not be `NULL`; must point to readable, aligned storage. |
| `receiver` | `const double *` | m | listener coordinates `[x, y]` (two values: `[x, y]`, in m) | each finite, with receiver x greater than source x. Must not be `NULL`; must point to readable, aligned storage. |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Signed extra path length in m; positive above the direct line, negative below it. The y direction points up. All coordinates and the result may use another single length unit.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out`, `source`, `edge`, `receiver` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    const double source[2] = {0.0, 2.0};
    const double edge[2] = {50.0, 5.0};
    const double receiver[2] = {100.0, 1.5};
    double value;
    int32_t code = rm_outdoorsound_barrier_path_difference(source, edge, receiver, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
0.211019457316212
```

**Method:** Uses cross products to avoid loss of precision near the direct line.

### `rm_outdoorsound_fresnel_number`

**In plain words:** Tells you how large the detour over an edge is compared with a sound wave. Use it to prepare an input for a barrier estimate.

**Call:** `rm_outdoorsound_fresnel_number` takes `double` values. The `_f32` form `rm_outdoorsound_fresnel_number_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_fresnel_number(double path_difference,
    double wavelength,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `path_difference` | `double` | m | signed extra path length | any finite value |
| `wavelength` | `double` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Signed Fresnel number, with no unit; negative values are retained.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_fresnel_number(0.5, 0.343, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
2.91545189504373
```

**Method:** Scales the path difference by the wavelength.

### `rm_outdoorsound_barrier_attenuation`

**In plain words:** Estimates how much a barrier reduces sound at the listener. Use it when you supply the barrier coefficients and the weather factor for your case.

**Call:** `rm_outdoorsound_barrier_attenuation` takes `double` values. The `_f32` form `rm_outdoorsound_barrier_attenuation_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_barrier_attenuation(double path_difference,
    double wavelength,
    double c2,
    double c3,
    double meteorological_factor,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `path_difference` | `double` | m | signed extra path length | any finite value |
| `wavelength` | `double` | m | sound wavelength, in the same length unit as the path difference | finite and greater than 0 |
| `c2` | `double` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `c3` | `double` | no unit | caller-supplied barrier coefficient | finite and greater than 0 |
| `meteorological_factor` | `double` | no unit | caller-supplied weather factor | finite, greater than 0 and at most 1 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Barrier attenuation in dB; no upper limit is applied.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, the logarithm input is not positive, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_barrier_attenuation(0.5, 0.343, 20.0, 3.0, 1.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
19.5647365936092
```

**Method:** Uses the ISO 9613-2 barrier equation form with caller coefficients.

### `rm_outdoorsound_kurze_anderson_attenuation`

**In plain words:** Estimates the sound reduction from a screen. Use it when you have a nonnegative Fresnel number and want the Kurze-Anderson estimate.

**Call:** `rm_outdoorsound_kurze_anderson_attenuation` takes `double` values. The `_f32` form `rm_outdoorsound_kurze_anderson_attenuation_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_kurze_anderson_attenuation(double fresnel_number,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `fresnel_number` | `double` | no unit | extra path measure relative to the wavelength | finite and at least 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Barrier attenuation in dB; the value at zero is 5 dB.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_kurze_anderson_attenuation(2.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
16.0065789114176
```

**Method:** Uses the Kurze-Anderson approximation with a separate zero case.

### `rm_outdoorsound_receiver_level`

**In plain words:** Tells you the level left at the listener after the losses you supply. Use it to combine spreading, air loss, barriers, and other effects.

**Call:** `rm_outdoorsound_receiver_level` takes `double` values. The `_f32` form `rm_outdoorsound_receiver_level_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_receiver_level(double sound_power_level,
    double directivity_correction,
    const double * attenuations,
    size_t attenuations_len,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | `double` | dB re 1 pW | source sound power level | any finite value |
| `directivity_correction` | `double` | dB | level change in the receiver direction | any finite value |
| `attenuations` | `const double *` | dB | list of level losses (array) | each entry finite, including negative values; an empty list is valid. Must not be `NULL`; must point to readable, aligned storage. |
| `attenuations_len` | `size_t` | count | Number of values in `attenuations`. | Zero is valid if the function allows an empty list. |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Receiver level in dB re 20 micropascals when the supplied loss terms include the reference conversion and spreading.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out`, `attenuations` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    const double losses[3] = {20.0, 1.0, 3.0};
    double value;
    int32_t code = rm_outdoorsound_receiver_level(100.0, 0.0, losses, 3, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
76
```

**Method:** Adds the direction correction to source power level and subtracts the sum of the supplied losses.

### `rm_outdoorsound_meteorological_correction`

Withdrawn: see [WITHDRAWN.md](WITHDRAWN.md).

**In plain words:** Tells you the weather correction for a source and listener at a chosen distance. Use it with the weather constant for your application.

**Call:** `rm_outdoorsound_meteorological_correction` takes `double` values. The `_f32` form `rm_outdoorsound_meteorological_correction_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_meteorological_correction(double c0,
    double source_height,
    double receiver_height,
    double distance,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `c0` | `double` | dB | caller-supplied weather constant | finite and at least 0 |
| `source_height` | `double` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `double` | m | receiver height above ground | finite and at least 0 |
| `distance` | `double` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Weather correction in dB.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_meteorological_correction(2.0, 2.0, 1.5, 100.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
1.3
```

**Method:** Uses the ISO 9613-2 distance-and-height relation with caller constant C0.

### `rm_outdoorsound_a_weighted_level`

**In plain words:** Combines sound levels from several frequency bands into one level adjusted for human hearing. Use it when you supply the hearing correction for each band.

**Call:** `rm_outdoorsound_a_weighted_level` takes `double` values. The `_f32` form `rm_outdoorsound_a_weighted_level_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_a_weighted_level(const double * band_levels,
    size_t band_levels_len,
    const double * a_corrections,
    size_t a_corrections_len,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `band_levels` | `const double *` | dB | nonempty list of sound levels (array) | each entry finite. Must not be `NULL`; must point to readable, aligned storage. |
| `band_levels_len` | `size_t` | count | Number of values in `band_levels`. | Zero is valid if the function allows an empty list. |
| `a_corrections` | `const double *` | dB | hearing corrections in matching band order (array) | each entry finite and list length equal to `band_levels`. Must not be `NULL`; must point to readable, aligned storage. |
| `a_corrections_len` | `size_t` | count | Number of values in `a_corrections`. | Zero is valid if the function allows an empty list. |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Combined A-weighted level in dB, with the same reference as the band levels.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out`, `band_levels`, `a_corrections` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    const double levels[3] = {60.0, 65.0, 70.0};
    const double corrections[3] = {-26.2, -16.1, -8.6};
    double value;
    int32_t code = rm_outdoorsound_a_weighted_level(levels, 3, corrections, 3, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
61.6447414657075
```

**Method:** Sums corrected band energies after removing the largest corrected level to avoid overflow.

### `rm_outdoorsound_ground_attenuation_alternative`

**In plain words:** Estimates the sound reduction due to ground with a simple height-and-distance model. Use it when the alternative ground method suits your case.

**Call:** `rm_outdoorsound_ground_attenuation_alternative` takes `double` values. The `_f32` form `rm_outdoorsound_ground_attenuation_alternative_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_ground_attenuation_alternative(double mean_height,
    double distance,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `mean_height` | `double` | m | mean sound path height above ground | finite and at least 0 |
| `distance` | `double` | m | distance from the source | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Ground attenuation in dB, at least 0.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_ground_attenuation_alternative(1.5, 100.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
4.2
```

**Method:** Uses the alternative ground attenuation equation of ISO 9613-2 with a zero lower limit.

### `rm_outdoorsound_path_length_difference`

**In plain words:** Tells you how much farther sound travels when it reflects from flat ground. Use it to compare the reflected path with the direct path.

**Call:** `rm_outdoorsound_path_length_difference` takes `double` values. The `_f32` form `rm_outdoorsound_path_length_difference_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_path_length_difference(double source_height,
    double receiver_height,
    double distance,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | `double` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `double` | m | receiver height above ground | finite and at least 0 |
| `distance` | `double` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Reflected path length minus direct path length, in m; any single length unit can be used for all inputs and the result.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_path_length_difference(2.0, 1.5, 100.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
0.0599812614802737
```

**Method:** Uses a quotient form that avoids subtracting nearly equal path lengths.

### `rm_outdoorsound_specular_cos_angle`

**In plain words:** Tells you the angle measure needed to calculate a flat ground reflection. Use it with the surface reflection function.

**Call:** `rm_outdoorsound_specular_cos_angle` takes `double` values. The `_f32` form `rm_outdoorsound_specular_cos_angle_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_specular_cos_angle(double source_height,
    double receiver_height,
    double distance,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | `double` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `double` | m | receiver height above ground | finite and at least 0 |
| `distance` | `double` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Cosine of the reflected path angle from the ground normal, with no unit; all input lengths may share another single unit.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_specular_cos_angle(2.0, 1.5, 100.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
0.0349785821756186
```

**Method:** Uses the source and receiver heights and the reflected path length.

### `rm_outdoorsound_two_ray_excess_attenuation`

**In plain words:** Tells you how a ground reflection changes the sound level at a listener. Use it when the direct and reflected sound can strengthen or cancel each other.

**Call:** `rm_outdoorsound_two_ray_excess_attenuation` takes `double` values. The `_f32` form `rm_outdoorsound_two_ray_excess_attenuation_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_two_ray_excess_attenuation(double source_height,
    double receiver_height,
    double distance,
    double wavenumber,
    const double * reflection,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | `double` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `double` | m | receiver height above ground | finite and at least 0 |
| `distance` | `double` | m | horizontal source-to-receiver distance | finite and greater than 0 |
| `wavenumber` | `double` | rad/m | phase change per metre of travel | finite and greater than 0 |
| `reflection` | `const double *` | no unit | complex reflected-wave coefficient (two values: `[re, im]`) | each part can be any finite value. Must not be `NULL`; must point to readable, aligned storage. |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Attenuation relative to the direct path alone, in dB; negative values mean an increase. All lengths may share another unit if the wavenumber uses that unit.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite or the waves cancel exactly. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out`, `reflection` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, the waves cancel exactly, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    const double reflection[2] = {0.5, -0.1};
    double value;
    int32_t code = rm_outdoorsound_two_ray_excess_attenuation(2.0, 1.5, 100.0, 18.3, reflection, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
-1.86723709607787
```

**Method:** Adds the direct and reflected complex waves using a stable path difference.

### `rm_outdoorsound_delany_bazley_impedance`

**In plain words:** Estimates how a porous ground surface responds to sound. Use it before you calculate how much sound the surface reflects.

**Call:** `rm_outdoorsound_delany_bazley_impedance` takes `double` values. The `_f32` form `rm_outdoorsound_delany_bazley_impedance_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_delany_bazley_impedance(double frequency,
    double flow_resistivity,
    rm_outdoorsound_complex * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `frequency` | `double` | Hz | sound frequency | finite and greater than 0 |
| `flow_resistivity` | `double` | Pa s/m² | resistance to air flow through the ground | finite and greater than 0 |
| `out` | `rm_outdoorsound_complex *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `rm_outdoorsound_complex` with the fields `re` and `im`. Complex normalized ground impedance, with no unit.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    rm_outdoorsound_complex value;
    int32_t code = rm_outdoorsound_delany_bazley_impedance(1000.0, 20000.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("re=%.15g im=%.15g\n", value.re, value.im);
    return EXIT_SUCCESS;
}
```

Output:

```text
re=1.4829012674426 im=-0.684382440655928
```

**Method:** Uses the one-parameter Delany-Bazley ground model.

### `rm_outdoorsound_plane_wave_reflection_coefficient`

**In plain words:** Tells you how much of a wave a ground surface reflects and how its timing changes. Use it when you know the ground response and the angle at which sound meets it.

**Call:** `rm_outdoorsound_plane_wave_reflection_coefficient` takes `double` values. The `_f32` form `rm_outdoorsound_plane_wave_reflection_coefficient_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_plane_wave_reflection_coefficient(const double * impedance,
    double cos_angle,
    rm_outdoorsound_complex * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `impedance` | `const double *` | no unit | complex normalized surface impedance (two values: `[re, im]`) | finite real part at least 0 and any finite imaginary part. Must not be `NULL`; must point to readable, aligned storage. |
| `cos_angle` | `double` | no unit | cosine of the incoming angle from the surface normal | finite, from 0 to 1 inclusive |
| `out` | `rm_outdoorsound_complex *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `rm_outdoorsound_complex` with the fields `re` and `im`. Complex reflection coefficient, with no unit.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out`, `impedance` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    const double impedance[2] = {2.0, -1.0};
    rm_outdoorsound_complex value;
    int32_t code = rm_outdoorsound_plane_wave_reflection_coefficient(impedance, 0.5, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("re=%.15g im=%.15g\n", value.re, value.im);
    return EXIT_SUCCESS;
}
```

Output:

```text
re=0.0588235294117647 im=-0.235294117647059
```

**Method:** Uses the plane-wave impedance relation with stable complex division.

### `rm_outdoorsound_ray_radius_of_curvature`

**In plain words:** Tells you how tightly a sound path bends when sound speed changes steadily with height. Use it to describe the size of the circular path.

**Call:** `rm_outdoorsound_ray_radius_of_curvature` takes `double` values. The `_f32` form `rm_outdoorsound_ray_radius_of_curvature_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_ray_radius_of_curvature(double sound_speed,
    double gradient,
    double launch_angle,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_speed` | `double` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `double` | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | `double` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Ray radius in m.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, the gradient is zero, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_ray_radius_of_curvature(340.0, -0.1, 0.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
3400
```

**Method:** Uses the circular ray relation for a linear sound speed profile.

### `rm_outdoorsound_ray_height`

**In plain words:** Tells you how far a sound path rises or falls at a chosen distance. Use it when sound speed changes steadily with height.

**Call:** `rm_outdoorsound_ray_height` takes `double` values. The `_f32` form `rm_outdoorsound_ray_height_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_ray_height(double sound_speed,
    double gradient,
    double launch_angle,
    double distance,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_speed` | `double` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `double` | 1/s | change in sound speed per metre of height | any finite value |
| `launch_angle` | `double` | rad | initial ray angle above horizontal | finite and strictly between -pi/2 and pi/2 |
| `distance` | `double` | m | horizontal distance from the launch point | finite and at least 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Ray height relative to the launch point in m; it can be negative.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, the ray turns vertical before the chosen distance, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_ray_height(340.0, -0.1, 0.05, 100.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
6.48093591554526
```

**Method:** Uses a stable circular-ray height relation, including the straight-ray limit.

### `rm_outdoorsound_shadow_zone_distance`

**In plain words:** Tells you where direct sound stops reaching the ground-level region in the upward-bending model. Use it when sound speed decreases with height.

**Call:** `rm_outdoorsound_shadow_zone_distance` takes `double` values. The `_f32` form `rm_outdoorsound_shadow_zone_distance_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_shadow_zone_distance(double source_height,
    double receiver_height,
    double sound_speed,
    double gradient,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `source_height` | `double` | m | source height above ground | finite and at least 0 |
| `receiver_height` | `double` | m | receiver height above ground | finite and at least 0 |
| `sound_speed` | `double` | m/s | sound speed at the reference height | finite and greater than 0 |
| `gradient` | `double` | 1/s | change in sound speed per metre of height | any finite value |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Start distance of the shadow zone in m.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, the gradient is zero or positive, a height reaches or exceeds the zero-sound-speed height, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_shadow_zone_distance(2.0, 1.5, 340.0, -0.1, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
217.58579638659
```

**Method:** Uses the limiting circular rays for a linear sound speed profile.

### `rm_outdoorsound_point_source_level`

**In plain words:** Tells you the sound level at a chosen distance from a small source. Use it for a source that is small compared with that distance.

**Call:** `rm_outdoorsound_point_source_level` takes `double` values. The `_f32` form `rm_outdoorsound_point_source_level_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_point_source_level(double sound_power_level,
    double directivity_factor,
    double distance,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | `double` | dB re 1 pW | source sound power level | any finite value |
| `directivity_factor` | `double` | no unit | power ratio in the receiver direction compared with an equal source in all directions | finite and greater than 0 |
| `distance` | `double` | m | distance from the source | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Sound pressure level in dB re 20 micropascals.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_point_source_level(100.0, 1.0, 50.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
55.0285012730587
```

**Method:** Uses spherical spreading with the supplied directivity factor.

### `rm_outdoorsound_divergence_between`

**In plain words:** Tells you how much the level from a small source drops when the listener moves. Use it to compare two distances.

**Call:** `rm_outdoorsound_divergence_between` takes `double` values. The `_f32` form `rm_outdoorsound_divergence_between_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_divergence_between(double reference_distance,
    double distance,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `reference_distance` | `double` | m | starting source-to-receiver distance | finite and greater than 0 |
| `distance` | `double` | m | distance from the source | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Spreading loss in dB; negative when the new distance is smaller.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_divergence_between(10.0, 100.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
20
```

**Method:** Uses the ratio of distances with a logarithm fallback for extreme ratios.

### `rm_outdoorsound_line_source_level`

**In plain words:** Tells you the sound level beside a very long line of sources. Use it when the separate sources add sound energy without a fixed timing relation.

**Call:** `rm_outdoorsound_line_source_level` takes `double` values. The `_f32` form `rm_outdoorsound_line_source_level_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_line_source_level(double sound_power_level,
    double distance,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | `double` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `double` | m | perpendicular distance to the line | finite and greater than 0 |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Sound pressure level in dB re 20 micropascals.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_line_source_level(100.0, 50.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
76.9897000433602
```

**Method:** Adds the sound energy of an infinite line of independent point sources.

### `rm_outdoorsound_finite_line_source_level`

**In plain words:** Tells you the sound level beside a line of sources with two ends. Use it when the length of the line matters.

**Call:** `rm_outdoorsound_finite_line_source_level` takes `double` values. The `_f32` form `rm_outdoorsound_finite_line_source_level_f32` takes `float` values and gives a `float` result.

```c
int32_t rm_outdoorsound_finite_line_source_level(double sound_power_level,
    double distance,
    double start,
    double end,
    double * out,
    rm_outdoorsound_error_detail * detail);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `sound_power_level` | `double` | dB re 1 pW per m | sound power level per metre of line | any finite value |
| `distance` | `double` | m | perpendicular distance to the line | finite and greater than 0 |
| `start` | `double` | m | first endpoint along the line, measured from the nearest point to the receiver | any finite value |
| `end` | `double` | m | second endpoint in the same coordinates | finite and greater than `start` |
| `out` | `double *` | see Result | Receives the result on success. | Must not be `NULL`; must be writable and aligned; must not overlap `detail`. |
| `detail` | `rm_outdoorsound_error_detail *` | none | Optional caller-owned structure that receives error detail. | Can be `NULL`. |

**Result:** The function returns an `int32_t` status code. On success (`RM_OUTDOORSOUND_OK`) it writes the result to `*out` as a `double`. Sound pressure level in dB re 20 micropascals.

**Errors:**

- `RM_OUTDOORSOUND_INVALID_INPUT` (kind 1): an input breaks a limit in the Inputs table. Change the input to a value inside the limit.
- `RM_OUTDOORSOUND_NO_VALUE` (kind 2): the inputs are valid, but the result is not finite. Change the inputs a little, or check that the case is physically meaningful.
- `RM_OUTDOORSOUND_NULL_POINTER` (kind 3): `out` is `NULL`. Pass a valid pointer.
- `RM_OUTDOORSOUND_PANIC` (kind 4) and `RM_OUTDOORSOUND_UNKNOWN_ERROR` (kind 5): these must not occur for valid calls. Report them as a problem.

The core description of the failure is: An input breaks a limit in the Inputs table, or the result is not finite. When the call fails, `*out` stays unchanged. Read `detail->field` and `detail->reason` to see which input failed.

**Example:**

```c
#include <stdio.h>
#include <stdlib.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    double value;
    int32_t code = rm_outdoorsound_finite_line_source_level(100.0, 50.0, -20.0, 20.0, &value, NULL);

    if (code != RM_OUTDOORSOUND_OK) {
        (void)fprintf(stderr, "error code %d\n", (int)code);
        return EXIT_FAILURE;
    }
    (void)printf("%.15g\n", value);
    return EXIT_SUCCESS;
}
```

Output:

```text
70.8321206704978
```

**Method:** Adds the sound energy over the segment using a stable angle difference.

### `rm_outdoorsound_error_kind`

**In plain words:** Tells you the kind of an error from its full status code. Use it to decide what to do when a call fails.

**Call:**

```c
int32_t rm_outdoorsound_error_kind(int32_t code);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `code` | `int32_t` | none | A full status code from a numeric function. | Any value. |

**Result:** An `int32_t` kind: 0 for success, 1 for invalid input, 2 for no value, 3 for null pointer, 4 for panic, 5 for unknown error. The code 769 has kind 1.

**Errors:** None. The function accepts every value; an unknown low byte gives kind 5.

**Example:**

```c
#include <stdio.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    (void)printf("%d\n", (int)rm_outdoorsound_error_kind(769));
    return 0;
}
```

Output:

```text
1
```

**Method:** Takes the low byte of the code.

### `rm_outdoorsound_error_kind_name`

**In plain words:** Tells you the name of an error kind as text. Use it to write a clear message to a log or screen.

**Call:**

```c
const char * rm_outdoorsound_error_kind_name(int32_t code);
```

**Inputs:**

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| `code` | `int32_t` | none | A full status code from a numeric function. | Any value. |

**Result:** A static, zero-terminated string such as `invalid_input`. Do not free or change it.

**Errors:** None. An unknown kind gives the text `unknown`.

**Example:**

```c
#include <stdio.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    (void)printf("%s\n", rm_outdoorsound_error_kind_name(769));
    return 0;
}
```

Output:

```text
invalid_input
```

**Method:** Reads the low byte of the code and looks up its name.

### `rm_outdoorsound_version`

**In plain words:** Tells you which version of the core library the C library uses. Use it to record the version in your logs.

**Call:**

```c
const char * rm_outdoorsound_version(void);
```

**Inputs:**

This function has no inputs.

| Name | Type | Unit | Meaning | Limits |
|---|---|---|---|---|
| none | `void` | none | No input. | None. |

**Result:** A static, zero-terminated string with the core version. Do not free or change it.

**Errors:** None. The function cannot fail.

**Example:**

```c
#include <stdio.h>

#include "ricemath_outdoorsound.h"

int main(void)
{
    (void)printf("%s\n", rm_outdoorsound_version());
    return 0;
}
```

Output:

```text
0.1.2
```

**Method:** Returns the version text that the core library stores.


## Errors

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

## Number types

The plain functions take `double`. The `_f32` functions take and return `float` (or
pointers to floats for arrays). Their existing results do not change.

For whole numbers use `_i64`: each real input is `int64_t`. An `int32_t` fits with
no loss. This form is necessary because C converts an `int64_t` to `double` with
no message, even above 2^53. A rounded form rejects an integer that a `double`
cannot represent exactly; it does not silently round 9007199254740993.

For fractions use `_ratio`: each real input is `rm_ratio`, defined as
`struct { int64_t num; int64_t den; }`. Its denominator must be nonzero. Negative
denominators and unreduced fractions are accepted. An integer ratio is checked
as an integer. Other ratios are rounded once to `double` for a rounded formula.
The exact Fresnel formula returns a reduced `rm_ratio`; both its numerator and
its positive denominator must fit in `int64_t`, otherwise the call gives an error.
Rounded formulas return `double`, or the existing complex struct with two doubles.
A complex input is a pointer to two ratios or integers, real part then imaginary
part. Outputs and error detail follow the same pointer rules as the plain calls.
No library allocation is needed.

```c
float single;
rm_ratio fraction;
double rounded;
rm_outdoorsound_fresnel_number_f32(0.5f, 0.25f, &single, NULL); /* single = 4 */
rm_outdoorsound_fresnel_number_ratio((rm_ratio){1, 2}, (rm_ratio){1, 4},
                                    &fraction, NULL); /* fraction = {4, 1} */
rm_outdoorsound_fresnel_number_i64(3, 2, &fraction, NULL); /* fraction = {3, 1} */
rm_outdoorsound_divergence_between_ratio((rm_ratio){1, 1}, (rm_ratio){1, 1},
                                        &rounded, NULL); /* rounded = 0 */
```

The [number-form index](number-forms.tsv) determines which forms exist. A `-`
in that index never adds a new C form. Ratio and integer forms are absent for
withdrawn formulas and for the barrier point-array function, as stated in the
index. Existing float declarations remain available. These further omissions
come from the present C binding:

- `rm_outdoorsound_path_length_difference_batch_f32`: the present C binding has no batch-array call.
- `rm_outdoorsound_specular_cos_angle_batch_f32`: the present C binding has no batch-array call.
- `rm_outdoorsound_fresnel_number_batch_f32`: the present C binding has no batch-array call.
- `rm_outdoorsound_receiver_level_ratio`: converting an unbounded input array needs caller work storage that the present binding does not carry.
- `rm_outdoorsound_receiver_level_i64`: converting an unbounded input array needs caller work storage that the present binding does not carry.
- `rm_outdoorsound_a_weighted_level_ratio`: converting an unbounded input array needs caller work storage that the present binding does not carry.
- `rm_outdoorsound_a_weighted_level_i64`: converting an unbounded input array needs caller work storage that the present binding does not carry.

Not in this language: new, from_f64, to_f64, abs, min, max, sqrt, exp, exp_m1, ln, ln_1p, log10, exp10, powf, sin, cos, tanh, atan2, hypot, is_nan, is_finite

## Accuracy

The core library was checked against two independent calculations at 60 digits, against the Python package acoustics and numpy in double precision, and by properties such as symmetry and limits.
The largest error in the core checks is 0.98 `eps * scale` for double precision and 1.473 for single precision. The limit is 16 for every function. Here `eps` is the size of one step of the number type, and `scale` is the size of the result.
A successful C call returns the same bits as the matching Rust call.
These checks test the code against the equations. They do not test the equations against measurements.
The results do not replace the judgement of a qualified engineer.
You supply every table value from the standards, for example band corrections and barrier coefficients.

## Release notes

**C library 0.1.1**

- The C library gives the 25 operations of the Rust library in double and single precision.
- It adds three query functions: `rm_outdoorsound_error_kind`, `rm_outdoorsound_error_kind_name` and `rm_outdoorsound_version`.
- Prebuilt archives are built for six targets and two processor levels. See the Install section.

See the full [CHANGELOG.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/CHANGELOG.d/_frame.md).

## Help

Report a problem at [the issue tracker](https://github.com/ricemath/ricemath-outdoor-sound/issues).

## Numbers with an uncertainty

`a_weighted_level_u`: not exported, the C form comes with its own task.

The plain calls above do not change. This section is for a caller who knows the standard deviation of an input. Include `ricemath_outdoor_sound_uncertain.h` after the plain header. The plain header alone is enough for the plain calls. The release archive holds both headers in `include/`.

**Side by side.** Each plain call has a measured call with `_u` (`double`) or `_f32_u` (`float`) after the name. Each real input becomes a pair `{ value, std_dev }` in the same order. The result is `{ value, std_dev, note, reserved }`.

| Plain | Measured |
| --- | --- |
| `rm_outdoorsound_molar_concentration_water_vapour(h, t, p, &out, NULL)` | `rm_outdoor_sound_molar_concentration_water_vapour_u(h, t, p, &out, NULL)` |

**Checked example.** The [C99 program](../capi/examples/measured.c) makes both calls and reads the `note`. It is built and run, and its output matches this block:

<!-- expected output of capi/examples/measured.c -->
```text
plain: 1.15304 percent
measured: 1.15304 percent, std_dev 0.0583
note: 0 (none)
```

**Input units.** Units are the units of the plain call. Each `std_dev` has the unit of its own value and must be zero or more. A bad `std_dev` gives the status `RM_OUTDOORSOUND_BAD_STD_DEV` plus 256 times the one-based input, and the output memory is not changed.

**Temperature differences.** A temperature in the measured call is an absolute temperature. Its `std_dev` is a difference of temperature in the same unit. The value of a difference is never an absolute temperature.

**Exact inputs.** Give `std_dev` as 0 for an input that you know exactly. A call whose inputs are all exact gives the plain value with `std_dev` 0.

**Warnings and unavailable outputs.** Always check the `note` of each result. A note of 0 has no warning. Kind 1 is `near_limit`: a corner or a limit of an input is within 2 standard deviations, the status is 0, and 256 times the one-based input is added when one input caused it. Kind 2 is `unavailable`: the output jumps within the range of the input, so its `std_dev` is not given. Only the outputs that jump have this note. Read a note with `rm_outdoor_sound_note_text`. An input outside its range, or a jump of the only output, is an error with its own status.

### Lower-level propagation form

Each function also has `rm_outdoorsound_<name>_propagate` and an `_f32` form. It takes arrays: the values, the standard deviations and an optional correlation matrix, and it writes the outputs and an optional gradient.

- **Correlation.** Pass NULL for independent inputs. Otherwise pass a symmetric matrix of `n * n` numbers in row-major order, with 1 on the diagonal and every other number from -1 to 1. A bad matrix gives `RM_OUTDOORSOUND_BAD_CORRELATION`.
- **Gradient.** Pass NULL when you do not need it. Otherwise pass `outputs * inputs` numbers in row-major order: row `i` holds the partial derivatives of output `i` for the inputs in call order.
- **Outputs.** The outputs are an array of `rm_outdoorsound_uncertain` in the order of the plain results.

## Technical notes

**Threads.** There is no stored error state or last-error query. Calls can run concurrently with
separate output and detail storage. Callers must prevent races on shared writable
storage and keep inputs valid throughout a call. Version and kind-name strings are
immutable static data.

**Header.** Generate the header with `python3 -I tools/gen_capi.py`. Check that it is current with `python3 -I tools/gen_capi.py --check`. Do not edit the generated header.

**Checked example.** The [C99 program](../capi/examples/example.c) prints five values from different modules and one failed call. The gate builds and runs it with the static and the shared library and compares its output with this block:

<!-- expected output of capi/examples/example.c -->
```text
water vapour: 1.15303747987967 percent
point source: 55.0285012730587 dB
ground path: 0.0599812614802737 m
barrier: 16.0065789114176 dB
ray radius f32: 3400 m
error: code=257 kind=1 name=invalid_input position=0 field=relative_humidity reason=must be in the stated closed range
```

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
