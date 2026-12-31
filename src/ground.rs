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
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/ground.md#path_length_difference`.
/// <!-- bibliography:end -->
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
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/ground.md#specular_cos_angle`.
/// <!-- bibliography:end -->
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
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/ground.md#two_ray_excess_attenuation`.
/// <!-- bibliography:end -->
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

use crate::uncertain::{
    FREE, Measured, NON_NEGATIVE, POSITIVE, Propagated, Uncertain, UncertainError, run, unit,
};

/// Finds the path length difference of the reflected ray and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`path_length_difference`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`path_length_difference_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::ground::path_length_difference_propagate;
/// let p = path_length_difference_propagate(&[2.0, 2.0, 50.0], &[0.1, 0.1, 0.5], None).unwrap();
/// assert_eq!(p.gradient.len(), 3);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `path_length_difference`.
/// <!-- bibliography:end -->
pub fn path_length_difference_propagate<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    run(
        ["source_height", "receiver_height", "distance"],
        [NON_NEGATIVE, NON_NEGATIVE, POSITIVE],
        values,
        std_devs,
        correlation,
        || path_length_difference(values[0], values[1], values[2]),
        |v, _| {
            let [hs, hr, d] = *v;
            let (a, b) = (hs - hr, hs + hr);
            let (r1, r2) = (libm::hypot(d, a), libm::hypot(d, b));
            let s = r1 + r2;
            let k = 4.0 * hs * hr / (s * s);
            Ok((
                [
                    4.0 * hr / s - k * (a / r1 + b / r2),
                    4.0 * hs / s - k * (-a / r1 + b / r2),
                    -k * d * (1.0 / r1 + 1.0 / r2),
                ],
                None,
            ))
        },
    )
}

/// Finds the path length difference of the reflected ray for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`path_length_difference`].
///
/// # How it fits
/// [`path_length_difference`] is the plain call. [`path_length_difference_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`path_length_difference_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{ground::{path_length_difference, path_length_difference_u}, uncertain::Measured};
/// let r = path_length_difference_u(Measured::new(2.0_f64, 0.1).unwrap(), Measured::new(2.0, 0.1).unwrap(), Measured::new(50.0, 0.5).unwrap()).unwrap();
/// let plain = path_length_difference(2.0_f64, 2.0, 50.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `path_length_difference`.
/// <!-- bibliography:end -->
pub fn path_length_difference_u<T: Float + Copy>(
    source_height: Measured<T>,
    receiver_height: Measured<T>,
    distance: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    path_length_difference_propagate(
        &[
            source_height.value(),
            receiver_height.value(),
            distance.value(),
        ],
        &[
            source_height.std_dev(),
            receiver_height.std_dev(),
            distance.std_dev(),
        ],
        None,
    )
    .map(|p| p.output)
}

/// Finds the cosine of the specular angle and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`specular_cos_angle`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`specular_cos_angle_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::ground::specular_cos_angle_propagate;
/// let p = specular_cos_angle_propagate(&[2.0, 1.0, 50.0], &[0.1, 0.1, 0.5], None).unwrap();
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `specular_cos_angle`.
/// <!-- bibliography:end -->
pub fn specular_cos_angle_propagate<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    run(
        ["source_height", "receiver_height", "distance"],
        [NON_NEGATIVE, NON_NEGATIVE, POSITIVE],
        values,
        std_devs,
        correlation,
        || specular_cos_angle(values[0], values[1], values[2]),
        |v, _| {
            let [hs, hr, d] = *v;
            let sum = hs + hr;
            let r = libm::hypot(d, sum);
            let r3 = r * r * r;
            Ok(([d * d / r3, d * d / r3, -sum * d / r3], None))
        },
    )
}

/// Finds the cosine of the specular angle for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`specular_cos_angle`].
///
/// # How it fits
/// [`specular_cos_angle`] is the plain call. [`specular_cos_angle_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`specular_cos_angle_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{ground::{specular_cos_angle, specular_cos_angle_u}, uncertain::Measured};
/// let r = specular_cos_angle_u(Measured::new(1.0_f64, 0.1).unwrap(), Measured::new(2.0, 0.1).unwrap(), Measured::new(4.0, 0.5).unwrap()).unwrap();
/// let plain = specular_cos_angle(1.0_f64, 2.0, 4.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `specular_cos_angle`.
/// <!-- bibliography:end -->
pub fn specular_cos_angle_u<T: Float + Copy>(
    source_height: Measured<T>,
    receiver_height: Measured<T>,
    distance: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    specular_cos_angle_propagate(
        &[
            source_height.value(),
            receiver_height.value(),
            distance.value(),
        ],
        &[
            source_height.std_dev(),
            receiver_height.std_dev(),
            distance.std_dev(),
        ],
        None,
    )
    .map(|p| p.output)
}

