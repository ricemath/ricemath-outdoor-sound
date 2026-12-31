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
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/spreading.md#point_source_level`.
/// <!-- bibliography:end -->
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
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/spreading.md#divergence_between`.
/// <!-- bibliography:end -->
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
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/spreading.md#line_source_level`.
/// <!-- bibliography:end -->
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
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/spreading.md#finite_line_source_level`.
/// <!-- bibliography:end -->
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

use crate::uncertain::{
    FREE, Measured, POSITIVE, Propagated, Uncertain, UncertainError, near_edge, run,
};

/// Finds the result of [`point_source_level`] and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`point_source_level`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`point_source_level_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::spreading::point_source_level_propagate;
/// let p = point_source_level_propagate(&[100.0, 2.0, 50.0], &[1.0, 0.1, 0.5], None).unwrap();
/// assert_eq!(p.gradient.len(), 3);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `point_source_level`.
/// <!-- bibliography:end -->
pub fn point_source_level_propagate<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    point_source_level_core(values, std_devs, correlation, true)
}

fn point_source_level_core<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
    strict: bool,
) -> Result<Propagated<T, 3>, UncertainError> {
    run(
        ["sound_power_level", "directivity_factor", "distance"],
        [FREE, POSITIVE, POSITIVE],
        values,
        std_devs,
        correlation,
        || point_source_level(values[0], values[1], values[2]),
        |v, ctx| {
            let _ = (strict, ctx);
            let [_, q, d] = *v;
            let k = 10.0 / core::f64::consts::LN_10;
            Ok(([1.0, k / q, -2.0 * k / d], None))
        },
    )
}

/// Finds the result of [`point_source_level`] for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`point_source_level`]. An exact input (standard deviation 0) never makes the result unavailable.
///
/// # How it fits
/// [`point_source_level`] is the plain call. [`point_source_level_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`point_source_level_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{spreading::{point_source_level, point_source_level_u}, uncertain::Measured};
/// let r = point_source_level_u(Measured::new(100.0_f64, 1.0).unwrap(), Measured::new(2.0, 0.1).unwrap(), Measured::new(50.0, 0.5).unwrap()).unwrap();
/// let plain = point_source_level(100.0_f64, 2.0, 50.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `point_source_level`.
/// <!-- bibliography:end -->
pub fn point_source_level_u<T: Float + Copy>(
    sound_power_level: Measured<T>,
    directivity_factor: Measured<T>,
    distance: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    point_source_level_core(
        &[
            sound_power_level.value(),
            directivity_factor.value(),
            distance.value(),
        ],
        &[
            sound_power_level.std_dev(),
            directivity_factor.std_dev(),
            distance.std_dev(),
        ],
        None,
        false,
    )
    .map(|p| p.output)
}

/// Finds the result of [`divergence_between`] and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`divergence_between`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`divergence_between_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::spreading::divergence_between_propagate;
/// let p = divergence_between_propagate(&[10.0, 100.0], &[0.1, 1.0], None).unwrap();
/// assert_eq!(p.gradient.len(), 2);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `divergence_between`.
/// <!-- bibliography:end -->
pub fn divergence_between_propagate<T: Float + Copy>(
    values: &[T; 2],
    std_devs: &[T; 2],
    correlation: Option<&[[T; 2]; 2]>,
) -> Result<Propagated<T, 2>, UncertainError> {
    divergence_between_core(values, std_devs, correlation, true)
}

fn divergence_between_core<T: Float + Copy>(
    values: &[T; 2],
    std_devs: &[T; 2],
    correlation: Option<&[[T; 2]; 2]>,
    strict: bool,
) -> Result<Propagated<T, 2>, UncertainError> {
    run(
        ["reference_distance", "distance"],
        [POSITIVE, POSITIVE],
        values,
        std_devs,
        correlation,
        || divergence_between(values[0], values[1]),
        |v, ctx| {
            let _ = (strict, ctx);
            let [r, d] = *v;
            let k = 20.0 / core::f64::consts::LN_10;
            Ok(([-k / r, k / d], None))
        },
    )
}

/// Finds the result of [`divergence_between`] for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`divergence_between`]. An exact input (standard deviation 0) never makes the result unavailable.
///
/// # How it fits
/// [`divergence_between`] is the plain call. [`divergence_between_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`divergence_between_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{spreading::{divergence_between, divergence_between_u}, uncertain::Measured};
/// let r = divergence_between_u(Measured::new(10.0_f64, 0.1).unwrap(), Measured::new(100.0, 1.0).unwrap()).unwrap();
/// let plain = divergence_between(10.0_f64, 100.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `divergence_between`.
/// <!-- bibliography:end -->
pub fn divergence_between_u<T: Float + Copy>(
    reference_distance: Measured<T>,
    distance: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    divergence_between_core(
        &[reference_distance.value(), distance.value()],
        &[reference_distance.std_dev(), distance.std_dev()],
        None,
        false,
    )
    .map(|p| p.output)
}

/// Finds the result of [`line_source_level`] and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`line_source_level`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`line_source_level_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::spreading::line_source_level_propagate;
/// let p = line_source_level_propagate(&[100.0, 50.0], &[1.0, 0.5], None).unwrap();
/// assert_eq!(p.gradient.len(), 2);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `line_source_level`.
/// <!-- bibliography:end -->
pub fn line_source_level_propagate<T: Float + Copy>(
    values: &[T; 2],
    std_devs: &[T; 2],
    correlation: Option<&[[T; 2]; 2]>,
) -> Result<Propagated<T, 2>, UncertainError> {
    line_source_level_core(values, std_devs, correlation, true)
}

