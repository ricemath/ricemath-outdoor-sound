//! Ground effect by two rays: the path length difference of the reflected and the direct ray,
//! the cosine of the angle of incidence of the reflected ray, and the excess attenuation of a
//! direct and a reflected spherical wave with a reflection coefficient that the caller gives.
//!
//! Implemented for row `TWO-RAY-GROUND-EFFECT`; replay and property tests are in
//! `tests/ground.rs`, with the specification in `spec/ground.yaml`.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn path_length_difference<T: Float>(source_height: T, receiver_height: T, distance: T) -> Result<T, Error>
//! pub fn specular_cos_angle<T: Float>(source_height: T, receiver_height: T, distance: T) -> Result<T, Error>
//! pub fn two_ray_excess_attenuation<T: Float>(source_height: T, receiver_height: T, distance: T, wavenumber: T, reflection: Complex<T>) -> Result<T, Error>
//! ```
//!
//! Geometry: flat ground, source and receiver at the heights `hs` and `hr` above it, at the
//! horizontal distance `d` (one length unit). `r1 = sqrt(d^2 + (hs - hr)^2)` (direct ray),
//! `r2 = sqrt(d^2 + (hs + hr)^2)` (reflected ray, from the image source). The cosine of the
//! angle of incidence from the normal is `(hs + hr) / r2`; give it to
//! `crate::reflection::plane_wave_reflection_coefficient` for a plane-wave coefficient. The
//! excess attenuation in decibels (positive: the level is below the free-field level of the
//! direct ray; negative: above it) with the reflection coefficient `Q` (`crate::Complex`, time
//! convention `exp(+i omega t)`) and the wavenumber `k` (radians per length unit):
//!
//! ```text
//! A = -10 log10 |1 + Q (r1 / r2) exp(-i k (r2 - r1))|^2
//! ```
//!
//! Inputs, checked first in the order of the arguments: `source_height` and
//! `receiver_height` finite and at least 0 (`crate::error::check_non_negative`); `distance`
//! and `wavenumber` finite and greater than 0 (`check_positive`); `reflection` with finite
//! parts, else `Error::InvalidInput` `"reflection"`. A result that is not finite gives
//! `Error::NoValue` (also `|1 + w| = 0`).
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! r1 = hypot(d, hs - hr);  r2 = hypot(d, hs + hr)
//! path_length_difference:  delta = 4 hs (hr / (r1 + r2))        (= r2 - r1, no cancellation)
//! specular_cos_angle:      s = hs + hr;  s / hypot(d, s)
//! two_ray_excess_attenuation:
//!     delta as above;  rho = r1 / r2;  phi = k delta;  c = cos(phi);  s = sin(phi)
//!     wr = rho (Q.re c + Q.im s);  wi = rho (Q.im c - Q.re s)
//!     u = 2 wr + (wr wr + wi wi)
//!     if u > -1/2:  -(10 / T::LN_10) ln_1p(u)
//!     else:         m = (1 + wr) (1 + wr) + wi wi;  -10 log10(m)
//! ```
//!
//! The textbook form `sqrt(...) - sqrt(...)` of the path difference cancels at long range:
//! the fixture rows at `d = 1e4` and `d = 1e8` reject it.

use crate::error::{check_finite, check_non_negative, check_positive, value};
use crate::{Complex, Error, Float};

/// Finds how much farther the ground-reflected sound travels than the direct sound. Use it to inspect the path delay over flat ground.
/// Returns the reflected minus direct path length over flat ground.
///
/// Computes `4 hs (hr / (r1 + r2))` without subtracting nearly equal lengths,
/// where `r1 = hypot(d, hs - hr)` and `r2 = hypot(d, hs + hr)`.
/// Heights must be finite and non-negative; horizontal distance must be finite
/// and positive. Inputs and output use the same length unit.
///
/// # How it fits
/// Supplies the geometry used within [`crate::two_ray_excess_attenuation`].
/// Read about [Wave interference](https://en.wikipedia.org/wiki/Wave_interference).
///
/// # Errors
///
/// Returns [`Error::InvalidInput`] for an invalid argument, checked in argument
/// order, or [`Error::NoValue`] if the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::ground::path_length_difference;
/// let delta = path_length_difference(0.0_f64, 1.0, 10.0)?;
/// assert!(delta.abs() <= f64::EPSILON); // Exactly zero for a source on the ground.
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
pub fn path_length_difference<T: Float>(
    source_height: T,
    receiver_height: T,
    distance: T,
) -> Result<T, Error> {
    check_non_negative("source_height", source_height)?;
    check_non_negative("receiver_height", receiver_height)?;
    check_positive("distance", distance)?;
    let r1 = distance.hypot(source_height - receiver_height);
    let r2 = distance.hypot(source_height + receiver_height);
    value(T::from_f64(4.0) * source_height * (receiver_height / (r1 + r2)))
}

