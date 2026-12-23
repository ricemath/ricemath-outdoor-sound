//! Numbers with an uncertainty for the `_u` and `_propagate` calls.
//!
//! A [`Measured`] number holds a value and a standard deviation. A `_u` function takes one
//! `Measured` for each real input, in the order of the plain function, and gives an
//! [`Uncertain`] result. A `_propagate` function takes arrays of values and standard
//! deviations and an optional correlation matrix, and gives a [`Propagated`] result with the
//! full gradient. The plain calls do not change. The output variance is
//! `sum over i and j of g[i] g[j] u[i] u[j] r[i][j]`.
//!
//! A warning `near_limit` says that the nominal value plus or minus 2 standard deviations of
//! an input leaves the range of that input, or that the nominal point is near a corner of the
//! formula. The result is complete. At a corner (the value is continuous, the slope changes)
//! the standard deviation is the largest one that the full gradient of each side gives.
//! The `f32` forms calculate in `f64` and round once at the end.

use core::fmt;

use crate::error::Error;
use crate::float::Float;

/// A value with a standard deviation. The fields are private; `new` checks the standard deviation.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Measured<T> {
    value: T,
    std_dev: T,
}

impl<T: Float> Measured<T> {
    /// Makes a measured number. Use it for an input that has a standard deviation. The
    /// value is not checked here: the function that gets it checks its range.
    ///
    /// # Errors
    /// [`UncertainError::BadStdDev`] when `std_dev` is negative, infinite or NaN.
    pub fn new(value: T, std_dev: T) -> Result<Self, UncertainError> {
        if std_dev.is_finite() && std_dev >= T::ZERO {
            Ok(Self { value, std_dev })
        } else {
            Err(UncertainError::BadStdDev { input: "" })
        }
    }

    /// Makes an exact number (standard deviation 0). Use it for an input without uncertainty.
    #[must_use]
    pub fn exact(value: T) -> Self {
        Self {
            value,
            std_dev: T::ZERO,
        }
    }

    /// The value.
    #[must_use]
    pub fn value(&self) -> T {
        self.value
    }

    /// The standard deviation.
    #[must_use]
    pub fn std_dev(&self) -> T {
        self.std_dev
    }
}

/// The kind of a warning.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum WarningKind {
    /// The nominal value plus or minus 2 standard deviations of an input leaves its range, or
    /// the nominal point is near a corner of the formula.
    NearLimit,
}

/// A warning that names an input.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Warning {
    /// The kind of the warning.
    pub kind: WarningKind,
    /// The name of the input.
    pub input: &'static str,
}

impl fmt::Display for Warning {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self.kind {
            WarningKind::NearLimit => write!(f, "near_limit: {}", self.input),
        }
    }
}

/// A result with a standard deviation and an optional warning.
#[must_use]
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Uncertain<T> {
    /// The value; the same bits as the plain result.
    pub value: T,
    /// The standard deviation of the value.
    pub std_dev: T,
    /// A warning, or none.
    pub warning: Option<Warning>,
}

impl<T: fmt::Display> fmt::Display for Uncertain<T> {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "{} +/- {}", self.value, self.std_dev)?;
        if let Some(w) = &self.warning {
            write!(f, " (warning: {w})")?;
        }
        Ok(())
    }
}

/// An output that has no correct standard deviation, with the reason.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct Unavailable {
    /// The reason.
    pub reason: &'static str,
}

impl fmt::Display for Unavailable {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        write!(f, "unavailable: {}", self.reason)
    }
}

/// One output of a function with more outputs.
pub type Field<T> = Result<Uncertain<T>, Unavailable>;

/// The error of an uncertain call.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
#[non_exhaustive]
pub enum UncertainError {
    /// A standard deviation is negative, infinite or NaN.
    BadStdDev {
        /// The name of the input; empty when not known.
        input: &'static str,
    },
    /// The correlation matrix is not valid.
    BadCorrelation {
        /// What is wrong.
        reason: &'static str,
    },
    /// The only output is unavailable.
    Unavailable(Unavailable),
    /// The plain call gave this error.
    Plain(Error),
}

impl fmt::Display for UncertainError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::BadStdDev { input } if input.is_empty() => {
                write!(f, "std_dev is negative, infinite or NaN")
            }
            Self::BadStdDev { input } => {
                write!(f, "std_dev of input `{input}` is negative, infinite or NaN")
            }
            Self::BadCorrelation { reason } => write!(f, "correlation matrix {reason}"),
            Self::Unavailable(u) => write!(f, "{u}"),
            Self::Plain(e) => write!(f, "{e}"),
        }
    }
}

