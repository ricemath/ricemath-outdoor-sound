//! Ground impedance and plane-wave reflection: the normalized surface impedance of a porous
//! ground by the one-parameter model of Delany and Bazley, and the plane-wave reflection
//! coefficient of a locally reacting surface.
//!
//! Implemented by row `GROUND-IMPEDANCE-AND-PLANE-WAVE-REFLECTION`; validation is in
//! `tests/reflection.rs` and the specification is `spec/reflection.yaml`.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn delany_bazley_impedance<T: Float>(frequency: T, flow_resistivity: T) -> Result<Complex<T>, Error>
//! pub fn plane_wave_reflection_coefficient<T: Float>(impedance: Complex<T>, cos_angle: T) -> Result<Complex<T>, Error>
//! ```
//!
//! `Complex` is `crate::Complex` (`src/types.rs`); its doc states the time convention
//! `exp(+i omega t)`. Units: frequency in hertz, flow resistivity in pascal second per square
//! metre (rayl per metre); the impedance is normalized by the characteristic impedance of air.
//! `cos_angle` is the cosine of the angle of incidence measured from the normal of the surface
//! (1 at normal incidence, 0 at grazing incidence).
//!
//! ```text
//! X = 1000 f / sigma
//! Z = 1 + 9.08 X^-0.75 - i 11.9 X^-0.73
//! R = (Z cos - 1) / (Z cos + 1)
//! ```
//!
//! The model of Delany and Bazley has a range of validity in `X` that the source states; it
//! was not read in the seed session, and the function computes outside it.
//!
//! Inputs, checked first in the order of the arguments: `frequency` and `flow_resistivity`
//! finite and greater than 0 (`crate::error::check_positive`); `impedance` with a finite real
//! part at least 0 and a finite imaginary part, else `Error::InvalidInput` `"impedance"`;
//! `cos_angle` in `[0, 1]` (`crate::error::check_closed`), else `"cos_angle"`. A part that is
//! not finite gives `Error::NoValue`.
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! delany_bazley_impedance:
//!     x = 1000 (frequency / flow_resistivity)
//!     re = 1 + 9.08 powf(x, -0.75);   im = -(11.9 powf(x, -0.73))
//! plane_wave_reflection_coefficient (Smith's division of (a - 1) + i b by (a + 1) + i b):
//!     a = impedance.re cos_angle;  b = impedance.im cos_angle;  p = a - 1;  c = a + 1
//!     if |c| >= |b|:  r = b / c;  t = c + b r;  re = (p + b r) / t;  im = (b - p r) / t
//!     else:           r = c / b;  t = c r + b;  re = (p r + b) / t;  im = (b r - p) / t
//! ```
//!
//! The fixture rows hold the parts as the variants `re` and `im`, with the scale `|z| + sum of
//! |a| |dz/da|` for both parts. A plain division by `|c + i b|^2` overflows in `f32` for the
//! fixture impedance `1e6 - 1e6 i`.

use crate::error::{check_closed, check_finite, check_non_negative, check_positive, value};
use crate::{Complex, Error, Float};

/// Estimates how porous ground responds to sound. Use it to turn a flow resistivity into a surface impedance.
/// Returns the normalized Delany-Bazley surface impedance of porous ground.
///
/// For `x = 1000 * (frequency / flow_resistivity)`, the impedance is
/// `1 + 9.08 x^(-0.75) - i 11.9 x^(-0.73)`, with time convention `exp(+i omega t)`.
/// Frequency is in hertz and flow resistivity in Pa s/m². Both must be finite and
/// positive. The impedance is dimensionless; the model's validity range is not enforced.
///
/// # How it fits
/// Pass its result to [`crate::plane_wave_reflection_coefficient`].
/// Read about [Acoustic impedance](https://en.wikipedia.org/wiki/Acoustic_impedance).
///
/// # Errors
///
/// Returns [`Error::InvalidInput`] for an invalid argument, checked in argument order,
/// or [`Error::NoValue`] if either result part is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::reflection::delany_bazley_impedance;
/// let z = delany_bazley_impedance(1000.0_f64, 1_000_000.0)?;
/// assert!((z.re - 10.08).abs() < 1e-12);
/// assert!((z.im + 11.9).abs() < 1e-12);
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Delany, M. E. and Bazley, E. N. 1970, Acoustical properties of fibrous absorbent materials, missing: formula, not read.
/// - Method: `docs/methods/reflection.md#delany_bazley_impedance`.
/// <!-- bibliography:end -->
pub fn delany_bazley_impedance<T: Float>(
    frequency: T,
    flow_resistivity: T,
) -> Result<Complex<T>, Error> {
    check_positive("frequency", frequency)?;
    check_positive("flow_resistivity", flow_resistivity)?;
    let x = T::from_f64(1000.0) * (frequency / flow_resistivity);
    let re = T::ONE + T::from_f64(9.08) * x.powf(T::from_f64(-0.75));
    let im = -(T::from_f64(11.9) * x.powf(T::from_f64(-0.73)));
    Ok(Complex::new(value(re)?, value(im)?))
}

