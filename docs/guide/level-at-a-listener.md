# Add the losses on a path to get the level at a listener

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

Use `receiver_level`. It takes the source power level, a directivity correction and a list of losses, all in dB. It gives the level at the listener: power level plus correction minus the sum of the losses.

## Example in Rust

```rust
use ricemath_outdoor_sound::budget::receiver_level;

fn main() {
    // 100 dB source, +3 dB directivity, losses of 20 dB and 5 dB.
    let level = receiver_level(100.0_f64, 3.0, &[20.0, 5.0]).unwrap();
    println!("{level:.2} dB");
}
```

```text
78.00 dB
```

## The same call in Python

```python
import pyrmathoutdoorsound as ods

level = ods.receiver_level(100.0, 3.0, [20.0, 5.0])
print(f"{level:.2} dB")
```

## Inputs

| Name | Unit | Range | Outside the range |
| --- | --- | --- | --- |
| `sound_power_level` | dB | any finite number | `InvalidInput` |
| `directivity_correction` | dB | any finite number | `InvalidInput` |
| `attenuations` | dB each | each finite; the list may be empty | `InvalidInput` (name `attenuations`) |

## Errors

- `InvalidInput` names the first argument with a value that is not finite. A NaN in the list gives the name `attenuations`.
- `NoValue` means the result is not finite.

## Pitfalls

- A loss is a positive number that you subtract. Do not pass a negative number for a loss.
- The function does not find the losses. Find each loss first, for example with `barrier_attenuation`, and pass it in the list.
- An empty list means no loss.

## Related

[`receiver_level`](../pages/functions.md), [barrier loss](loss-of-a-barrier.md), [level from a point source](level-at-a-distance-from-a-point-source.md)

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
