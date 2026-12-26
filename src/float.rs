//! The float trait of the crate: the operations that the functions need, for `f32` and `f64`.
//!
//! Design point C1 (`PLAN.md`): the trait is sealed, so only `f32` and `f64` implement it.
//! Every function that is not exact in IEEE 754 arithmetic goes through the crate `libm`, so
//! a function gives the same bits on every platform.

use core::fmt::{Debug, Display};
use core::ops::{Add, Div, Mul, Neg, Sub};

mod private {
    pub trait Sealed {}
    impl Sealed for f32 {}
    impl Sealed for f64 {}
}

/// A binary floating-point type that the functions accept: `f32` or `f64`.
///
/// The trait is sealed: other crates cannot implement it.
pub trait Float:
    Copy
    + Debug
    + Display
    + PartialOrd
    + Add<Output = Self>
    + Sub<Output = Self>
    + Mul<Output = Self>
    + Div<Output = Self>
    + Neg<Output = Self>
    + private::Sealed
    + num_core::measured::MeasuredFloat
{
    /// 0.
    const ZERO: Self;
    /// 1.
    const ONE: Self;
    /// 2.
    const TWO: Self;
    /// 1/2.
    const HALF: Self;
    /// 10.
    const TEN: Self;
    /// The circle constant pi.
    const PI: Self;
    /// The natural logarithm of 10.
    const LN_10: Self;
    /// A quiet NaN.
    const NAN: Self;
    /// Positive infinity.
    const INFINITY: Self;
    /// Negative infinity.
    const NEG_INFINITY: Self;
    /// The machine epsilon (the distance from 1 to the next larger value).
    const EPSILON: Self;
    /// The largest finite value.
    const MAX: Self;
    /// The smallest positive normal value.
    const MIN_POSITIVE: Self;
    /// The number of significand bits, the hidden bit included (24 or 53).
    const MANTISSA_DIGITS: u32;

    /// The value nearest to `v`. Use it to convert a constant to the chosen float type.
    ///
    /// # How it fits
    /// [`Float::to_f64`] converts in the other direction. Read about [Floating-point arithmetic](https://en.wikipedia.org/wiki/Floating-point_arithmetic).
    fn from_f64(v: f64) -> Self;
    /// The value as `f64` (exact). Use it to inspect a generic float as an f64.
    ///
    /// # How it fits
    /// [`Float::from_f64`] converts in the other direction. Read about [Floating-point arithmetic](https://en.wikipedia.org/wiki/Floating-point_arithmetic).
    fn to_f64(self) -> f64;
    /// The absolute value. Use it when only the size of a signed value matters.
    ///
    /// # How it fits
    /// [`Float::hypot`] finds the size of a pair of perpendicular components. Read about [Absolute value](https://en.wikipedia.org/wiki/Absolute_value).
    #[must_use]
    fn abs(self) -> Self;
    /// The smaller of two values (`other` when `self` is NaN). Use it to select a lower value or bound a result from above.
    ///
    /// # How it fits
    /// [`Float::max`] selects the larger value instead. Read about [Maxima and minima](https://en.wikipedia.org/wiki/Maxima_and_minima).
    #[must_use]
    fn min(self, other: Self) -> Self;
    /// The larger of two values (`other` when `self` is NaN). Use it to select a higher value or bound a result from below.
    ///
    /// # How it fits
    /// [`Float::min`] selects the smaller value instead. Read about [Maxima and minima](https://en.wikipedia.org/wiki/Maxima_and_minima).
    #[must_use]
    fn max(self, other: Self) -> Self;
    /// The square root (libm). Use it to recover a length from its square.
    ///
    /// # How it fits
    /// [`Float::hypot`] avoids forming squares when finding a distance. Read about [Square root](https://en.wikipedia.org/wiki/Square_root).
    #[must_use]
    fn sqrt(self) -> Self;
    /// `e` raised to the power `self` (libm). Use it to turn a natural logarithm back into a ratio.
    ///
    /// # How it fits
    /// [`Float::ln`] reverses this transformation for finite positive results. Read about [Exponential function](https://en.wikipedia.org/wiki/Exponential_function).
    #[must_use]
    fn exp(self) -> Self;
    /// `exp(self) - 1`, exact also for small `self` (libm). Use it when subtracting one after exponentiation would lose small changes.
    ///
    /// # How it fits
    /// [`Float::exp`] computes the exponential without subtracting one. Read about [Exponential function](https://en.wikipedia.org/wiki/Exponential_function).
    #[must_use]
    fn exp_m1(self) -> Self;
    /// The natural logarithm (libm). Use it to express a ratio on a natural logarithmic scale.
    ///
    /// # How it fits
    /// [`Float::exp`] reverses this transformation within the representable range. Read about [Logarithm](https://en.wikipedia.org/wiki/Logarithm).
    #[must_use]
    fn ln(self) -> Self;
    /// `ln(1 + self)`, exact also for small `self` (libm). Use it when adding a small change before taking a logarithm would lose detail.
    ///
    /// # How it fits
    /// [`Float::ln`] takes the logarithm of its input without adding one. Read about [Logarithm](https://en.wikipedia.org/wiki/Logarithm).
    #[must_use]
    fn ln_1p(self) -> Self;
    /// The base-10 logarithm (libm). Use it to put a power ratio on a decimal logarithmic scale.
    ///
    /// # How it fits
    /// [`Float::exp10`] reverses this transformation within the representable range. Read about [Logarithm](https://en.wikipedia.org/wiki/Logarithm).
    #[must_use]
    fn log10(self) -> Self;
    /// 10 raised to the power `self` (libm). Use it to recover a ratio from a decimal logarithm.
    ///
    /// # How it fits
    /// [`Float::log10`] reverses this transformation for finite positive results. Read about [Exponential function](https://en.wikipedia.org/wiki/Exponential_function).
    #[must_use]
    fn exp10(self) -> Self;
    /// `self` raised to the power `y` (libm). Use it for a power with a noninteger exponent.
    ///
    /// # How it fits
    /// [`Float::exp`] uses a fixed natural base instead of the caller's base. Read about [Exponentiation](https://en.wikipedia.org/wiki/Exponentiation).
    #[must_use]
    fn powf(self, y: Self) -> Self;
    /// The sine (libm; radians). Use it to find the vertical part of a direction measured from horizontal.
    ///
    /// # How it fits
    /// [`Float::cos`] gives the other component of the same direction. Read about [Trigonometric functions](https://en.wikipedia.org/wiki/Trigonometric_functions).
    #[must_use]
    fn sin(self) -> Self;
    /// The cosine (libm; radians). Use it to find the horizontal part of a direction measured from horizontal.
    ///
    /// # How it fits
    /// [`Float::sin`] gives the other component of the same direction. Read about [Trigonometric functions](https://en.wikipedia.org/wiki/Trigonometric_functions).
    #[must_use]
    fn cos(self) -> Self;
    /// The hyperbolic tangent (libm). Use it for the smooth saturation term in the barrier approximation.
    ///
    /// # How it fits
    /// Used by [`crate::kurze_anderson_attenuation`] for its barrier approximation. Read about [Hyperbolic functions](https://en.wikipedia.org/wiki/Hyperbolic_functions).
    #[must_use]
    fn tanh(self) -> Self;
    /// The angle of the point `(other, self)` in radians, in `[-pi, pi]` (libm `atan2`). Use it to recover a direction while keeping its quadrant.
    ///
    /// # How it fits
    /// [`Float::sin`] gives the vertical component of the returned direction. Read about [Atan2](https://en.wikipedia.org/wiki/Atan2).
    #[must_use]
    fn atan2(self, other: Self) -> Self;
    /// `sqrt(self^2 + other^2)` without overflow or underflow of the squares (libm). Use it to compute a distance from perpendicular components.
    ///
    /// # How it fits
    /// [`Float::sqrt`] takes a square root when the squared value is already known. Read about [Hypotenuse](https://en.wikipedia.org/wiki/Hypotenuse).
    #[must_use]
    fn hypot(self, other: Self) -> Self;
    /// True for NaN. Use it to detect a missing or undefined floating-point result.
    ///
    /// # How it fits
    /// [`Float::is_finite`] also rejects infinities. Read about [NaN](https://en.wikipedia.org/wiki/NaN).
    fn is_nan(self) -> bool;
    /// True when the value is neither infinite nor NaN. Use it to reject infinities and undefined values before a calculation.
    ///
    /// # How it fits
    /// [`Float::is_nan`] distinguishes an undefined value from infinity. Read about [Floating-point arithmetic](https://en.wikipedia.org/wiki/Floating-point_arithmetic).
    fn is_finite(self) -> bool;
}

