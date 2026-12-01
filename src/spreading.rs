//! Geometric spreading: the level of a point source with a directivity factor, the
//! divergence between two distances, and the level of an incoherent line source (infinite, and
//! a finite segment).
//!
//! Status: planned. Row `GEOMETRIC-SPREADING` writes this module and its test file
//! `tests/spreading.rs`, and sets `status: implemented` in `spec/spreading.yaml`. Nothing else
//! is in this file yet.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn point_source_level<T: Float>(sound_power_level: T, directivity_factor: T, distance: T) -> Result<T, Error>
//! pub fn divergence_between<T: Float>(reference_distance: T, distance: T) -> Result<T, Error>
//! pub fn line_source_level<T: Float>(sound_power_level: T, distance: T) -> Result<T, Error>
//! pub fn finite_line_source_level<T: Float>(sound_power_level: T, distance: T, start: T, end: T) -> Result<T, Error>
//! ```
//!
//! Units and model: levels in decibels; the sound power level is re 1 pW (for a line: per
//! metre of line), the sound pressure level re 20 micropascal, distances in metres; the
//! characteristic impedance of air is taken as 400 rayl, so that the reference terms cancel.
//! A line source is a line of incoherent point sources: the mean-square pressures add. At the
//! perpendicular distance `d` from the line, a segment from `start` to `end` (positions along
//! the line, measured from the foot of the perpendicular) subtends the angle
//! `dth = atan(end / d) - atan(start / d)`, and `p^2 / p0^2 = 10^(Lw' / 10) dth / (4 pi d)`;
//! the infinite line has `dth = pi`, so `Lp = Lw' - 10 log10(4 d)`.
//!
//! Inputs, checked first in the order of the arguments (helpers of `crate::error`): a sound
//! power level finite (`check_finite`), else `Error::InvalidInput` `"sound_power_level"`;
//! `directivity_factor`, `reference_distance` and `distance` finite and greater than 0
//! (`check_positive`); `start` finite; `end` finite and greater than `start`, else
//! `Error::InvalidInput` `"end"`. A result that is not finite gives `Error::NoValue`
//! (`crate::error::value`).
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`). `four_pi = T::PI * 4`:
//!
//! ```text
//! point_source_level:   (lw + 10 log10(q / four_pi)) - 20 log10(r)
//! divergence_between:   ratio = distance / reference_distance;
//!                       if ratio is finite and ratio >= T::MIN_POSITIVE: 20 log10(ratio)
//!                       else 20 (log10(distance) - log10(reference_distance))
//! line_source_level:    lw - 10 (log10(d) + LOG10_4),   LOG10_4 = T::from_f64(log10(4))
//! finite_line_source_level:
//!     dth = atan2(end - start, d + start (end / d))
//!     (lw + 10 log10(dth / four_pi)) - 10 log10(d)
//! ```
//!
//! The textbook forms fail the fixture bounds: `r * r` overflows in `f32` at `r = 1e20`, and
//! `atan(end / d) - atan(start / d)` cancels for a short segment far along the line
//! (`d = 1`, `start = 1e6`, `end = 1e6 + 10`).
