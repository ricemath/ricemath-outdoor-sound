# Examples

**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md) | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md) | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md) | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md) | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md) | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md) | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md) | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md) | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md) | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md) | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md) | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md) | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md) | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md) | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md) | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md) | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md) | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)

Three complete examples from daily work. Each one is a program in the `examples/` folder. The gate runs each program and compares its output with the output shown here.

## Is the pump too loud at the houses?

A pump has a sound power level of 95 dB (re 1 pW). It stands on hard ground, so it sends its sound into a half space (directivity factor 2). Two houses stand 50 m and 100 m away. `point_source_level` gives the sound pressure level (re 20 micropascal) at each house.

Run it with `cargo run --example daily_pump`.

<!-- example: daily_pump -->
```rust
use std::io::Write;
use std::process::ExitCode;

use ricemath_outdoor_sound::{Error, point_source_level};

fn report() -> Result<String, Error> {
    let near = point_source_level(95.0_f64, 2.0, 50.0)?;
    let far = point_source_level(95.0_f64, 2.0, 100.0)?;
    Ok(format!(
        "level at 50 m: {near:.1} dB\nlevel at 100 m: {far:.1} dB\n"
    ))
}

fn main() -> ExitCode {
    match report() {
        Ok(text) if std::io::stdout().write_all(text.as_bytes()).is_ok() => ExitCode::SUCCESS,
        _ => ExitCode::FAILURE,
    }
}
```

Output:

```text
level at 50 m: 53.0 dB
level at 100 m: 47.0 dB
```

## How much quieter is it farther away?

A listener moves from 10 m to 40 m, then to 160 m from a source. `divergence_between` gives the drop in dB from spreading alone. Each doubling of distance cuts about 6 dB.

Run it with `cargo run --example daily_move`.

<!-- example: daily_move -->
```rust
use std::io::Write;
use std::process::ExitCode;

use ricemath_outdoor_sound::{Error, divergence_between};

fn report() -> Result<String, Error> {
    let first = divergence_between(10.0_f64, 40.0)?;
    let second = divergence_between(10.0_f64, 160.0)?;
    Ok(format!(
        "change from 10 m to 40 m: {first:.1} dB\nchange from 10 m to 160 m: {second:.1} dB\n"
    ))
}

fn main() -> ExitCode {
    match report() {
        Ok(text) if std::io::stdout().write_all(text.as_bytes()).is_ok() => ExitCode::SUCCESS,
        _ => ExitCode::FAILURE,
    }
}
```

Output:

```text
change from 10 m to 40 m: 12.0 dB
change from 10 m to 160 m: 24.1 dB
```

## What does a noise wall do for a house?

A fan (100 dB re 1 pW, directivity factor 1) is 60 m from a house. A wall 20 m from the fan has its top 4 m high. The fan is at height 1 m and the window at 1.5 m. Distances are in metres and the wavelength is 0.68 m (500 Hz). `barrier_path_difference` gives how much longer the path over the wall is. `barrier_attenuation` turns it into dB. The coefficients 20 and 1 and the meteorological factor 1 are inputs that you take from the method you follow.

Run it with `cargo run --example daily_wall`.

<!-- example: daily_wall -->
```rust
use std::io::Write;
use std::process::ExitCode;

use ricemath_outdoor_sound::{
    Error, barrier_attenuation, barrier_path_difference, point_source_level,
};

fn report() -> Result<String, Error> {
    let distance = 60.0_f64.hypot(0.5);
    let open = point_source_level(100.0_f64, 1.0, distance)?;
    let path = barrier_path_difference([0.0, 1.0], [20.0, 4.0], [60.0, 1.5])?;
    let cut = barrier_attenuation(path, 0.68, 20.0, 1.0, 1.0)?;
    let behind = open - cut;
    Ok(format!(
        "level with no wall: {open:.1} dB\npath difference: {path:.2} m\nwall attenuation: {cut:.1} dB\nlevel behind the wall: {behind:.1} dB\n"
    ))
}

fn main() -> ExitCode {
    match report() {
        Ok(text) if std::io::stdout().write_all(text.as_bytes()).is_ok() => ExitCode::SUCCESS,
        _ => ExitCode::FAILURE,
    }
}
```

Output:

```text
level with no wall: 53.4 dB
path difference: 0.30 m
wall attenuation: 10.7 dB
level behind the wall: 42.7 dB
```

---
**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes this library.

Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).

<!-- user-page -->