macro_rules! impl_common {
    ($t:ty, $bits:ty, $consts:ident) => {
        const ZERO: Self = 0.0;
        const ONE: Self = 1.0;
        const TWO: Self = 2.0;
        const HALF: Self = 0.5;
        const TEN: Self = 10.0;
        const PI: Self = core::$consts::consts::PI;
        const LN_10: Self = core::$consts::consts::LN_10;
        const NAN: Self = <$t>::NAN;
        const INFINITY: Self = <$t>::INFINITY;
        const NEG_INFINITY: Self = <$t>::NEG_INFINITY;
        const EPSILON: Self = <$t>::EPSILON;
        const MAX: Self = <$t>::MAX;
        const MIN_POSITIVE: Self = <$t>::MIN_POSITIVE;
        const MANTISSA_DIGITS: u32 = <$t>::MANTISSA_DIGITS;

        #[inline]
        fn abs(self) -> Self {
            <$t>::from_bits(self.to_bits() & !(1 << (<$bits>::BITS - 1)))
        }
        #[inline]
        fn min(self, other: Self) -> Self {
            if self < other { self } else { other }
        }
        #[inline]
        fn max(self, other: Self) -> Self {
            if self > other { self } else { other }
        }
        #[inline]
        fn is_nan(self) -> bool {
            <$t>::is_nan(self)
        }
        #[inline]
        fn is_finite(self) -> bool {
            <$t>::is_finite(self)
        }
    };
}