/// Finds how much of a plane sound wave a surface reflects. Use it with a known surface impedance and angle of incidence.
/// Returns the plane-wave reflection coefficient of a locally reacting surface.
///
/// Computes `R = (Z cos_angle - 1) / (Z cos_angle + 1)` using Smith's complex
/// division. `impedance` is the dimensionless normalized surface impedance: its
/// real part must be finite and nonnegative and its imaginary part finite.
/// `cos_angle` is dimensionless, finite, and in `[0, 1]`, for incidence from the normal.
///
/// # How it fits
/// Combine [`crate::delany_bazley_impedance`] with [`crate::specular_cos_angle`], then pass the result to [`crate::two_ray_excess_attenuation`].
/// Read about [Reflection coefficient](https://en.wikipedia.org/wiki/Reflection_coefficient).
///
/// # Errors
///
/// Returns [`Error::InvalidInput`] for an invalid impedance or cosine, checked in
/// argument order, or [`Error::NoValue`] if either result part is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::Complex;
/// use ricemath_outdoor_sound::reflection::plane_wave_reflection_coefficient;
/// let r = plane_wave_reflection_coefficient(Complex::new(1.0_f64, 0.0), 1.0)?;
/// assert_eq!(r.re.to_bits(), 0.0_f64.to_bits());
/// assert_eq!(r.im.to_bits(), 0.0_f64.to_bits());
/// # Ok::<(), ricemath_outdoor_sound::Error>(())
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/reflection.md#plane_wave_reflection_coefficient`.
/// <!-- bibliography:end -->
pub fn plane_wave_reflection_coefficient<T: Float>(
    impedance: Complex<T>,
    cos_angle: T,
) -> Result<Complex<T>, Error> {
    check_non_negative("impedance", impedance.re)?;
    check_finite("impedance", impedance.im)?;
    check_closed("cos_angle", cos_angle, T::ZERO, T::ONE)?;
    let a = impedance.re * cos_angle;
    let b = impedance.im * cos_angle;
    let p = a - T::ONE;
    let c = a + T::ONE;
    let (re, im) = if c.abs() >= b.abs() {
        let r = b / c;
        let t = c + b * r;
        ((p + b * r) / t, (b - p * r) / t)
    } else {
        let r = c / b;
        let t = c * r + b;
        ((p * r + b) / t, (b * r - p) / t)
    };
    Ok(Complex::new(value(re)?, value(im)?))
}

use crate::uncertain::{
    FREE, Limit, Measured, NON_NEGATIVE, POSITIVE, Propagated, Uncertain, UncertainError, run,
};

/// The range `[0, 1]` of a cosine.
const CLOSED_UNIT: Limit = Limit::new(0.0, true, 1.0, true);

/// Finds the Delany-Bazley impedance and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`delany_bazley_impedance`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The result holds the real and the imaginary part, each with its output and its full gradient.
///
/// # How it fits
/// [`delany_bazley_impedance_u`] takes one `Measured` for each input. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when an output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::reflection::delany_bazley_impedance_propagate;
/// let p = delany_bazley_impedance_propagate(&[1000.0, 1.0e6], &[10.0, 1.0e4], None).unwrap();
/// assert!(p.re.output.std_dev > 0.0 && p.im.gradient.len() == 2);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `delany_bazley_impedance`.
/// <!-- bibliography:end -->
pub fn delany_bazley_impedance_propagate<T: Float + Copy>(
    values: &[T; 2],
    std_devs: &[T; 2],
    correlation: Option<&[[T; 2]; 2]>,
) -> Result<Complex<Propagated<T, 2>>, UncertainError> {
    let part = |imag: bool| {
        run(
            ["frequency", "flow_resistivity"],
            [POSITIVE, POSITIVE],
            values,
            std_devs,
            correlation,
            || {
                let z = delany_bazley_impedance(values[0], values[1])?;
                Ok(if imag { z.im } else { z.re })
            },
            |v, _| {
                let [f, sigma] = *v;
                let x = 1000.0 * (f / sigma);
                let (p, e) = if imag {
                    (-11.9 * libm::pow(x, -0.73), 0.73)
                } else {
                    (9.08 * libm::pow(x, -0.75), 0.75)
                };
                // value = c + p, p = a x^(-e): d/df = -e p / f, d/dsigma = e p / sigma.
                Ok(([-e * p / f, e * p / sigma], None))
            },
        )
    };
    Ok(Complex::new(part(false)?, part(true)?))
}

