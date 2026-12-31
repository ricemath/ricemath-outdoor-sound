# Find how much the level drops when you move away from a source

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

Use `divergence_between`. It gives the drop in dB when the distance changes from a reference distance to a new distance. A source in free air drops by 20 dB for each factor 10 of distance.

## Example in Rust

```rust
use ricemath_outdoor_sound::spreading::divergence_between;

fn main() {
    // The level is known at 10 m. How much lower is it at 40 m?
    let drop = divergence_between(10.0_f64, 40.0).unwrap();
    println!("{drop:.2} dB");
}
```

```text
12.04 dB
```

## The same call in Python

```python
import pyrmathoutdoorsound as ods

drop = ods.divergence_between(10.0, 40.0)
print(f"{drop:.2} dB")
```

## Inputs

| Name | Unit | Range | Outside the range |
| --- | --- | --- | --- |
| `reference_distance` | metre | finite, above 0 | `InvalidInput` |
| `distance` | metre | finite, above 0 | `InvalidInput` |

## Errors

- `InvalidInput` names the distance that is 0, negative or not finite. Change it.
- `NoValue` means the result is not finite.
Example: a distance of -1 gives `InvalidInput` with the name `distance`.

## Pitfalls

- The result is a drop to subtract from the known level. It is negative when the new distance is smaller than the reference distance.
- Both distances use metres, or both use another length unit. The ratio is what counts.
- For a long line source use `line_source_level` instead: the drop is not the same.

## Related

[`divergence_between`](../pages/functions.md), [level from a point source](level-at-a-distance-from-a-point-source.md), [level at a listener](level-at-a-listener.md)

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