macro_rules! impl_libm {
    ($sqrt:path, $exp:path, $expm1:path, $ln:path, $ln1p:path, $log10:path, $exp10:path,
     $pow:path, $sin:path, $cos:path, $tanh:path, $atan2:path, $hypot:path) => {
        #[inline]
        fn sqrt(self) -> Self {
            $sqrt(self)
        }
        #[inline]
        fn exp(self) -> Self {
            $exp(self)
        }
        #[inline]
        fn exp_m1(self) -> Self {
            $expm1(self)
        }
        #[inline]
        fn ln(self) -> Self {
            $ln(self)
        }
        #[inline]
        fn ln_1p(self) -> Self {
            $ln1p(self)
        }
        #[inline]
        fn log10(self) -> Self {
            $log10(self)
        }
        #[inline]
        fn exp10(self) -> Self {
            $exp10(self)
        }
        #[inline]
        fn powf(self, y: Self) -> Self {
            $pow(self, y)
        }
        #[inline]
        fn sin(self) -> Self {
            $sin(self)
        }
        #[inline]
        fn cos(self) -> Self {
            $cos(self)
        }
        #[inline]
        fn tanh(self) -> Self {
            $tanh(self)
        }
        #[inline]
        fn atan2(self, other: Self) -> Self {
            $atan2(self, other)
        }
        #[inline]
        fn hypot(self, other: Self) -> Self {
            $hypot(self, other)
        }
    };
}

impl Float for f32 {
    impl_common!(f32, u32, f32);
    impl_libm!(
        libm::sqrtf,
        libm::expf,
        libm::expm1f,
        libm::logf,
        libm::log1pf,
        libm::log10f,
        libm::exp10f,
        libm::powf,
        libm::sinf,
        libm::cosf,
        libm::tanhf,
        libm::atan2f,
        libm::hypotf
    );

