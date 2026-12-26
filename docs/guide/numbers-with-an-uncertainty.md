# ricemath-outdoor-sound: numbers with an uncertainty

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#kotlin) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#php) | [Swift (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#swift) | [Visual Basic (under construction)](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/pages/under-construction.md#vb) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

## When to use it

Use the plain calls when your inputs are single numbers. Read this page when you know how far
each input can be wrong and want to know how far the result can be wrong. Skip it if you do not.

A measured number is a value and a `std_dev`. The `std_dev` is the standard deviation of the input:
a spread of about 2 in 3 of the readings. It has the unit of its input. For a temperature it is a
difference in kelvin. A `std_dev` of 0 means the input is exact.

The result has the same value as the plain call, to the last bit. It also has a `std_dev`. The
`std_dev` of the result is found from the slope of the result for each input. The method is first
order: it is good when each `std_dev` is small against the scale on which the function bends.

## Without uncertainty nothing changes

- The plain call keeps its name, its arguments, its types and its error messages.
- The plain call gives the same bits as before and is not slower.
- You pass no new argument. You install nothing more.
- Each language that has the uncertain form uses the name of the plain call or a name with the suffix `_u` (`U` in Go, `_U` in Excel).

## One example in each language

The plain call comes first. The uncertain call takes one measured number (value, `std_dev`) for each
input, in the order of the plain call.

### Rust

Plain:

```rust
use ricemath_outdoor_sound::absorption::molar_concentration_water_vapour;

fn main() {
    let alpha = molar_concentration_water_vapour(50.0_f64, 293.15, 101_325.0).unwrap();
    println!("{alpha:.5}");
}
```

```text
1.15304
```

Uncertain (the temperature is known to 0.5 K and the humidity to 2 percent):

```rust
use ricemath_outdoor_sound::absorption::molar_concentration_water_vapour_u;
use ricemath_outdoor_sound::uncertain::Measured;

fn main() {
    let m = |value, std_dev| Measured::new(value, std_dev).unwrap();
    let alpha = molar_concentration_water_vapour_u(
        m(50.0_f64, 2.0),
        m(293.15, 0.5),
        m(101_325.0, 0.0),
    )
    .unwrap();
    println!("{:.5} +/- {:.5}", alpha.value, alpha.std_dev);
}
```

```text
1.15304 +/- 0.05832
```

### Java

| Plain | Uncertain |
| --- | --- |
| `double level = OutdoorSound.pointSourceLevel(100.0, 1.0, 50.0);` | `UncertainResult level = OutdoorSound.pointSourceLevel(new Measured(100.0, 1.0), Measured.exact(1.0), new Measured(50.0, 0.5));` |

`level.value()` has the bits of the plain result. `level.stdDev()` is its standard deviation. The
inputs are independent unless you give a correlation matrix to a `Propagate` method.

### Go

| Plain | Uncertain |
| --- | --- |
| `outdoorsound.SaturationPressureRatio(293.15)` | `outdoorsound.SaturationPressureRatioU(outdoorsound.Measured[float64]{Value: 293.15, StdDev: 0.5})` |

The result has `Value`, `StdDev` and a warning.

### C# and .NET

| Plain | Uncertain |
| --- | --- |
| `double level = OutdoorSound.PointSourceLevel(100.0, 1.0, 50.0);` | `UncertainResult level = OutdoorSound.PointSourceLevel(new Measured(100.0, 1.0), Measured.Exact(1.0), new Measured(50.0, 0.5));` |

`level.Value` has the bits of the plain result. `level.StdDev` is its standard deviation, `level.Gradient`
the partial derivatives and `level.Warnings` the warnings. The inputs are independent unless you give a
correlation matrix to a `Propagate` method. See [C# and .NET](../../csharp/README.md).

### JavaScript

| Plain | Uncertain |
| --- | --- |
| `m.f64.divergenceBetween(1, 10)` | `m.f64.divergenceBetween({ value: 1, stdDev: 0.05 }, { value: 10, stdDev: 1 })` |

The inputs count as independent. The result has `value`, `stdDev`, `warnings` and `unavailable`.

### Perl and MATLAB

The inputs count as independent. The call has the same name as the plain call; see
[Perl](../perl.md) and [MATLAB and Octave](../matlab.md).

### Python, R, Ada, Fortran, COBOL and Excel

See [Python](../python-notes.md), [Ada](../ada.md), [Fortran](../../fortran/README.md),
[COBOL](../../cobol/README.md) and [Excel](../excel.md). Each page has the plain call first.

## A warning

A warning `near_limit` means that the input, plus or minus 2 standard deviations, leaves its range.
You get the full result and a warning that names the input. It is not a failure. An input whose
value is outside its range is an error, as in the plain call.

```rust
use ricemath_outdoor_sound::absorption::molar_concentration_water_vapour_u;
use ricemath_outdoor_sound::uncertain::Measured;

fn main() {
    let m = |value, std_dev| Measured::new(value, std_dev).unwrap();
    let alpha = molar_concentration_water_vapour_u(
        m(99.0_f64, 2.0),
        m(293.15, 0.0),
        m(101_325.0, 0.0),
    )
    .unwrap();
    println!("{:?}", alpha.warning.map(|w| w.to_string()));
}
```

```text
Some("near_limit: relative_humidity")
```

In Rust the warning is in the field `warning`. In Java it is in `warnings()`. In JavaScript it is in
`warnings` and in `console.warn`. In Python it calls `warnings.warn` with `NearLimitWarning`.

## Near a corner

A corner is a place where the formula changes but the value does not jump. Near a corner the result
has the `near_limit` warning and the larger `std_dev` of the two sides. Do not read the result as
a symmetric `+/-` there: the real spread is skewed.

## An output that is unavailable

A place where the value jumps has no correct `std_dev`. That output is unavailable, with the
reason. The other outputs of the same call are normal. A function with one output gives an error.
When you meet it, move the input away from the jump, or give the input an exact value (`std_dev` 0).

## Correlated inputs

Inputs count as independent unless you give a correlation matrix. The variance of the result is the
sum over i and j of `g[i] g[j] u[i] u[j] r[i][j]`: `g` is the slope for each input, `u` the standard
deviation and `r` the correlation matrix. Use the `_propagate` form, or the option of your language,
to give `r`. A `std_dev` that is negative, infinite or not a number gives an error that names
`std_dev`.

## Which functions

[The list of functions](../pages/functions.md) names the uncertain form of each function, the limits
and corners that give a warning, and the jumps. [The scope](../uncertainty-scope.md) lists the
functions that take plain numbers only.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->

The measured-value types (`Measured`, `Uncertain`, `Warning`, `WarningKind`, `Unavailable`, `Field`) are shared by the ricemath libraries: they come from `ricemath-core` (`num_core::measured`) and this library re-exports them at `uncertain::`. A `Measured` value of another ricemath library goes into a `_u` function with no conversion; `Measured::from_fraction` makes an input with no uncertainty.