/// The value of the excess attenuation and its derivative along the tangent `t` (all in `f64`).
fn two_ray_dual(v: &[f64; 6], t: &[f64; 6]) -> f64 {
    let [hs, hr, d, k, qr, qi] = *v;
    let [dhs, dhr, dd, dk, dqr, dqi] = *t;
    let (a, b) = (hs - hr, hs + hr);
    let (r1, r2) = (libm::hypot(d, a), libm::hypot(d, b));
    let dr1 = (a * (dhs - dhr) + d * dd) / r1;
    let dr2 = (b * (dhs + dhr) + d * dd) / r2;
    let rho = r1 / r2;
    let drho = (dr1 - rho * dr2) / r2;
    let delta = 4.0 * hs * (hr / (r1 + r2));
    let phi = k * delta;
    let slope_phi = delta * dk + k * (dr2 - dr1);
    let (c, s) = (libm::cos(phi), libm::sin(phi));
    let aa = qr * c + qi * s;
    let bb = qi * c - qr * s;
    let daa = c * dqr + s * dqi + bb * slope_phi;
    let dbb = c * dqi - s * dqr - aa * slope_phi;
    let (wr, wi) = (rho * aa, rho * bb);
    let dwr = drho * aa + rho * daa;
    let dwi = drho * bb + rho * dbb;
    let m = (1.0 + wr) * (1.0 + wr) + wi * wi;
    -(10.0 / core::f64::consts::LN_10) * (2.0 * (1.0 + wr) * dwr + 2.0 * wi * dwi) / m
}

/// Finds the two-ray excess attenuation and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`two_ray_excess_attenuation`], with the reflection coefficient as its two parts (real, then imaginary). `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`two_ray_excess_attenuation_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::ground::two_ray_excess_attenuation_propagate;
/// let p = two_ray_excess_attenuation_propagate(&[2.0, 1.0, 50.0, 3.0, 0.5, -0.2], &[0.1, 0.1, 0.5, 0.0, 0.05, 0.05], None).unwrap();
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `two_ray_excess_attenuation`.
/// <!-- bibliography:end -->
pub fn two_ray_excess_attenuation_propagate<T: Float + Copy>(
    values: &[T; 6],
    std_devs: &[T; 6],
    correlation: Option<&[[T; 6]; 6]>,
) -> Result<Propagated<T, 6>, UncertainError> {
    run(
        [
            "source_height",
            "receiver_height",
            "distance",
            "wavenumber",
            "reflection_re",
            "reflection_im",
        ],
        [NON_NEGATIVE, NON_NEGATIVE, POSITIVE, POSITIVE, FREE, FREE],
        values,
        std_devs,
        correlation,
        || {
            two_ray_excess_attenuation(
                values[0],
                values[1],
                values[2],
                values[3],
                Complex::new(values[4], values[5]),
            )
        },
        |v, _| {
            let mut g = [0.0_f64; 6];
            for (i, gi) in g.iter_mut().enumerate() {
                *gi = two_ray_dual(v, &unit::<6>(i));
            }
            Ok((g, None))
        },
    )
}

/// Finds the two-ray excess attenuation for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each real input, in the order of [`two_ray_excess_attenuation`]; the reflection coefficient is a [`Complex`] of two `Measured` parts.
///
/// # How it fits
/// [`two_ray_excess_attenuation`] is the plain call. [`two_ray_excess_attenuation_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`two_ray_excess_attenuation_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{Complex, ground::{two_ray_excess_attenuation, two_ray_excess_attenuation_u}, uncertain::Measured};
/// let m = |v: f64, s: f64| Measured::new(v, s).unwrap();
/// let q = Complex::new(m(0.5, 0.05), m(-0.2, 0.05));
/// let r = two_ray_excess_attenuation_u(m(2.0, 0.1), m(1.0, 0.1), m(50.0, 0.5), m(3.0, 0.0), q).unwrap();
/// let plain = two_ray_excess_attenuation(2.0_f64, 1.0, 50.0, 3.0, Complex::new(0.5, -0.2)).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `two_ray_excess_attenuation`.
/// <!-- bibliography:end -->
pub fn two_ray_excess_attenuation_u<T: Float + Copy>(
    source_height: Measured<T>,
    receiver_height: Measured<T>,
    distance: Measured<T>,
    wavenumber: Measured<T>,
    reflection: Complex<Measured<T>>,
) -> Result<Uncertain<T>, UncertainError> {
    two_ray_excess_attenuation_propagate(
        &[
            source_height.value(),
            receiver_height.value(),
            distance.value(),
            wavenumber.value(),
            reflection.re.value(),
            reflection.im.value(),
        ],
        &[
            source_height.std_dev(),
            receiver_height.std_dev(),
            distance.std_dev(),
            wavenumber.std_dev(),
            reflection.re.std_dev(),
            reflection.im.std_dev(),
        ],
        None,
    )
    .map(|p| p.output)
}

#[rustfmt::skip]
#[path = "generated/ground.rs"]
mod forms;
pub use forms::*;
