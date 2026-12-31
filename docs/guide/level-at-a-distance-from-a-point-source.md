# Find the sound level at a distance from a point source

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

Use `point_source_level`. It gives the sound pressure level in dB at a distance from a small source (a point source) in free air. The level falls by about 6 dB each time the distance doubles.

## Example in Rust

```rust
use ricemath_outdoor_sound::spreading::point_source_level;

fn main() {
    // Power level 100 dB, directivity factor 1 (no direction), distance 50 m.
    let level = point_source_level(100.0_f64, 1.0, 50.0).unwrap();
    println!("{level:.2} dB");
}
```

```text
55.03 dB
```

## The same call in Python

```python
import pyrmathoutdoorsound as ods

level = ods.point_source_level(100.0, 1.0, 50.0)
print(f"{level:.2} dB")
```

## Inputs

| Name | Unit | Range | Outside the range |
| --- | --- | --- | --- |
| `sound_power_level` | dB (re 1 pW) | any finite number | `InvalidInput` |
| `directivity_factor` | none | finite, above 0 (1 for equal sound in all directions) | `InvalidInput` |
| `distance` | metre | finite, above 0 | `InvalidInput` |

## Errors

- `InvalidInput` names the first argument that breaks its limit, in argument order. Change that argument.
- `NoValue` means the result is not finite. Change the inputs.
Example: a distance of 0 gives `InvalidInput` with the name `distance`.

## Pitfalls

- The distance is in metres. A distance in feet gives a wrong level.
- The directivity factor is not a level in dB. Pass 1, not 0.
- The `f32` form (`ods.point_source_level_f32` in Python) has fewer digits than the `f64` form. Use `f64` for a result that you compare with a limit.
- The formula is for free air. It has no ground, wall or air absorption.

## Related

[`point_source_level`](../pages/functions.md), [change with distance](level-change-with-distance.md), [level at a listener](level-at-a-listener.md)

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
