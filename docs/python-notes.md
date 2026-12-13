# pyrmathoutdoorsound: notes for Python users

## Number types

A number argument can be a `float` or an `int`.
A `str` raises `TypeError`.
Each function has a single precision form with the suffix `_f32`.
An `_f32` function calculates in single precision and returns Python numbers.

```python
import pyrmathoutdoorsound as ods

double = ods.divergence_between(1, 3)
single = ods.divergence_between_f32(1, 3)
assert double != single
assert abs(double - single) < 1e-5
```

## Units

Units are SI: hertz, kelvin, pascal, metre, metre per second and radian.
Relative humidity and molar concentration are in percent. Levels and attenuations are in decibels.

## Complex values

An impedance and a reflection coefficient are Python `complex` numbers.
The time convention is `exp(+i omega t)`, so a passive ground impedance has a negative imaginary part.

```python
import pyrmathoutdoorsound as ods

impedance = ods.delany_bazley_impedance(500.0, 200000.0)
assert impedance.real > 0 > impedance.imag
coefficient = ods.plane_wave_reflection_coefficient(impedance, 1.0)
assert abs(coefficient) < 1
```

## Points and sequences

A point is a pair `(x, y)` with `y` up.
Pass band levels, corrections and attenuations as a `list`, a `tuple`, an `array.array` or another iterable of numbers.
The package copies each input and does not change your data.
NumPy is not necessary.

```python
from array import array

import pyrmathoutdoorsound as ods

level = ods.a_weighted_level(array("d", [60.0, 60.0]), (0.0, 0.0))
assert abs(level - 63.0103) < 1e-4
assert ods.receiver_level(100.0, 0.0, [51.0, 2.0]) == 47.0
```

## NaN and infinity

NaN or infinity as an argument raises `InvalidInputError`.
A value that is too large for single precision is infinity in an `_f32` function.

```python
import math

import pyrmathoutdoorsound as ods

try:
    ods.point_source_level(100.0, 1.0, math.nan)
except ods.InvalidInputError as error:
    assert error.name == "distance"
else:
    raise AssertionError("no error")
```

## Errors

A failed calculation raises a subclass of `OutdoorSoundError`.

| Python class | `kind` | `kind_name` | Rust variant | Also a |
|---|---|---|---|---|
| `InvalidInputError` | 1 | `invalid_input` | `InvalidInput` | `ValueError` |
| `NoValueError` | 2 | `no_value` | `NoValue` | `ArithmeticError` |

The field `name` is the name of the argument at fault. It is empty for `NoValueError`.
The field `reason` says what is wrong. The text of the exception is the text of the Rust error.

```python
import pyrmathoutdoorsound as ods

try:
    ods.shadow_zone_distance(1.0, 1.5, 340.0, 0.1)
except ods.NoValueError as error:
    assert error.kind_name == "no_value"
else:
    raise AssertionError("no error")
```

## Threads and the GIL

You can call the functions from many threads at the same time.
The functions have no state. They hold the GIL, because one call is very short.
A test runs the fixture calls on 8 threads and compares them with a serial run.

## Same bits as Rust

A test replays the fixture rows and compares the 64 bits of each result with the Rust results.
See [the Python documentation](python.md) for the list of functions.
