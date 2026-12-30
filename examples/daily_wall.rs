//! Example 3 of `docs/pages/examples.md`: a noise wall between a fan and a house.
//!
//! Section view, `[x, y]` in metres with `y` up. The fan is at `[0, 1]`, the top of the wall at
//! `[20, 4]` and the house window at `[60, 1.5]`. The fan has a sound power level of 100 dB
//! (re 1 pW) and a directivity factor of 1. The wavelength is 0.68 m (500 Hz in air). The
//! coefficients 20 and 1 and the meteorological factor 1 are caller inputs for the method in use.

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