    #[inline]
    #[expect(
        clippy::cast_possible_truncation,
        reason = "the rounding of f64 to the nearest f32 is the purpose of this function"
    )]
    fn from_f64(v: f64) -> Self {
        v as f32
    }
    #[inline]
    fn to_f64(self) -> f64 {
        f64::from(self)
    }
}

impl Float for f64 {
    impl_common!(f64, u64, f64);
    impl_libm!(
        libm::sqrt,
        libm::exp,
        libm::expm1,
        libm::log,
        libm::log1p,
        libm::log10,
        libm::exp10,
        libm::pow,
        libm::sin,
        libm::cos,
        libm::tanh,
        libm::atan2,
        libm::hypot
    );

    #[inline]
    fn from_f64(v: f64) -> Self {
        v
    }
    #[inline]
    fn to_f64(self) -> f64 {
        self
    }
}

#[cfg(test)]
mod tests {
    use super::Float;

    fn same<T: Float>(a: T, b: T) -> bool {
        a.to_f64().to_bits() == b.to_f64().to_bits()
    }

    #[test]
    fn libm_functions_are_used() {
        assert!(same(Float::sqrt(4.0_f64), 2.0));
        assert!(same(Float::sqrt(9.0_f32), 3.0));
        assert!(same(Float::ln(1.0_f64), 0.0));
        assert!(same(Float::exp(0.0_f32), 1.0));
        assert!(same(Float::exp_m1(0.0_f64), 0.0));
        assert!(same(Float::ln_1p(0.0_f64), 0.0));
        assert!(same(Float::log10(1000.0_f64), 3.0));
        assert!(same(Float::exp10(2.0_f32), 100.0));
        assert!(same(Float::powf(2.0_f64, 10.0), 1024.0));
    }

    #[test]
    fn libm_functions_are_used_more() {
        assert!(same(Float::sin(0.0_f64), 0.0));
        assert!(same(Float::cos(0.0_f32), 1.0));
        assert!(same(Float::tanh(0.0_f64), 0.0));
        assert!(same(Float::atan2(0.0_f32, 1.0), 0.0));
        assert!(same(
            Float::atan2(1.0_f64, 0.0),
            core::f64::consts::FRAC_PI_2
        ));
        assert!(same(Float::hypot(3.0_f64, 4.0), 5.0));
        assert!(Float::is_finite(Float::hypot(3e30_f32, 4e30)));
        assert!(same(Float::abs(-0.0_f64), 0.0));
        assert!(same(Float::abs(-2.5_f32), 2.5));
    }

    #[test]
    fn conversions_constants_and_flags() {
        assert!(same(<f32 as Float>::from_f64(0.1), 0.1_f32));
        assert!(same(<f64 as Float>::from_f64(0.25), 0.25));
        assert!(same(Float::to_f64(0.5_f32), 0.5));
        assert!(Float::is_nan(<f32 as Float>::NAN));
        assert!(!Float::is_finite(<f64 as Float>::INFINITY));
        assert!(!Float::is_finite(<f32 as Float>::NEG_INFINITY));
        assert_eq!(<f64 as Float>::MANTISSA_DIGITS, 53);
        assert_eq!(<f32 as Float>::MANTISSA_DIGITS, 24);
    }

    #[test]
    fn constants() {
        assert!(same(<f64 as Float>::TWO * <f64 as Float>::HALF, 1.0));
        assert!(same(<f64 as Float>::TEN, 10.0));
        assert!(same(<f64 as Float>::PI, core::f64::consts::PI));
        assert!(same(<f32 as Float>::LN_10, core::f32::consts::LN_10));
        assert!(same(<f32 as Float>::MAX, f32::MAX));
        assert!(same(<f64 as Float>::MIN_POSITIVE, f64::MIN_POSITIVE));
        assert!(same(<f64 as Float>::EPSILON, f64::EPSILON));
        assert!(same(<f32 as Float>::ZERO + <f32 as Float>::ONE, 1.0));
        assert!(same(Float::min(1.0_f64, 2.0), 1.0));
        assert!(same(Float::max(1.0_f32, 2.0), 2.0));
    }
}
