//! The shared types of the function modules: a complex number for impedances and reflection
//! coefficients.
//!
//! Design point C5 (`PLAN.md`). The seed defines it, so that the function rows and the crate
//! root share one definition. The type holds data only: each function does its complex
//! arithmetic by the steps of its module doc (for example Smith's division), so that the
//! tolerance factors of the fixtures hold for the stated operation order.

/// A complex number `re + i im`.
///
/// Time convention of the crate: a harmonic quantity is the real part of `A exp(+i omega t)`,
/// so a wave that travels the distance `r` has the factor `exp(-i k r)`, and a passive ground
/// impedance has a negative imaginary part.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Complex<T> {
    /// The real part.
    pub re: T,
    /// The imaginary part.
    pub im: T,
}

impl<T> Complex<T> {
    /// Builds a complex number from its real and imaginary parts. Use it to supply a known impedance or reflection coefficient.
    /// The complex number `re + i im`.
    /// # How it fits
    /// Builds inputs for [`crate::plane_wave_reflection_coefficient`] and [`crate::two_ray_excess_attenuation`].
    /// Read about [Complex number](https://en.wikipedia.org/wiki/Complex_number).
    ///
    #[must_use]
    pub const fn new(re: T, im: T) -> Self {
        Self { re, im }
    }
}

#[cfg(test)]
mod tests {
    use super::Complex;

    #[test]
    fn parts() {
        let z = Complex::new(1.5_f64, -2.0);
        assert!(z.re.to_bits() == 1.5_f64.to_bits() && z.im.to_bits() == (-2.0_f64).to_bits());
        assert_eq!(z, Complex { re: 1.5, im: -2.0 });
        let w = z;
        assert_eq!(w, z);
    }
}
