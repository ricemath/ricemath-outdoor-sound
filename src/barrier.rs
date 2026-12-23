//! Screening by a thin barrier: the path difference over the top edge, the Fresnel number, the
//! barrier attenuation in the form of the ISO 9613-2 equation with the coefficients as caller
//! inputs, and the approximation of Kurze and Anderson to the curve of Maekawa.
//!
//! Row `BARRIER-PATH-DIFFERENCE-AND-ATTENUATION`. Spec: `spec/barrier.yaml`.
//! Fixture replay and property tests: `tests/barrier.rs`.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn barrier_path_difference<T: Float>(source: [T; 2], edge: [T; 2], receiver: [T; 2]) -> Result<T, Error>
//! pub fn fresnel_number<T: Float>(path_difference: T, wavelength: T) -> Result<T, Error>
//! pub fn barrier_attenuation<T: Float>(path_difference: T, wavelength: T, c2: T, c3: T, meteorological_factor: T) -> Result<T, Error>
//! pub fn kurze_anderson_attenuation<T: Float>(fresnel_number: T) -> Result<T, Error>
//! ```
//!
//! Geometry: a vertical section, points `[x, y]` with `y` up, the source left of the receiver
//! (`receiver[0] > source[0]`). With `a = |SE|`, `b = |ER|`, `d = |SR|` the path difference
//! is `z = a + b - d` when the edge is above the straight line from the source to the
//! receiver (no line of sight), else `z = -(a + b - d)`. The Fresnel number is
//! `N = 2 z / lambda`. The barrier attenuation in decibels is
//! `Dz = 10 log10(3 + (C2 / lambda) C3 z Kmet)`: the coefficients `C2` and `C3`, the
//! meteorological factor `Kmet` and the upper limits of `Dz` are values of the standard that
//! the caller gives and applies (this crate copies no table of a standard). The approximation
//! of Kurze and Anderson for `N >= 0` is `5 + 20 log10(s / tanh s)`, `s = sqrt(2 pi N)`, and
//! 5 dB at `N = 0`; negative `N` is not in 0.1.
//!
//! Inputs, checked first in the order of the arguments: each point with finite coordinates,
//! else `Error::InvalidInput` with the name of the point; `receiver[0] > source[0]`, else
//! `"receiver"`; `path_difference` finite (`crate::error::check_finite`); `wavelength`, `c2`
//! and `c3` finite and greater than 0 (`check_positive`); `meteorological_factor` finite in
//! `(0, 1]`, else `"meteorological_factor"`; `fresnel_number` finite and at least 0
//! (`check_non_negative`). `Error::NoValue`: the argument of the logarithm of `Dz` is not
//! greater than 0, or a result is not finite.
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! barrier_path_difference:
//!     ux = ex - sx;  uy = ey - sy;  vx = rx - ex;  vy = ry - ey
//!     a = hypot(ux, uy);  b = hypot(vx, vy);  d = hypot(rx - sx, ry - sy)
//!     cr = ux vy - uy vx;  dt = ux vx + uy vy
//!     if dt > 0:  delta = ((2 cr) (cr / (a b + dt))) / (a + b + d)
//!     else:       delta = 2 (a b - dt) / (a + b + d)
//!     result: delta when cr < 0 (edge above the line), else -delta
//! fresnel_number:              (2 z) / lambda
//! barrier_attenuation:         g = (((c2 / lambda) c3) z) kmet;  10 log10(3 + g)
//! kurze_anderson_attenuation:  N = 0: 5;  else s = sqrt((2 T::PI) N);  5 + 20 log10(s / tanh(s))
//! ```
//!
//! The textbook form `a + b - d` cancels when the edge is near the line of sight or far away:
//! the fixture rows with the edge at `y = 1e-6` and at `x = 1e4` reject it.

use crate::error::{
    Error, check_finite, check_non_negative, check_positive, invalid, no_value, value,
};
use crate::float::Float;

/// Finds the extra distance sound travels over a wall edge. Use it to prepare the geometry of a thin noise barrier.
/// The signed excess path `z = +-(|SE| + |ER| - |SR|)` over a thin barrier edge.
///
/// Points are `[x, y]`, with `y` up, in any one length unit; the result uses that unit.
/// The sign is positive above the source-receiver line and negative below it.
/// All coordinates must be finite and `receiver[0] > source[0]`.
/// The cross-product form in the module doc avoids cancellation near the line.
///
/// # How it fits
/// Pass the result to [`crate::fresnel_number`] or [`crate::barrier_attenuation`].
/// Read about [Noise barrier](https://en.wikipedia.org/wiki/Noise_barrier).
///
/// # Errors
///
/// [`Error::InvalidInput`] names the first non-finite point, or `"receiver"` for
/// an invalid horizontal ordering. [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::barrier::barrier_path_difference;
/// let z = barrier_path_difference([0.0_f64, 0.0], [1.0, 0.0], [2.0, 0.0]).unwrap();
/// assert!(z.abs() < f64::EPSILON);
/// ```
pub fn barrier_path_difference<T: Float>(
    source: [T; 2],
    edge: [T; 2],
    receiver: [T; 2],
) -> Result<T, Error> {
    for coordinate in source {
        check_finite("source", coordinate)?;
    }
    for coordinate in edge {
        check_finite("edge", coordinate)?;
    }
    for coordinate in receiver {
        check_finite("receiver", coordinate)?;
    }
    let [sx, sy] = source;
    let [ex, ey] = edge;
    let [rx, ry] = receiver;
    if rx <= sx {
        return Err(invalid("receiver", "must be to the right of source"));
    }
    let ux = ex - sx;
    let uy = ey - sy;
    let vx = rx - ex;
    let vy = ry - ey;
    let a = ux.hypot(uy);
    let b = vx.hypot(vy);
    let d = (rx - sx).hypot(ry - sy);
    let cr = ux * vy - uy * vx;
    let dt = ux * vx + uy * vy;
    let delta = if dt > T::ZERO {
        ((T::TWO * cr) * (cr / (a * b + dt))) / (a + b + d)
    } else {
        T::TWO * (a * b - dt) / (a + b + d)
    };
    value(if cr < T::ZERO { delta } else { -delta })
}