fn line_source_level_core<T: Float + Copy>(
    values: &[T; 2],
    std_devs: &[T; 2],
    correlation: Option<&[[T; 2]; 2]>,
    strict: bool,
) -> Result<Propagated<T, 2>, UncertainError> {
    run(
        ["sound_power_level", "distance"],
        [FREE, POSITIVE],
        values,
        std_devs,
        correlation,
        || line_source_level(values[0], values[1]),
        |v, ctx| {
            let _ = (strict, ctx);
            let d = v[1];
            Ok(([1.0, -10.0 / (core::f64::consts::LN_10 * d)], None))
        },
    )
}

/// Finds the result of [`line_source_level`] for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`line_source_level`]. An exact input (standard deviation 0) never makes the result unavailable.
///
/// # How it fits
/// [`line_source_level`] is the plain call. [`line_source_level_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`line_source_level_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{spreading::{line_source_level, line_source_level_u}, uncertain::Measured};
/// let r = line_source_level_u(Measured::new(100.0_f64, 1.0).unwrap(), Measured::new(50.0, 0.5).unwrap()).unwrap();
/// let plain = line_source_level(100.0_f64, 50.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `line_source_level`.
/// <!-- bibliography:end -->
pub fn line_source_level_u<T: Float + Copy>(
    sound_power_level: Measured<T>,
    distance: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    line_source_level_core(
        &[sound_power_level.value(), distance.value()],
        &[sound_power_level.std_dev(), distance.std_dev()],
        None,
        false,
    )
    .map(|p| p.output)
}

/// Finds the result of [`finite_line_source_level`] and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`finite_line_source_level`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`finite_line_source_level_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::spreading::finite_line_source_level_propagate;
/// let p = finite_line_source_level_propagate(&[100.0, 50.0, -20.0, 30.0], &[1.0, 0.5, 0.1, 0.1], None).unwrap();
/// assert_eq!(p.gradient.len(), 4);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `finite_line_source_level`.
/// <!-- bibliography:end -->
pub fn finite_line_source_level_propagate<T: Float + Copy>(
    values: &[T; 4],
    std_devs: &[T; 4],
    correlation: Option<&[[T; 4]; 4]>,
) -> Result<Propagated<T, 4>, UncertainError> {
    finite_line_source_level_core(values, std_devs, correlation, true)
}

fn finite_line_source_level_core<T: Float + Copy>(
    values: &[T; 4],
    std_devs: &[T; 4],
    correlation: Option<&[[T; 4]; 4]>,
    strict: bool,
) -> Result<Propagated<T, 4>, UncertainError> {
    run(
        ["sound_power_level", "distance", "start", "end"],
        [FREE, POSITIVE, FREE, FREE],
        values,
        std_devs,
        correlation,
        || finite_line_source_level(values[0], values[1], values[2], values[3]),
        |v, ctx| {
            let _ = strict;
            let [_, d, a, b] = *v;
            let k = 10.0 / core::f64::consts::LN_10;
            let y = b - a;
            let x = d + a * (b / d);
            let angle = libm::atan2(y, x);
            let n2 = x * x + y * y;
            // dangle = (x dy - y dx) / (x^2 + y^2) with y = end - start, x = d + start end / d.
            let dangle = |dy: f64, dx: f64| (x * dy - y * dx) / n2;
            let g_d = dangle(0.0, 1.0 - a * b / (d * d)) * k / angle - k / d;
            let g_a = dangle(-1.0, b / d) * k / angle;
            let g_b = dangle(1.0, a / d) * k / angle;
            let seam = near_edge(ctx, y, &[0.0, 0.0, -1.0, 1.0]);
            Ok(([1.0, g_d, g_a, g_b], seam))
        },
    )
}

/// Finds the result of [`finite_line_source_level`] for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`finite_line_source_level`]. An exact input (standard deviation 0) never makes the result unavailable.
///
/// # How it fits
/// [`finite_line_source_level`] is the plain call. [`finite_line_source_level_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`finite_line_source_level_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{spreading::{finite_line_source_level, finite_line_source_level_u}, uncertain::Measured};
/// let r = finite_line_source_level_u(Measured::new(100.0_f64, 1.0).unwrap(), Measured::new(50.0, 0.5).unwrap(), Measured::new(-20.0, 0.1).unwrap(), Measured::new(30.0, 0.1).unwrap()).unwrap();
/// let plain = finite_line_source_level(100.0_f64, 50.0, -20.0, 30.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `finite_line_source_level`.
/// <!-- bibliography:end -->
pub fn finite_line_source_level_u<T: Float + Copy>(
    sound_power_level: Measured<T>,
    distance: Measured<T>,
    start: Measured<T>,
    end: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    finite_line_source_level_core(
        &[
            sound_power_level.value(),
            distance.value(),
            start.value(),
            end.value(),
        ],
        &[
            sound_power_level.std_dev(),
            distance.std_dev(),
            start.std_dev(),
            end.std_dev(),
        ],
        None,
        false,
    )
    .map(|p| p.output)
}

#[rustfmt::skip]
#[path = "generated/spreading.rs"]
mod forms;
pub use forms::*;
