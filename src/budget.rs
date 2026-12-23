//! The combination equations of the ISO 9613-2 method: the level at the receiver from the
//! sound power level and the attenuation terms, the meteorological correction, the
//! A-weighted level from band levels, and the alternative ground attenuation. Every value of
//! a table of the standard is a caller input.
//!
//! Row: `ISO-9613-2-COMBINATION-EQUATIONS`. Spec: `spec/budget.yaml`.
//! Replay and property tests: `tests/budget.rs`.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn receiver_level<T: Float>(sound_power_level: T, directivity_correction: T, attenuations: &[T]) -> Result<T, Error>
//! pub fn meteorological_correction<T: Float>(c0: T, source_height: T, receiver_height: T, distance: T) -> Result<T, Error>
//! pub fn a_weighted_level<T: Float>(band_levels: &[T], a_corrections: &[T]) -> Result<T, Error>
//! pub fn ground_attenuation_alternative<T: Float>(mean_height: T, distance: T) -> Result<T, Error>
//! ```
//!
//! Levels and attenuations in decibels, heights and distances in metres:
//!
//! ```text
//! L    = Lw + Dc - (A1 + A2 + ...)                      (the caller lists the terms)
//! Cmet = 0 for dp <= 10 (hs + hr), else C0 (1 - 10 (hs + hr) / dp)
//! LA   = 10 log10(sum of 10^((L_j + A_j) / 10))         (A_j: the caller's band corrections)
//! Agr  = 4.8 - (2 hm / d) (17 + 300 / d), and 0 where this is negative
//! ```
//!
//! `C0` and the A corrections of the bands are values that the caller takes from the standards;
//! the crate holds no table. The equations of ISO 9613-2 were not read in the seed session
//! (`read: none` in the spec); the owner decides on their check against the standard.
//!
//! Inputs, checked first in the order of the arguments: levels and corrections finite
//! (`crate::error::check_finite`), else `Error::InvalidInput` with the name of the argument
//! (`"attenuations"` for any value of the slice; an empty slice is valid); `c0`,
//! `source_height`, `receiver_height` and `mean_height` finite and at least 0
//! (`check_non_negative`); `distance` finite and greater than 0 (`check_positive`);
//! `band_levels` not empty with finite values, else `"band_levels"`; `a_corrections` with
//! finite values and the same length as `band_levels`, else `"a_corrections"`. A result that
//! is not finite gives `Error::NoValue`.
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! receiver_level:   s = 0;  for each a in slice order: s = s + a;   (lw + dc) - s
//! meteorological_correction:  m = 10 (hs + hr);  dp <= m: 0;  else c0 (1 - m / dp)
//! a_weighted_level: v_j = L_j + A_j;  m = largest v_j;
//!                   s = 0;  for each j in order: s = s + exp10((v_j - m) / 10);  m + 10 log10(s)
//! ground_attenuation_alternative:  g = 4.8 - ((2 hm) / d) (17 + 300 / d);  g > 0: g;  else 0
//! ```
//!
//! The textbook energy sum overflows for the fixture levels of 3500 dB (f64) and 380 dB (f32).

use crate::error::{Error, check_finite, check_non_negative, check_positive, invalid, value};
use crate::float::Float;

/// Combines source power, directivity and sound losses into the level at a listener. Use it after calculating each loss for the path.
/// Receiver level `Lw + Dc - sum(A)` in dB, from sound power level, directivity correction,
/// and attenuation terms in dB. All inputs must be finite; the attenuation slice may be empty.
///
/// # How it fits
/// Accepts losses such as those from [`crate::barrier_attenuation`] and [`crate::ground_attenuation_alternative`].
/// Read about [Sound pressure](https://en.wikipedia.org/wiki/Sound_pressure).
///
/// # Errors
///
/// [`Error::InvalidInput`] names the first argument with a non-finite value.
/// [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::budget::receiver_level;
/// let l = receiver_level(100.0_f64, 3.0, &[20.0, 5.0]).unwrap();
/// assert!((l - 78.0).abs() < 1e-12);
/// ```
pub fn receiver_level<T: Float>(
    sound_power_level: T,
    directivity_correction: T,
    attenuations: &[T],
) -> Result<T, Error> {
    check_finite("sound_power_level", sound_power_level)?;
    check_finite("directivity_correction", directivity_correction)?;
    for &a in attenuations {
        check_finite("attenuations", a)?;
    }
    let mut sum = T::ZERO;
    for &a in attenuations {
        sum = sum + a;
    }
    value((sound_power_level + directivity_correction) - sum)
}

