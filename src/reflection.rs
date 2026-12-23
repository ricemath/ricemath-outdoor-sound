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
