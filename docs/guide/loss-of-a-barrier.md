# Estimate the sound loss of a barrier

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

Find the extra path of the sound over the barrier edge with `barrier_path_difference`. Turn it into a Fresnel number with `fresnel_number`. Then use `kurze_anderson_attenuation` to get the loss in dB. The loss is at least 5 dB.

## Example in Rust

```rust
use ricemath_outdoor_sound::barrier::{
    barrier_path_difference, fresnel_number, kurze_anderson_attenuation,
};

fn main() {
    // Points are (x, y) in metres. The wavelength is 0.343 m (1 kHz in air).
    let z = barrier_path_difference([0.0_f64, 1.0], [20.0, 4.0], [50.0, 1.5]).unwrap();
    let n = fresnel_number(z, 0.343).unwrap();
    let loss = kurze_anderson_attenuation(n).unwrap();
    println!("{z:.4} m, N {n:.4}, {loss:.2} dB");
}
```

```text
0.3252 m, N 1.8964, 15.78 dB
```

## The same call in Python

```python
import pyrmathoutdoorsound as ods

z = ods.barrier_path_difference((0.0, 1.0), (20.0, 4.0), (50.0, 1.5))
n = ods.fresnel_number(z, 0.343)
print(f"{z:.4f} m, N {n:.4f}, {ods.kurze_anderson_attenuation(n):.2f} dB")
```

## Inputs

| Name | Unit | Range | Outside the range |
| --- | --- | --- | --- |
| `source`, `edge`, `receiver` | metre, (x, y) | finite; the receiver x is above the source x | `InvalidInput` |
| `wavelength` | metre | finite, above 0 | `InvalidInput` |
| `fresnel_number` | none | finite, 0 or more | `InvalidInput`; a negative number is outside this approximation |

## Errors

- `InvalidInput` names the argument that breaks its limit. For example, a wavelength of 0 gives the name `wavelength`.
- `NoValue` means the result is not finite.

## Pitfalls

- The wavelength is the speed of sound divided by the frequency. Use the same length unit for the wavelength and the path.
- `kurze_anderson_attenuation` accepts a Fresnel number of 0 or more. A source in the sight line (a negative path difference) gives a negative Fresnel number: this function does not cover it.
- To use your own coefficients and a weather factor, use `barrier_attenuation` instead.
- The loss is for one frequency. Repeat the call for each band.

## Related

[`barrier_path_difference`](../pages/functions.md), [level at a listener](level-at-a-listener.md), [barrier methods](../methods/barrier.md)

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
