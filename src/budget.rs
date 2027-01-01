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
/// # References
/// <!-- bibliography:begin -->
/// - Bundesrepublik Deutschland 2014, Sechzehnte Verordnung zur Durchfuehrung des Bundes-Immissionsschutzgesetzes (16. `BImSchV`), Anlage 2 (Schall 03), section 6, Gl. 10 and 29: formula, read directly.
/// - Method: `docs/methods/budget.md#receiver_level`.
/// <!-- bibliography:end -->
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

/// Withdrawn: the only free source has an unclear copyright status; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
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
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::budget::meteorological_correction;
/// let r = meteorological_correction(1.0_f64, 1.0_f64, 1.0_f64, 1.0_f64);
/// assert!(r.is_err());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named.
/// <!-- bibliography:end -->
pub fn meteorological_correction<T: Float>(
    c0: T,
    source_height: T,
    receiver_height: T,
    distance: T,
) -> Result<T, Error> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (c0, source_height, receiver_height, distance);
    Err(Error::NoValue {
        reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md",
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
/// # References
/// <!-- bibliography:begin -->
/// - European Commission 2015, Commission Directive (EU) 2015/996 establishing common noise assessment methods, eq. 2.1.1: formula, read directly.
/// - Method: `docs/methods/budget.md#a_weighted_level`.
/// <!-- bibliography:end -->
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
/// # References
/// <!-- bibliography:begin -->
/// - Bundesrepublik Deutschland 2014, Sechzehnte Verordnung zur Durchfuehrung des Bundes-Immissionsschutzgesetzes (16. `BImSchV`), Anlage 2 (Schall 03), section 6, Gl. 14: formula, read directly.
/// - Method: `docs/methods/budget.md#ground_attenuation_alternative`.
/// <!-- bibliography:end -->
pub fn ground_attenuation_alternative<T: Float>(mean_height: T, distance: T) -> Result<T, Error> {
    check_non_negative("mean_height", mean_height)?;
    check_positive("distance", distance)?;
    let g = T::from_f64(4.8)
        - ((T::TWO * mean_height) / distance) * (T::from_f64(17.0) + T::from_f64(300.0) / distance);
    value(if g > T::ZERO { g } else { T::ZERO })
}

use crate::uncertain::{
    Measured, NON_NEGATIVE, POSITIVE, Propagated, Unavailable, Uncertain, UncertainError, corner,
    run,
};

/// Withdrawn: the only free source has an unclear copyright status; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the meteorological correction and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`meteorological_correction`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`meteorological_correction_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::budget::meteorological_correction_propagate;
/// let r = meteorological_correction_propagate(&[1.0_f64; 4], &[0.0; 4], None);
/// assert!(r.is_err());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named.
/// <!-- bibliography:end -->
pub fn meteorological_correction_propagate<T: Float + Copy>(
    values: &[T; 4],
    std_devs: &[T; 4],
    correlation: Option<&[[T; 4]; 4]>,
) -> Result<Propagated<T, 4>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (values, std_devs, correlation);
    Err(UncertainError::Plain(Error::NoValue {
        reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md",
    }))
}

/// Withdrawn: the only free source has an unclear copyright status; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the meteorological correction for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`meteorological_correction`].
///
/// # How it fits
/// [`meteorological_correction`] is the plain call. [`meteorological_correction_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::{budget::meteorological_correction_u, uncertain::Measured};
/// let r = meteorological_correction_u(Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap());
/// assert!(r.is_err());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named.
/// <!-- bibliography:end -->
pub fn meteorological_correction_u<T: Float + Copy>(
    c0: Measured<T>,
    source_height: Measured<T>,
    receiver_height: Measured<T>,
    distance: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (c0, source_height, receiver_height, distance);
    Err(UncertainError::Plain(Error::NoValue {
        reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md",
    }))
}

/// Finds the alternative ground attenuation and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`ground_attenuation_alternative`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`ground_attenuation_alternative_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::budget::ground_attenuation_alternative_propagate;
/// let p = ground_attenuation_alternative_propagate(&[1.5, 100.0], &[0.1, 1.0], None).unwrap();
/// assert_eq!(p.gradient.len(), 2);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `ground_attenuation_alternative`.
/// <!-- bibliography:end -->
pub fn ground_attenuation_alternative_propagate<T: Float + Copy>(
    values: &[T; 2],
    std_devs: &[T; 2],
    correlation: Option<&[[T; 2]; 2]>,
) -> Result<Propagated<T, 2>, UncertainError> {
    run(
        ["mean_height", "distance"],
        [NON_NEGATIVE, POSITIVE],
        values,
        std_devs,
        correlation,
        || ground_attenuation_alternative(values[0], values[1]),
        |v, ctx| {
            let [h, d] = *v;
            let g = 4.8 - ((2.0 * h) / d) * (17.0 + 300.0 / d);
            let gr = [
                -(2.0 / d) * (17.0 + 300.0 / d),
                34.0 * h / (d * d) + 1200.0 * h / (d * d * d),
            ];
            corner(ctx, [[0.0; 2], gr], usize::from(g > 0.0), g, &gr, 0.0)
        },
    )
}

/// Finds the alternative ground attenuation for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`ground_attenuation_alternative`].
///
/// # How it fits
/// [`ground_attenuation_alternative`] is the plain call. [`ground_attenuation_alternative_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`ground_attenuation_alternative_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{budget::{ground_attenuation_alternative, ground_attenuation_alternative_u}, uncertain::Measured};
/// let r = ground_attenuation_alternative_u(Measured::new(1.5_f64, 0.1).unwrap(), Measured::new(100.0, 1.0).unwrap()).unwrap();
/// let plain = ground_attenuation_alternative(1.5_f64, 100.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `ground_attenuation_alternative`.
/// <!-- bibliography:end -->
pub fn ground_attenuation_alternative_u<T: Float + Copy>(
    mean_height: Measured<T>,
    distance: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    ground_attenuation_alternative_propagate(
        &[mean_height.value(), distance.value()],
        &[mean_height.std_dev(), distance.std_dev()],
        None,
    )
    .map(|p| p.output)
}

/// Finds the level at the receiver for measured inputs. Use it when the source level, the directivity correction and each loss have a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`receiver_level`]. The result is a sum with slope 1 or -1 for each input, so for independent inputs the standard deviation is the root of the sum of the squares of the standard deviations.
///
/// # How it fits
/// [`receiver_level`] is the plain call. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError::Plain`] for an error of the plain call. [`UncertainError::Unavailable`] when the standard deviation is not finite.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{budget::{receiver_level, receiver_level_u}, uncertain::Measured};
/// let a = [Measured::new(20.0_f64, 1.0).unwrap(), Measured::new(5.0, 2.0).unwrap()];
/// let r = receiver_level_u(Measured::new(100.0_f64, 0.5).unwrap(), Measured::exact(3.0), &a).unwrap();
/// assert_eq!(r.value.to_bits(), receiver_level(100.0_f64, 3.0, &[20.0, 5.0]).unwrap().to_bits());
/// assert!((r.std_dev - 5.25_f64.sqrt()).abs() < 1e-12);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `receiver_level`.
/// <!-- bibliography:end -->
pub fn receiver_level_u<T: Float + Copy>(
    sound_power_level: Measured<T>,
    directivity_correction: Measured<T>,
    attenuations: &[Measured<T>],
) -> Result<Uncertain<T>, UncertainError> {
    let mut plain = [T::ZERO; 64];
    let Some(buffer) = plain.get_mut(..attenuations.len()) else {
        return Err(UncertainError::Unavailable(Unavailable {
            reason: "more than 64 attenuations",
        }));
    };
    for (slot, a) in buffer.iter_mut().zip(attenuations) {
        *slot = a.value();
    }
    let value = receiver_level(
        sound_power_level.value(),
        directivity_correction.value(),
        buffer,
    )?;
    let mut sd = libm::hypot(
        sound_power_level.std_dev().to_f64(),
        directivity_correction.std_dev().to_f64(),
    );
    for a in attenuations {
        sd = libm::hypot(sd, a.std_dev().to_f64());
    }
    if !sd.is_finite() {
        return Err(UncertainError::Unavailable(Unavailable {
            reason: "the std_dev is not finite",
        }));
    }
    Ok(Uncertain {
        value,
        std_dev: T::from_f64(sd),
        warning: None,
    })
}

/// Combines measured band levels and A corrections with independent uncertainties. Use it when each band level or correction has a standard deviation.
///
/// The caller provides `work` with at least twice as many elements as `band_levels`.
/// It is overwritten with nominal inputs so that [`a_weighted_level`] supplies the value
/// bit for bit, without allocation or a limit on the number of bands.
/// For corrected energies `E_j`, both input slopes are `E_j / sum(E)`.
///
/// Precision: slopes and standard deviations are calculated in `f64`, with one final
/// rounding for `f32`. The first-order rule assumes independent inputs.
///
/// # How it fits
/// [`a_weighted_level`] is the plain call. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError::Plain`] for invalid nominal inputs or a non-finite plain result.
/// [`UncertainError::Unavailable`] for short work space or a non-finite standard deviation.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{budget::a_weighted_level_u, uncertain::Measured};
/// let bands = [Measured::new(60.0_f64, 3.0).unwrap()];
/// let corrections = [Measured::new(-3.0, 4.0).unwrap()];
/// let r = a_weighted_level_u(&bands, &corrections, &mut [0.0; 2]).unwrap();
/// assert_eq!(r.value.to_bits(), 57.0_f64.to_bits());
/// assert!((r.std_dev - 5.0).abs() < 1e-12);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `a_weighted_level`.
/// <!-- bibliography:end -->
pub fn a_weighted_level_u<T: Float + Copy>(
    band_levels: &[Measured<T>],
    a_corrections: &[Measured<T>],
    work: &mut [T],
) -> Result<Uncertain<T>, UncertainError> {
    if band_levels.is_empty() {
        return Err(invalid("band_levels", "must not be empty").into());
    }
    for band in band_levels {
        check_finite("band_levels", band.value())?;
    }
    if a_corrections.len() != band_levels.len() {
        return Err(invalid("a_corrections", "must match the number of band levels").into());
    }
    for correction in a_corrections {
        check_finite("a_corrections", correction.value())?;
    }
    let no_work = || {
        UncertainError::Unavailable(Unavailable {
            reason: "work must hold two values per band",
        })
    };
    let count = band_levels.len();
    let used = count.checked_mul(2).ok_or_else(no_work)?;
    let work = work.get_mut(..used).ok_or_else(no_work)?;
    let (levels, corrections) = work.split_at_mut(count);
    for (slot, band) in levels.iter_mut().zip(band_levels) {
        *slot = band.value();
    }
    for (slot, correction) in corrections.iter_mut().zip(a_corrections) {
        *slot = correction.value();
    }
    let value = a_weighted_level(levels, corrections)?;
    // Normalize energies in f64, including when the nominal inputs are f32.
    let maximum = band_levels
        .iter()
        .zip(a_corrections)
        .fold(f64::NEG_INFINITY, |m, (l, a)| {
            m.max(l.value().to_f64() + a.value().to_f64())
        });
    let energy = |l: &Measured<T>, a: &Measured<T>| {
        libm::pow(
            10.0,
            (l.value().to_f64() + a.value().to_f64() - maximum) / 10.0,
        )
    };
    let total = band_levels
        .iter()
        .zip(a_corrections)
        .fold(0.0, |sum, (l, a)| sum + energy(l, a));
    let mut sd = 0.0;
    for (band, correction) in band_levels.iter().zip(a_corrections) {
        let weight = energy(band, correction) / total;
        sd = libm::hypot(sd, weight * band.std_dev().to_f64());
        sd = libm::hypot(sd, weight * correction.std_dev().to_f64());
    }
    let std_dev = T::from_f64(sd);
    if !std_dev.is_finite() {
        return Err(UncertainError::Unavailable(Unavailable {
            reason: "the std_dev is not finite",
        }));
    }
    Ok(Uncertain {
        value,
        std_dev,
        warning: None,
    })
}

#[rustfmt::skip]
#[path = "generated/budget.rs"]
mod forms;
pub use forms::*;
