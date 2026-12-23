//! Geometric spreading: the level of a point source with a directivity factor, the
//! divergence between two distances, and the level of an incoherent line source (infinite, and
//! a finite segment).
//!
//! Implemented by row `GEOMETRIC-SPREADING`; validated by `tests/spreading.rs`
//! and specified in `spec/spreading.yaml`.
//!
//! Public signatures (the spec file holds the formula, the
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

use crate::error::{check_finite, check_positive, invalid, value};
use crate::{Error, Float};

/// Finds the sound level at a distance from a small source. Use it when the source can be treated as a point.
/// The point source pressure level `Lw + 10 log10(Q / (4 pi)) - 20 log10(r)`.
///
/// Levels are in dB (power re 1 pW, pressure re 20 micropascal), distance in metres,
/// and the directivity factor is dimensionless. Air impedance is 400 rayl.
/// The power level must be finite; directivity and distance must be finite and positive.
///
/// # How it fits
/// Compare distances with [`crate::divergence_between`]; use [`crate::line_source_level`] for a long line instead.
/// Read about [Inverse-square law](https://en.wikipedia.org/wiki/Inverse-square_law).
///
/// # Errors
/// Returns [`Error::InvalidInput`] for an invalid argument, checked in argument order,
/// or [`Error::NoValue`] if the computed result is not finite.
///
/// # Example
/// ```
/// use ricemath_outdoor_sound::spreading::point_source_level;
/// let level = point_source_level(90.0_f64, 1.0, 1.0)?;
/// assert!((level - 79.0).abs() < 0.01);
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
pub fn point_source_level<T: Float>(
    sound_power_level: T,
    directivity_factor: T,
    distance: T,
) -> Result<T, Error> {
    check_finite("sound_power_level", sound_power_level)?;
    check_positive("directivity_factor", directivity_factor)?;
    check_positive("distance", distance)?;
    let four_pi = T::PI * T::from_f64(4.0);
    value(
        (sound_power_level + T::TEN * (directivity_factor / four_pi).log10())
            - T::from_f64(20.0) * distance.log10(),
    )
}

/// Finds the level drop caused by moving farther from a point source. Use it to transfer a known level between distances.
/// The geometric divergence `20 log10(distance / reference_distance)` in dB.
///
/// Both distances are in metres and must be finite and positive. Logarithms of the
/// separate distances avoid overflow or underflow of their ratio.
///
/// # How it fits
/// Describes the distance change in [`crate::point_source_level`].
/// Read about [Inverse-square law](https://en.wikipedia.org/wiki/Inverse-square_law).
///
/// # Errors
/// Returns [`Error::InvalidInput`] for an invalid distance, checked in argument order,
/// or [`Error::NoValue`] if the computed result is not finite.
///
/// # Example
/// ```
/// use ricemath_outdoor_sound::spreading::divergence_between;
/// let loss = divergence_between(1.0_f64, 10.0)?;
/// assert!((loss - 20.0).abs() < 1e-12);
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
pub fn divergence_between<T: Float>(reference_distance: T, distance: T) -> Result<T, Error> {
    check_positive("reference_distance", reference_distance)?;
    check_positive("distance", distance)?;
    let ratio = distance / reference_distance;
    let logarithm = if ratio.is_finite() && ratio >= T::MIN_POSITIVE {
        ratio.log10()
    } else {
        distance.log10() - reference_distance.log10()
    };
    value(T::from_f64(20.0) * logarithm)
}

/// Finds the sound level beside an endless line of independent sources. Use it when the ends of a source line can be ignored.
/// The incoherent infinite line pressure level `Lw' - 10 log10(4 d)`.
///
/// The power level is in dB re 1 pW per metre, the result in dB re 20 micropascal,
/// and the perpendicular distance in metres. Air impedance is 400 rayl.
/// The power level must be finite and the distance finite and positive.
///
/// # How it fits
/// Use [`crate::finite_line_source_level`] when the ends matter.
/// Read about [Line source](https://en.wikipedia.org/wiki/Line_source).
///
/// # Errors
/// Returns [`Error::InvalidInput`] for an invalid argument, checked in argument order,
/// or [`Error::NoValue`] if the computed result is not finite.
///
/// # Example
/// ```
/// use ricemath_outdoor_sound::spreading::line_source_level;
/// let level = line_source_level(90.0_f64, 0.25)?;
/// assert!((level - 90.0).abs() < 1e-12);
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
pub fn line_source_level<T: Float>(sound_power_level: T, distance: T) -> Result<T, Error> {
    check_finite("sound_power_level", sound_power_level)?;
    check_positive("distance", distance)?;
    let log10_four = T::from_f64(2.0 * core::f64::consts::LOG10_2);
    value(sound_power_level - T::TEN * (distance.log10() + log10_four))
}

/// Finds the sound level beside a finite straight source line. Use it when the ends of the line affect the level.
/// The incoherent segment pressure level `Lw' + 10 log10(dth / (4 pi d))`.
///
/// Here `dth = atan(end / d) - atan(start / d)`, evaluated using a stable `atan2`
/// form. Positions along the line are measured from the perpendicular foot.
/// The power level is in dB re 1 pW per metre, the result in dB re 20 micropascal,
/// and all distances in metres. Air impedance is 400 rayl.
/// The power level and endpoints must be finite, the perpendicular distance finite
/// and positive, and `end` greater than `start`.
///
/// # How it fits
/// Approaches [`crate::line_source_level`] as the segment extends in both directions.
/// Read about [Line source](https://en.wikipedia.org/wiki/Line_source).
///
/// # Errors
/// Returns [`Error::InvalidInput`] for an invalid argument, checked in argument order
/// (including `end` for reversed or equal endpoints), or [`Error::NoValue`] if the
/// computed result is not finite.
///
/// # Example
/// ```
/// use ricemath_outdoor_sound::spreading::finite_line_source_level;
/// let level = finite_line_source_level(90.0_f64, 1.0, -1.0, 1.0)?;
/// assert!((level - 80.97).abs() < 0.01);
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
pub fn finite_line_source_level<T: Float>(
    sound_power_level: T,
    distance: T,
    start: T,
    end: T,
) -> Result<T, Error> {
    check_finite("sound_power_level", sound_power_level)?;
    check_positive("distance", distance)?;
    check_finite("start", start)?;
    check_finite("end", end)?;
    if end <= start {
        return Err(invalid("end", "must be greater than start"));
    }
    let four_pi = T::PI * T::from_f64(4.0);
    let angle = (end - start).atan2(distance + start * (end / distance));
    value((sound_power_level + T::TEN * (angle / four_pi).log10()) - T::TEN * distance.log10())
}
