//! Example 2 of `docs/pages/examples.md`: how much quieter it is when the listener steps back.
//!
//! A listener stands 10 m from a source and moves to 40 m, then to 160 m.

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