impl core::error::Error for UncertainError {}

impl From<Error> for UncertainError {
    fn from(e: Error) -> Self {
        Self::Plain(e)
    }
}

/// The result of a `_propagate` call with one output.
#[derive(Debug, Clone, Copy, PartialEq)]
pub struct Propagated<T, const N: usize> {
    /// The output with its standard deviation.
    pub output: Uncertain<T>,
    /// The partial derivative of the output for each input, also of an exact input.
    pub gradient: [T; N],
}

/// The range of an input, for the warning.
#[derive(Clone, Copy)]
pub(crate) struct Limit {
    lo: f64,
    lo_closed: bool,
    hi: f64,
    hi_closed: bool,
}

pub(crate) const POSITIVE: Limit = Limit {
    lo: 0.0,
    lo_closed: false,
    hi: f64::INFINITY,
    hi_closed: false,
};
pub(crate) const FREE: Limit = Limit {
    lo: f64::NEG_INFINITY,
    lo_closed: false,
    hi: f64::INFINITY,
    hi_closed: false,
};
pub(crate) const NON_NEGATIVE: Limit = Limit {
    lo: 0.0,
    lo_closed: true,
    hi: f64::INFINITY,
    hi_closed: false,
};
pub(crate) const PERCENT: Limit = Limit {
    lo: 0.0,
    lo_closed: true,
    hi: 100.0,
    hi_closed: true,
};
pub(crate) const UNIT_HALF_OPEN: Limit = Limit {
    lo: 0.0,
    lo_closed: false,
    hi: 1.0,
    hi_closed: true,
};

impl Limit {
    fn left_by(&self, v: f64, sd: f64) -> bool {
        let a = v - 2.0 * sd;
        let b = v + 2.0 * sd;
        (if self.lo_closed {
            a < self.lo
        } else {
            a <= self.lo
        }) || (if self.hi_closed {
            b > self.hi
        } else {
            b >= self.hi
        })
    }
}

/// Standard deviations and correlations in `f64`.
pub(crate) struct Ctx<const N: usize> {
    pub(crate) u: [f64; N],
    r: [[f64; N]; N],
}

impl<const N: usize> Ctx<N> {
    /// The standard deviation of the linear form with gradient `g`.
    pub(crate) fn std(&self, g: &[f64; N]) -> f64 {
        let mut var = 0.0;
        for i in 0..N {
            for j in 0..N {
                var += g[i] * g[j] * self.u[i] * self.u[j] * self.r[i][j];
            }
        }
        if var > 0.0 { libm::sqrt(var) } else { 0.0 }
    }
}

fn check_correlation<const N: usize>(r: &[[f64; N]; N]) -> Result<(), UncertainError> {
    let bad = |reason| Err(UncertainError::BadCorrelation { reason });
    for i in 0..N {
        for j in 0..N {
            if !r[i][j].is_finite() || r[i][j].abs() > 1.0 {
                return bad("has an entry that is not finite or not in [-1, 1]");
            }
            if r[i][j] != r[j][i] {
                return bad("is not symmetric");
            }
        }
        if r[i][i] != 1.0 {
            return bad("has a diagonal other than 1");
        }
    }
    // Cholesky with a tolerance: a negative pivot means that the matrix is not semidefinite.
    let mut l = [[0.0_f64; N]; N];
    for j in 0..N {
        let mut s = r[j][j];
        for k in 0..j {
            s -= l[j][k] * l[j][k];
        }
        if s < -1e-12 {
            return bad("is not positive semidefinite");
        }
        let d = if s > 1e-12 { libm::sqrt(s) } else { 0.0 };
        l[j][j] = d;
        for i in (j + 1)..N {
            let mut t = r[i][j];
            for k in 0..j {
                t -= l[i][k] * l[j][k];
            }
            if d > 0.0 {
                l[i][j] = t / d;
            } else if t.abs() > 1e-9 {
                return bad("is not positive semidefinite");
            }
        }
    }
    Ok(())
}

