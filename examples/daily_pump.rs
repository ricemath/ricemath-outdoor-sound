//! Example 1 of `docs/pages/examples.md`: the level of a pump at two houses.
//!
//! A pump has a sound power level of 95 dB (re 1 pW) and stands on hard ground, so it radiates
//! into a half space (directivity factor 2). The houses are 50 m and 100 m away.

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