/// Finds the weather correction from path geometry and a caller-supplied coefficient. Use it to adjust a favourable-weather level toward a long-term estimate.
/// Meteorological correction in dB: zero for `d <= 10 (hs + hr)`, otherwise
/// `c0 (1 - 10 (hs + hr) / d)`. The caller supplies `c0` in dB; heights and distance
/// are in metres. `c0` and heights must be finite and non-negative; distance finite and positive.
///
/// # How it fits
/// Apply this correction to the favourable-weather level from [`crate::receiver_level`].
/// Read about [Sound propagation](https://en.wikipedia.org/wiki/Sound_propagation).
///
/// # Errors
///
/// [`Error::InvalidInput`] names the first argument outside its stated domain.
/// [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::budget::meteorological_correction;
/// let c = meteorological_correction(3.0_f64, 2.0, 3.0, 100.0).unwrap();
/// assert!((c - 1.5).abs() < 1e-12);
/// ```
pub fn meteorological_correction<T: Float>(
    c0: T,
    source_height: T,
    receiver_height: T,
    distance: T,
) -> Result<T, Error> {
    check_non_negative("c0", c0)?;
    check_non_negative("source_height", source_height)?;
    check_non_negative("receiver_height", receiver_height)?;
    check_positive("distance", distance)?;
    let m = T::TEN * (source_height + receiver_height);
    value(if distance <= m {
        T::ZERO
    } else {
        c0 * (T::ONE - m / distance)
    })
}

/// Combines frequency-band levels into one level weighted for human hearing. Use it when the band levels and their A corrections are known.
/// A-weighted level `10 log10(sum(10^((L_j + A_j) / 10)))` in dB.
/// Band levels and caller-supplied A corrections are finite dB values. Bands must be
/// nonempty and the slices must have equal lengths. The largest corrected level is
/// removed before summing energies to avoid overflow at high levels.
///
/// # How it fits
/// Can combine band levels computed with [`crate::receiver_level`].
/// Read about [A-weighting](https://en.wikipedia.org/wiki/A-weighting).
///
/// # Errors
///
/// [`Error::InvalidInput`] names `"band_levels"` for empty or non-finite bands, or
/// `"a_corrections"` for a length mismatch or non-finite correction, in that order.
/// [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::budget::a_weighted_level;
/// let l = a_weighted_level(&[60.0_f64], &[-3.0]).unwrap();
/// assert!((l - 57.0).abs() < 1e-12);
/// ```
pub fn a_weighted_level<T: Float>(band_levels: &[T], a_corrections: &[T]) -> Result<T, Error> {
    if band_levels.is_empty() {
        return Err(invalid("band_levels", "must not be empty"));
    }
    for &level in band_levels {
        check_finite("band_levels", level)?;
    }
    if a_corrections.len() != band_levels.len() {
        return Err(invalid(
            "a_corrections",
            "must match the number of band levels",
        ));
    }
    for &correction in a_corrections {
        check_finite("a_corrections", correction)?;
    }
    let mut m = T::NEG_INFINITY;
    for (&level, &correction) in band_levels.iter().zip(a_corrections) {
        m = m.max(level + correction);
    }
    let mut sum = T::ZERO;
    for (&level, &correction) in band_levels.iter().zip(a_corrections) {
        sum = sum + ((level + correction - m) / T::TEN).exp10();
    }
    value(m + T::TEN * sum.log10())
}

/// Estimates the ground loss from mean path height and distance. Use it when the alternative ground model applies.
/// Alternative ground attenuation `max(0, 4.8 - (2 hm / d) (17 + 300 / d))` in dB.
/// Mean height and distance are in metres. Mean height must be finite and non-negative;
/// distance must be finite and positive.
///
/// # How it fits
/// Supplies a ground loss for [`crate::receiver_level`]; [`crate::two_ray_excess_attenuation`] models reflection explicitly.
/// Read about [Acoustic attenuation](https://en.wikipedia.org/wiki/Acoustic_attenuation).
///
/// # Errors
///
/// [`Error::InvalidInput`] names the first argument outside its stated domain.
/// [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::budget::ground_attenuation_alternative;
/// let a = ground_attenuation_alternative(0.0_f64, 100.0).unwrap();
/// assert!((a - 4.8).abs() < 1e-12);
/// ```
pub fn ground_attenuation_alternative<T: Float>(mean_height: T, distance: T) -> Result<T, Error> {
    check_non_negative("mean_height", mean_height)?;
    check_positive("distance", distance)?;
    let g = T::from_f64(4.8)
        - ((T::TWO * mean_height) / distance) * (T::from_f64(17.0) + T::from_f64(300.0) / distance);
    value(if g > T::ZERO { g } else { T::ZERO })
}