/// Finds the angle factor for a sound ray reflected by flat ground. Use it to prepare the incidence angle for a reflection calculation.
/// Returns the dimensionless cosine of the specular angle from the ground normal.
///
/// Computes `(hs + hr) / hypot(d, hs + hr)`. Heights must be finite and
/// non-negative; horizontal distance must be finite and positive. All lengths
/// use the same unit.
///
/// # How it fits
/// Pass its result to [`crate::plane_wave_reflection_coefficient`].
/// Read about [Specular reflection](https://en.wikipedia.org/wiki/Specular_reflection).
///
/// # Errors
///
/// Returns [`Error::InvalidInput`] for an invalid argument, checked in argument
/// order, or [`Error::NoValue`] if the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::ground::specular_cos_angle;
/// let cosine = specular_cos_angle(1.0_f64, 2.0, 4.0)?;
/// assert!((cosine - 0.6).abs() < 1e-15);
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
pub fn specular_cos_angle<T: Float>(
    source_height: T,
    receiver_height: T,
    distance: T,
) -> Result<T, Error> {
    check_non_negative("source_height", source_height)?;
    check_non_negative("receiver_height", receiver_height)?;
    check_positive("distance", distance)?;
    let sum = source_height + receiver_height;
    value(sum / distance.hypot(sum))
}

/// Finds the level change when direct and ground-reflected sound combine. Use it when their timing and reflection strength matter.
/// Returns the two-ray excess attenuation relative to the direct ray, in dB.
///
/// Computes `-10 log10 |1 + Q (r1/r2) exp(-i k delta)|^2`, with the stable
/// path difference `delta = 4 hs (hr / (r1 + r2))`. Positive attenuation means
/// a lower level. The dimensionless caller coefficient `Q` uses `exp(+i omega t)`.
/// Heights must be finite and non-negative, horizontal distance finite and
/// positive, and wavenumber finite and positive in radians per length unit.
/// All lengths use the same unit; both reflection parts must be finite.
///
/// # How it fits
/// Accepts a coefficient from [`crate::plane_wave_reflection_coefficient`]; its loss can be included in [`crate::receiver_level`].
/// Read about [Wave interference](https://en.wikipedia.org/wiki/Wave_interference).
///
/// # Errors
///
/// Returns [`Error::InvalidInput`] for an invalid argument, checked in argument
/// order (either invalid reflection part names `reflection`). Returns
/// [`Error::NoValue`] for an exact interference null or a non-finite result.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::{Complex, ground::two_ray_excess_attenuation};
/// let a = two_ray_excess_attenuation(2.0_f64, 1.0, 50.0, 3.0, Complex::new(0.0, 0.0))?;
/// assert!(a.abs() <= f64::EPSILON); // Zero reflection gives exactly zero dB.
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
pub fn two_ray_excess_attenuation<T: Float>(
    source_height: T,
    receiver_height: T,
    distance: T,
    wavenumber: T,
    reflection: Complex<T>,
) -> Result<T, Error> {
    check_non_negative("source_height", source_height)?;
    check_non_negative("receiver_height", receiver_height)?;
    check_positive("distance", distance)?;
    check_positive("wavenumber", wavenumber)?;
    check_finite("reflection", reflection.re)?;
    check_finite("reflection", reflection.im)?;
    let r1 = distance.hypot(source_height - receiver_height);
    let r2 = distance.hypot(source_height + receiver_height);
    let delta = T::from_f64(4.0) * source_height * (receiver_height / (r1 + r2));
    let rho = r1 / r2;
    let phi = wavenumber * delta;
    let c = phi.cos();
    let s = phi.sin();
    let wr = rho * (reflection.re * c + reflection.im * s);
    let wi = rho * (reflection.im * c - reflection.re * s);
    let u = T::TWO * wr + (wr * wr + wi * wi);
    value(if u > -T::HALF {
        -(T::TEN / T::LN_10) * u.ln_1p()
    } else {
        let m = (T::ONE + wr) * (T::ONE + wr) + wi * wi;
        -T::TEN * m.log10()
    })
}