/// Finds the Delany-Bazley impedance for measured inputs. Use it when each input has a standard deviation; the values have the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`delany_bazley_impedance`]. The result has a real and an imaginary part, each with its own standard deviation.
///
/// # How it fits
/// [`delany_bazley_impedance`] is the plain call. [`delany_bazley_impedance_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`delany_bazley_impedance_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{reflection::{delany_bazley_impedance, delany_bazley_impedance_u}, uncertain::Measured};
/// let z = delany_bazley_impedance_u(Measured::new(1000.0_f64, 10.0).unwrap(), Measured::new(1.0e6, 0.0).unwrap()).unwrap();
/// let plain = delany_bazley_impedance(1000.0_f64, 1.0e6).unwrap();
/// assert_eq!(z.re.value.to_bits(), plain.re.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `delany_bazley_impedance`.
/// <!-- bibliography:end -->
pub fn delany_bazley_impedance_u<T: Float + Copy>(
    frequency: Measured<T>,
    flow_resistivity: Measured<T>,
) -> Result<Complex<Uncertain<T>>, UncertainError> {
    delany_bazley_impedance_propagate(
        &[frequency.value(), flow_resistivity.value()],
        &[frequency.std_dev(), flow_resistivity.std_dev()],
        None,
    )
    .map(|p| Complex::new(p.re.output, p.im.output))
}

/// Finds the reflection coefficient and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays hold the real part of the impedance, its imaginary part and `cos_angle`, in this order.
/// `correlation` is `None` for independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The result holds the real and the imaginary part, each with its output and its full gradient.
///
/// # How it fits
/// [`plane_wave_reflection_coefficient_u`] takes one `Measured` for each input. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when an output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::reflection::plane_wave_reflection_coefficient_propagate;
/// let p = plane_wave_reflection_coefficient_propagate(&[10.0, -12.0, 0.6], &[0.5, 0.5, 0.01], None).unwrap();
/// assert!(p.re.output.std_dev > 0.0 && p.im.gradient.len() == 3);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `plane_wave_reflection_coefficient`.
/// <!-- bibliography:end -->
pub fn plane_wave_reflection_coefficient_propagate<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
) -> Result<Complex<Propagated<T, 3>>, UncertainError> {
    let part = |imag: bool| {
        run(
            ["impedance_re", "impedance_im", "cos_angle"],
            [NON_NEGATIVE, FREE, CLOSED_UNIT],
            values,
            std_devs,
            correlation,
            || {
                let r = plane_wave_reflection_coefficient(
                    Complex::new(values[0], values[1]),
                    values[2],
                )?;
                Ok(if imag { r.im } else { r.re })
            },
            |v, _| {
                let [zr, zi, a] = *v;
                // R = N / D with N = Z a - 1, D = Z a + 1; dN = dD, so dR = 2 dN / D^2.
                let (dr, di) = (zr * a + 1.0, zi * a);
                let d2 = (dr * dr - di * di, 2.0 * dr * di);
                let n2 = d2.0 * d2.0 + d2.1 * d2.1;
                let inv = (2.0 * d2.0 / n2, -2.0 * d2.1 / n2);
                let mut g = [0.0_f64; 3];
                let tangents = [(a, 0.0), (0.0, a), (zr, zi)];
                for (gi, (tr, ti)) in g.iter_mut().zip(tangents) {
                    let re = tr * inv.0 - ti * inv.1;
                    let im = tr * inv.1 + ti * inv.0;
                    *gi = if imag { im } else { re };
                }
                Ok((g, None))
            },
        )
    };
    Ok(Complex::new(part(false)?, part(true)?))
}

/// Finds the reflection coefficient for measured inputs. Use it when each input has a standard deviation; the values have the same bits as the plain call.
///
/// The impedance is a [`Complex`] of two `Measured` parts, then `cos_angle`, in the order of [`plane_wave_reflection_coefficient`]. The result has a real and an imaginary part, each with its own standard deviation.
///
/// # How it fits
/// [`plane_wave_reflection_coefficient`] is the plain call. [`plane_wave_reflection_coefficient_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`plane_wave_reflection_coefficient_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{Complex, reflection::{plane_wave_reflection_coefficient, plane_wave_reflection_coefficient_u}, uncertain::Measured};
/// let m = |v: f64, s: f64| Measured::new(v, s).unwrap();
/// let r = plane_wave_reflection_coefficient_u(Complex::new(m(10.0, 0.5), m(-12.0, 0.5)), m(0.6, 0.01)).unwrap();
/// let plain = plane_wave_reflection_coefficient(Complex::new(10.0_f64, -12.0), 0.6).unwrap();
/// assert_eq!(r.im.value.to_bits(), plain.im.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `plane_wave_reflection_coefficient`.
/// <!-- bibliography:end -->
pub fn plane_wave_reflection_coefficient_u<T: Float + Copy>(
    impedance: Complex<Measured<T>>,
    cos_angle: Measured<T>,
) -> Result<Complex<Uncertain<T>>, UncertainError> {
    plane_wave_reflection_coefficient_propagate(
        &[
            impedance.re.value(),
            impedance.im.value(),
            cos_angle.value(),
        ],
        &[
            impedance.re.std_dev(),
            impedance.im.std_dev(),
            cos_angle.std_dev(),
        ],
        None,
    )
    .map(|p| Complex::new(p.re.output, p.im.output))
}

#[rustfmt::skip]
#[path = "generated/reflection.rs"]
mod forms;
pub use forms::*;
