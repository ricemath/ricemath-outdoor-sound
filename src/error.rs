//! The error type of every function, and the shared input and result checks.
//!
//! Design point C3 (`PLAN.md`). The checks are crate-internal. A function checks its inputs
//! first, in the order of its arguments, and computes nothing before they pass. The first
//! input that fails is the name in the error.

use core::fmt;

use crate::float::Float;

/// Why a function gave no value.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[non_exhaustive]
pub enum Error {
    /// An input is not valid: NaN, infinite, or outside its domain (for example a negative
    /// distance, a relative humidity above 100 percent, or an empty slice of band levels).
    InvalidInput {
        /// The name of the argument, as in the signature of the function.
        name: &'static str,
        /// What is wrong.
        reason: &'static str,
    },
    /// The inputs are valid, but the quantity has no finite value there (for example a ray
    /// that does not reach the distance, no shadow zone for a sound speed that rises with
    /// height, or a result above the largest value of the type).
    NoValue {
        /// Why.
        reason: &'static str,
    },
}

impl fmt::Display for Error {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::InvalidInput { name, reason } => write!(f, "invalid input {name}: {reason}"),
            Self::NoValue { reason } => write!(f, "no value: {reason}"),
        }
    }
}

impl core::error::Error for Error {}

/// The error [`Error::InvalidInput`] of the argument `name`.
pub(crate) fn invalid(name: &'static str, reason: &'static str) -> Error {
    Error::InvalidInput { name, reason }
}

/// The error [`Error::NoValue`] with a reason.
pub(crate) fn no_value(reason: &'static str) -> Error {
    Error::NoValue { reason }
}

/// Checks that `v` is finite.
pub(crate) fn check_finite<T: Float>(name: &'static str, v: T) -> Result<(), Error> {
    if v.is_finite() {
        Ok(())
    } else {
        Err(invalid(name, "must be finite"))
    }
}

/// Checks that `v` is finite and at least 0.
pub(crate) fn check_non_negative<T: Float>(name: &'static str, v: T) -> Result<(), Error> {
    check_finite(name, v)?;
    if v >= T::ZERO {
        Ok(())
    } else {
        Err(invalid(name, "must be at least 0"))
    }
}

/// Checks that `v` is finite and greater than 0.
pub(crate) fn check_positive<T: Float>(name: &'static str, v: T) -> Result<(), Error> {
    check_finite(name, v)?;
    if v > T::ZERO {
        Ok(())
    } else {
        Err(invalid(name, "must be greater than 0"))
    }
}

/// Checks that `v` is finite and `lo <= v <= hi`.
pub(crate) fn check_closed<T: Float>(name: &'static str, v: T, lo: T, hi: T) -> Result<(), Error> {
    check_finite(name, v)?;
    if v >= lo && v <= hi {
        Ok(())
    } else {
        Err(invalid(name, "must be in the stated closed range"))
    }
}

/// Returns `v` when it is finite, else [`Error::NoValue`] (design point C3: a result that is
/// infinite, for example above the largest value of the type, or NaN).
pub(crate) fn value<T: Float>(v: T) -> Result<T, Error> {
    if v.is_finite() {
        Ok(v)
    } else {
        Err(no_value("the result is not a finite value of the type"))
    }
}

#[cfg(test)]
mod tests {
    use super::{
        Error, check_closed, check_finite, check_non_negative, check_positive, no_value, value,
    };

    #[test]
    fn checks() {
        assert_eq!(check_finite("level", -1e300_f64), Ok(()));
        assert!(matches!(
            check_finite("level", f32::NAN),
            Err(Error::InvalidInput { name: "level", .. })
        ));
        assert_eq!(check_non_negative("height", 0.0_f64), Ok(()));
        assert_eq!(check_non_negative("height", -0.0_f32), Ok(()));
        for bad in [-1e-300, f64::NAN, f64::INFINITY] {
            assert!(matches!(
                check_non_negative("height", bad),
                Err(Error::InvalidInput { name: "height", .. })
            ));
        }
        assert_eq!(check_positive("distance", 1e-30_f32), Ok(()));
        assert!(matches!(
            check_positive("distance", 0.0_f64),
            Err(Error::InvalidInput {
                name: "distance",
                ..
            })
        ));
    }

    #[test]
    fn range_and_value_checks() {
        assert_eq!(check_closed("rh", 100.0_f64, 0.0, 100.0), Ok(()));
        assert_eq!(check_closed("rh", 0.0_f32, 0.0, 100.0), Ok(()));
        for bad in [-1e-9, 100.000_001, f64::NAN, f64::NEG_INFINITY] {
            assert!(check_closed("rh", bad, 0.0, 100.0).is_err());
        }
        assert_eq!(value(0.5_f64), Ok(0.5));
        assert!(matches!(value(f64::INFINITY), Err(Error::NoValue { .. })));
        assert!(value(f32::NAN).is_err());
        assert_eq!(no_value("r"), Error::NoValue { reason: "r" });
    }

    #[cfg(feature = "std")]
    #[test]
    fn errors_display() {
        let e = Error::InvalidInput {
            name: "distance",
            reason: "x",
        };
        assert_eq!(e.to_string(), "invalid input distance: x");
        assert_eq!(Error::NoValue { reason: "r" }.to_string(), "no value: r");
        let e: &dyn core::error::Error = &e;
        assert!(e.source().is_none());
    }
}
