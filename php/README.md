# Outdoor sound for PHP

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

This library estimates how much sound reaches a place outdoors.
It calculates air loss, spreading, ground reflection, barriers and bent sound rays.
You supply air conditions, distances and the coefficients that your model needs.
Use PHP 8.2 or later with the `ffi` extension. No other PHP package is needed.

## Install and run

Use a copy of the repository. The PHP package is the folder `php/`. It calls the C library of the project.

1. Build the C library: `cargo build --release -p ricemath-outdoor-sound-capi`. This makes `target/release/libricemath_outdoor_sound_capi.so` (`.dylib` on macOS, `.dll` on Windows).
2. Copy the folder `php/` into your project. Put the C library file in `php/lib/`, or set the variable `RICEMATH_OUTDOOR_SOUND_LIB` to its full path. The loader tries the variable first, then `php/lib/`, then the system search path. When all fail, the exception lists each place that it tried.
3. Add the folder as a Composer path repository in the `composer.json` of your project:

```json
{
    "repositories": [{"type": "path", "url": "php"}],
    "require": {"ricemath/outdoor-sound": "*@dev"}
}
```

   Without Composer, use `require 'php/src/autoload.php';`.

The `ffi` extension must be on, and the setting `ffi.enable` must allow it. For the command line, the default value `preload` is enough. A web server needs `ffi.enable=1` in `php.ini`: with `preload`, `FFI::cdef` does not work in a web request, and the first call throws an exception that says so. You can also name `php/src/autoload.php` in `opcache.preload`, so that the server compiles the classes of the package once at start.

## Example

Save this complete example as `example.php` next to the file `vendor/autoload.php`:

```php
<?php

declare(strict_types=1);

require __DIR__ . '/vendor/autoload.php';

use RiceMath\OutdoorSound\Measured;
use RiceMath\OutdoorSound\OutdoorSound;
use RiceMath\OutdoorSound\OutdoorSoundException;

$level = OutdoorSound::pointSourceLevel(100.0, 1.0, 50.0);
printf("Receiver: %.3F dB\n", $level);
try {
    OutdoorSound::kurzeAndersonAttenuation(-1.0);
} catch (OutdoorSoundException $error) {
    echo $error->kind->label(), ': ', $error->field, "\n";
}
$measured = OutdoorSound::pointSourceLevelMeasured(
    new Measured(100.0, 1.0),
    Measured::exact(1.0),
    new Measured(50.0, 0.5),
);
printf("Measured: %.3F dB, standard deviation %.3F dB\n", $measured->value, $measured->stdDev());
```

Output:

```text
Receiver: 55.029 dB
INVALID_INPUT: fresnel_number
Measured: 55.029 dB, standard deviation 1.004 dB
```

## Read an error

A rejected calculation throws `OutdoorSoundException`. It extends `RuntimeException`.
`$error->kind` is a case of the enum `ErrorKind`: `InvalidInput`, `NoValue`, `NullPointer`, `Panic`, `UnknownError`, `BadStdDev`, `BadCorrelation`, `Unavailable` or `Library` (the C library did not load). `$error->kind->label()` gives the C name, for example `INVALID_INPUT`.
`$error->field` names the C input and `$error->reason` explains the failure.
`parameterPosition()` is the one-based C position, or zero when it is not known.
The message holds the kind, the field and the reason. C status numbers are never calculation results.

`$error->set` is the C presence mask. Call `hasExpected()`, `hasFound()`, `hasIndex()`, `hasExpectedValue()` and `hasFoundValue()` before you read `expected`, `found`, `index`, `expectedValue` or `foundValue`. A zero in a field that is not present has no meaning.
A list with a wrong length throws `InvalidArgumentException` before the C call.

## Uncertainty

Each calculation has a plain call that returns a number. It also has a call with the ending `Measured`, which takes `Measured` inputs, and a call with the ending `Propagate`.
A `Measured` object holds a value and a standard deviation. The standard deviation is finite and not negative. `Measured::exact(x)` has the standard deviation 0.

- A `Measured` call returns an `UncertainResult`. Its `value` equals the result of the plain call, bit for bit. `stdDev()` is the standard deviation.
- A `Propagate` call takes the lists `$values`, `$stdDevs` and `$correlation`. `$correlation` is `null` (independent inputs) or the row-major n by n matrix. It returns an `UncertainResult` with the list `gradient`. A result with two outputs is a `ComplexUncertainResult` with `re` and `im`.
- Always read the note. `note` is not zero when the input is near a limit (`near_limit`) or when the standard deviation is not available. `noteText()` gives the words of the note.
- When the library marks a standard deviation as unavailable, `isAvailable()` is false and `stdDev()` throws an `OutdoorSoundException` of the kind `Unavailable`.
- A bad standard deviation throws the kind `BadStdDev`. A bad correlation matrix throws `BadCorrelation`.

See also [the guide](../docs/guide/numbers-with-an-uncertainty.md).

## Functions

Call the static methods of `RiceMath\OutdoorSound\OutdoorSound`.
Each calculation has a `double` form (`name`) and a `float` form (`nameF32`). The `float` form rounds each input and the result to single precision.
A `Measured` form (`nameMeasured`, `nameMeasuredF32`) and a `Propagate` form (`namePropagate`, `namePropagateF32`) exist for the calculations that have an uncertainty.
`delanyBazleyImpedance` and `planeWaveReflectionCoefficient` return a `Complex` with `re` and `im`. A complex input or a point is a list of two numbers (real then imaginary, or x then y). In a `Measured` call it is a `MeasuredComplex`.
Slices are PHP lists of numbers.
`OutdoorSound::version()`, `errorKind()`, `errorKindName()` and `noteText()` give the library version and the texts of the kinds and notes.

Lengths use metres, temperatures kelvin, pressure pascals and angles radians.
Relative humidity and molar concentration use percent. Levels and losses use decibels.
The spreading functions assume air impedance of 400 pascal seconds per metre.
The input limits are numerical checks; you must check the range of the physical model.
Supply table coefficients and limits yourself. The equations do not replace engineering judgement.

<!-- generated: functions begin -->
<!-- generated: functions end -->

## Release notes

No release yet.

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