/// Corner handling at a seam where the value is continuous and the slope changes.
///
/// `sides` are the full gradients of the two sides, `active` the side of the plain call,
/// `q` the quantity that decides the branch and `gq` its gradient, `step` the step of the
/// value across the seam. Returns the gradient to use and, near the seam, the input that
/// moves `q` most.
pub(crate) fn corner<const N: usize>(
    ctx: &Ctx<N>,
    sides: [[f64; N]; 2],
    active: usize,
    q: f64,
    gq: &[f64; N],
    step: f64,
) -> Result<([f64; N], Option<usize>), Unavailable> {
    let sd_q = ctx.std(gq);
    if !(sd_q > 0.0 && q.abs() <= 2.0 * sd_q) {
        return Ok((sides[active], None));
    }
    let (s0, s1) = (ctx.std(&sides[0]), ctx.std(&sides[1]));
    let (k, u) = if s1 > s0 { (1, s1) } else { (0, s0) };
    if step > 0.01 * u {
        return Err(Unavailable {
            reason: "the value jumps at the seam",
        });
    }
    let scale = if u > 0.0 { (u + step) / u } else { 1.0 };
    let mut g = sides[k];
    for x in &mut g {
        *x *= scale;
    }
    let mut idx = 0;
    let mut best = -1.0;
    for i in 0..N {
        let m = (gq[i] * ctx.u[i]).abs();
        if m > best {
            best = m;
            idx = i;
        }
    }
    Ok((g, Some(idx)))
}

/// The common part of every `_propagate` function.
#[allow(clippy::too_many_arguments)]
pub(crate) fn run<T: Float, const N: usize, F>(
    names: [&'static str; N],
    limits: [Limit; N],
    values: &[T; N],
    std_devs: &[T; N],
    correlation: Option<&[[T; N]; N]>,
    plain: impl FnOnce() -> Result<T, Error>,
    model: F,
) -> Result<Propagated<T, N>, UncertainError>
where
    F: FnOnce(&[f64; N], &Ctx<N>) -> Result<([f64; N], Option<usize>), Unavailable>,
{
    let mut u = [0.0_f64; N];
    for i in 0..N {
        let s = std_devs[i];
        if !(s.is_finite() && s >= T::ZERO) {
            return Err(UncertainError::BadStdDev { input: names[i] });
        }
        u[i] = s.to_f64();
    }
    let mut r = [[0.0_f64; N]; N];
    for i in 0..N {
        for j in 0..N {
            r[i][j] = match correlation {
                Some(c) => c[i][j].to_f64(),
                None if i == j => 1.0,
                None => 0.0,
            };
        }
    }
    if correlation.is_some() {
        check_correlation(&r)?;
    }
    let value = plain()?;
    let mut v = [0.0_f64; N];
    for i in 0..N {
        v[i] = values[i].to_f64();
    }
    let ctx = Ctx { u, r };
    let (grad, seam) = model(&v, &ctx).map_err(UncertainError::Unavailable)?;
    let sd = ctx.std(&grad);
    if !sd.is_finite() || grad.iter().any(|g| !g.is_finite()) {
        return Err(UncertainError::Unavailable(Unavailable {
            reason: "the std_dev or the gradient is not finite",
        }));
    }
    let mut warning = None;
    for i in 0..N {
        if limits[i].left_by(v[i], u[i]) {
            warning = Some(Warning {
                kind: WarningKind::NearLimit,
                input: names[i],
            });
            break;
        }
    }
    if warning.is_none() {
        if let Some(i) = seam {
            warning = Some(Warning {
                kind: WarningKind::NearLimit,
                input: names[i],
            });
        }
    }
    let mut gradient = [T::ZERO; N];
    for i in 0..N {
        gradient[i] = T::from_f64(grad[i]);
    }
    Ok(Propagated {
        output: Uncertain {
            value,
            std_dev: T::from_f64(sd),
            warning,
        },
        gradient,
    })
}

#[cfg(test)]
mod tests {
    use super::{Measured, Unavailable, Uncertain, UncertainError, Warning, WarningKind};

    #[test]
    fn measured_checks_the_std_dev() {
        assert!(Measured::new(1.0_f64, 0.0).is_ok());
        for bad in [-1.0, f64::NAN, f64::INFINITY] {
            assert_eq!(
                Measured::new(1.0_f64, bad),
                Err(UncertainError::BadStdDev { input: "" })
            );
        }
        assert_eq!(Measured::exact(2.0_f32).std_dev(), 0.0);
    }

    #[test]
    fn display_forms() {
        let u = Uncertain {
            value: 1.5_f64,
            std_dev: 0.25,
            warning: Some(Warning {
                kind: WarningKind::NearLimit,
                input: "distance",
            }),
        };
        assert_eq!(
            format!("{u}"),
            "1.5 +/- 0.25 (warning: near_limit: distance)"
        );
        assert_eq!(
            format!(
                "{}",
                UncertainError::Unavailable(Unavailable { reason: "x" })
            ),
            "unavailable: x"
        );
        assert_eq!(
            format!("{}", UncertainError::BadStdDev { input: "t" }),
            "std_dev of input `t` is negative, infinite or NaN"
        );
    }
}