/// Compares the extra path around an edge with the sound wavelength. Use it to prepare a barrier diffraction estimate.
/// The dimensionless Fresnel number `N = (2 z) / wavelength`.
///
/// `path_difference` is signed and finite; `wavelength` must be finite and positive.
/// Both lengths use the same unit. Negative Fresnel numbers are returned unchanged.
///
/// # How it fits
/// Converts [`crate::barrier_path_difference`] for use by [`crate::kurze_anderson_attenuation`].
/// Read about [Fresnel number](https://en.wikipedia.org/wiki/Fresnel_number).
///
/// # Errors
///
/// [`Error::InvalidInput`] names `"path_difference"` or `"wavelength"` when its
/// input rule fails. [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::barrier::fresnel_number;
/// assert_eq!(fresnel_number(1.0_f64, 2.0).unwrap().to_bits(), 1.0_f64.to_bits());
/// ```
pub fn fresnel_number<T: Float>(path_difference: T, wavelength: T) -> Result<T, Error> {
    check_finite("path_difference", path_difference)?;
    check_positive("wavelength", wavelength)?;
    value((T::TWO * path_difference) / wavelength)
}

/// Finds the sound loss from a barrier with caller-supplied coefficients. Use it when applying the barrier equation with chosen weather and geometry factors.
/// Barrier attenuation `10 log10(3 + (c2 / wavelength) c3 z Kmet)` in decibels.
///
/// `path_difference` is finite and uses the same length unit as `wavelength`.
/// `wavelength`, `c2` and `c3` must be finite and positive; the dimensionless
/// `meteorological_factor` must be finite in `(0, 1]`. The caller supplies the
/// coefficients and applies any attenuation limit; no upper limit is imposed here.
///
/// # How it fits
/// Uses [`crate::barrier_path_difference`]; include its loss in [`crate::receiver_level`].
/// Read about [Noise barrier](https://en.wikipedia.org/wiki/Noise_barrier).
///
/// # Errors
///
/// [`Error::InvalidInput`] names the first argument that fails its input rule.
/// [`Error::NoValue`] means the logarithm argument is not positive or the result
/// is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::barrier::barrier_attenuation;
/// let dz = barrier_attenuation(0.0_f64, 1.0, 1.0, 1.0, 1.0).unwrap();
/// assert!((dz - 10.0 * 3.0_f64.log10()).abs() < 1e-14);
/// ```
pub fn barrier_attenuation<T: Float>(
    path_difference: T,
    wavelength: T,
    c2: T,
    c3: T,
    meteorological_factor: T,
) -> Result<T, Error> {
    check_finite("path_difference", path_difference)?;
    check_positive("wavelength", wavelength)?;
    check_positive("c2", c2)?;
    check_positive("c3", c3)?;
    check_positive("meteorological_factor", meteorological_factor)?;
    if meteorological_factor > T::ONE {
        return Err(invalid("meteorological_factor", "must be at most 1"));
    }
    let g = (((c2 / wavelength) * c3) * path_difference) * meteorological_factor;
    let argument = T::from_f64(3.0) + g;
    if argument > T::ZERO {
        value(T::TEN * argument.log10())
    } else {
        Err(no_value("the logarithm argument must be positive"))
    }
}

/// Estimates the sound loss over a barrier from its Fresnel number. Use it for the nonnegative branch of the Kurze-Anderson approximation.
/// The Kurze-Anderson approximation `5 + 20 log10(s / tanh(s))` in decibels,
/// where `s = sqrt(2 pi N)` and `N` is the dimensionless `fresnel_number`.
///
/// `fresnel_number` must be finite and non-negative. At zero the result is exactly
/// 5 dB. The negative Fresnel branch is outside this approximation's domain.
///
/// # How it fits
/// Uses [`crate::fresnel_number`] as an alternative estimate to [`crate::barrier_attenuation`].
/// Read about [Noise barrier](https://en.wikipedia.org/wiki/Noise_barrier).
///
/// # Errors
///
/// [`Error::InvalidInput`] names `"fresnel_number"` when it is not finite and
/// non-negative. [`Error::NoValue`] means the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::barrier::kurze_anderson_attenuation;
/// assert_eq!(kurze_anderson_attenuation(0.0_f64).unwrap().to_bits(), 5.0_f64.to_bits());
/// ```
pub fn kurze_anderson_attenuation<T: Float>(fresnel_number: T) -> Result<T, Error> {
    check_non_negative("fresnel_number", fresnel_number)?;
    if fresnel_number <= T::ZERO {
        return Ok(T::from_f64(5.0));
    }
    let s = ((T::TWO * T::PI) * fresnel_number).sqrt();
    value(T::from_f64(5.0) + T::from_f64(20.0) * (s / s.tanh()).log10())
}
