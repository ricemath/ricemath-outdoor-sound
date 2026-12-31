//! Refraction in a linear sound speed profile `c(z) = c0 + g z` above flat ground: the radius
//! of curvature of a ray, the height of a ray at a horizontal distance, and the distance to the
//! shadow zone for a sound speed that decreases with height.
//!
//! Implemented for row `LINEAR-PROFILE-REFRACTION`; validated by `tests/refraction.rs`
//! and specified in `spec/refraction.yaml`.
//!
//! Functions (the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn ray_radius_of_curvature<T: Float>(sound_speed: T, gradient: T, launch_angle: T) -> Result<T, Error>
//! pub fn ray_height<T: Float>(sound_speed: T, gradient: T, launch_angle: T, distance: T) -> Result<T, Error>
//! pub fn shadow_zone_distance<T: Float>(source_height: T, receiver_height: T, sound_speed: T, gradient: T) -> Result<T, Error>
//! ```
//!
//! Model: `c0` is the sound speed at the ground (or at the source for a ray), `g` the
//! gradient (per second; positive: downward refraction, negative: upward refraction), the
//! launch angle `theta` in radians above the horizontal, `|theta| < pi / 2`. By Snell's law
//! `cos(theta) / c` is constant on a ray, so a ray is an arc of a circle of radius
//! `R = c0 / (|g| cos theta)` with its centre at the height `-c0 / g` where `c = 0`. The
//! height at the horizontal distance `x` from the launch point, in a form with no
//! cancellation for a small gradient (`g = 0` gives `x tan theta`):
//!
//! ```text
//! a = g cos(theta) / c0;   t = a x - sin(theta)
//! z(x) = x (2 sin(theta) - a x) / (cos(theta) + sqrt(1 - t^2))
//! ```
//!
//! For `g < 0` the ray that touches the ground has its centre at `H = c0 / |g|`; the shadow
//! zone begins at `x = sqrt(hs (2H - hs)) + sqrt(hr (2H - hr))`.
//!
//! Inputs, checked first in the order of the arguments: `sound_speed` finite and greater than
//! 0 (`crate::error::check_positive`); `gradient` finite (`check_finite`); `launch_angle`
//! finite with `|launch_angle| < T::PI * T::HALF`, else `Error::InvalidInput`
//! `"launch_angle"`; `distance`, `source_height` and `receiver_height` finite and at least 0
//! (`check_non_negative`). `Error::NoValue`: `g = 0` for the radius (a straight ray); `1 - t^2
//! < 0` for the height (the ray turns vertical before the distance); `g >= 0` (no shadow
//! zone), or a height at or above `H`, for the shadow zone; a result that is not finite.
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! ray_radius_of_curvature:  c0 / (|g| cos(theta))
//! ray_height:   s = sin(theta);  c = cos(theta);  a = (g c) / c0;  t = a x - s
//!               q = (1 - t) (1 + t);   q < 0: NoValue
//!               (x (2 s - a x)) / (c + sqrt(q))
//! shadow_zone_distance:  hh = c0 / (-g)
//!               sqrt(hs) sqrt(2 hh - hs) + sqrt(hr) sqrt(2 hh - hr)
//! ```
//!
//! The textbook form `zc + sqrt(R^2 - (x - xc)^2)` cancels for a small gradient: the fixture
//! rows with `g = 0.1` and `g = 1e-9` reject it.

use crate::error::{
    Error, check_finite, check_non_negative, check_positive, invalid, no_value, value,
};
use crate::float::Float;

/// Finds how tightly a sound path curves when sound speed changes steadily with height. Use it to inspect the circular-ray model.
/// Returns the circular ray radius `c0 / (|g| cos(theta))`, in metres.
///
/// `sound_speed` is finite and positive, in m/s; `gradient` is finite, in 1/s;
/// `launch_angle` is finite, in radians, with absolute value less than pi/2.
///
/// # How it fits
/// Use [`crate::ray_height`] to find a point on the corresponding path.
/// Read about [Refraction](https://en.wikipedia.org/wiki/Refraction).
///
/// # Errors
///
/// Returns [`Error::InvalidInput`] for an invalid input, checked in argument order.
/// Returns [`Error::NoValue`] for a zero gradient or a nonfinite result.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::refraction::ray_radius_of_curvature;
/// let radius = ray_radius_of_curvature(340.0_f64, 0.1, 0.0).unwrap();
/// assert!((radius - 3400.0).abs() < 1e-10);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/refraction.md#ray_radius_of_curvature`.
/// <!-- bibliography:end -->
pub fn ray_radius_of_curvature<T: Float>(
    sound_speed: T,
    gradient: T,
    launch_angle: T,
) -> Result<T, Error> {
    check_positive("sound_speed", sound_speed)?;
    check_finite("gradient", gradient)?;
    check_launch_angle(launch_angle)?;
    if gradient == T::ZERO {
        return Err(no_value("a straight ray has no finite radius"));
    }
    value(sound_speed / (gradient.abs() * launch_angle.cos()))
}

/// Finds the height of a sound path at a horizontal distance from its start. Use it to trace sound through a linear sound-speed profile.
/// Returns the ray height relative to its launch point, in metres.
///
/// With `s = sin(theta)`, `c = cos(theta)`, `a = g c / c0`, and `t = a x - s`,
/// the height is `x (2 s - a x) / (c + sqrt((1 - t) (1 + t)))`.
/// This form avoids cancellation for a small gradient.
/// `sound_speed` is finite and positive, in m/s; `gradient` is finite, in 1/s;
/// `launch_angle` is finite, in radians, with absolute value less than pi/2;
/// `distance` is finite and nonnegative, in metres.
///
/// # How it fits
/// Shares the profile of [`crate::ray_radius_of_curvature`]; [`crate::shadow_zone_distance`] checks the reach of upward-bending rays.
/// Read about [Refraction](https://en.wikipedia.org/wiki/Refraction).
///
/// # Errors
///
/// Returns [`Error::InvalidInput`] for an invalid input, checked in argument order.
/// Returns [`Error::NoValue`] if the ray turns vertical before the distance or
/// the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::refraction::ray_height;
/// let height = ray_height(340.0_f64, 0.0, 0.0, 100.0).unwrap();
/// assert_eq!(height.to_bits(), 0.0_f64.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/refraction.md#ray_height`.
/// <!-- bibliography:end -->
pub fn ray_height<T: Float>(
    sound_speed: T,
    gradient: T,
    launch_angle: T,
    distance: T,
) -> Result<T, Error> {
    check_positive("sound_speed", sound_speed)?;
    check_finite("gradient", gradient)?;
    check_launch_angle(launch_angle)?;
    check_non_negative("distance", distance)?;
    let s = launch_angle.sin();
    let c = launch_angle.cos();
    let a = (gradient * c) / sound_speed;
    let t = a * distance - s;
    let q = (T::ONE - t) * (T::ONE + t);
    if q < T::ZERO
        || (q == T::ZERO
            && s == T::ZERO
            && horizontal_distance_exceeds_radius(gradient.abs(), distance, sound_speed))
    {
        return Err(no_value("the ray turns vertical before the distance"));
    }
    value((distance * (T::TWO * s - a * distance)) / (c + q.sqrt()))
}

/// Compares the exact product `g x` with `c0` when the height discriminant rounds to zero.
fn horizontal_distance_exceeds_radius<T: Float>(gradient: T, distance: T, speed: T) -> bool {
    // Normalize by powers of two so splitting and partial products cannot overflow
    // or underflow, even when the original inputs span the type's exponent range.
    let (g, ge) = normalized(gradient);
    let (x, xe) = normalized(distance);
    let (mut c, mut ce) = normalized(speed);
    let exponent = ge + xe;
    if exponent > ce {
        return true;
    }
    if exponent < ce - 1 {
        return false;
    }
    if exponent < ce {
        c = c * T::TWO;
        ce -= 1;
    }
    debug_assert_eq!(exponent, ce);
    let product = g * x;
    if product != c {
        return product > c;
    }
    // Each high part has at most half the significand bits. The partial products
    // recover the rounding residual when the rounded product equals the speed.
    let splitter = T::from_f64(if T::MANTISSA_DIGITS == 24 {
        4097.0
    } else {
        134_217_729.0
    });
    let gs = splitter * g;
    let gh = gs - (gs - g);
    let gl = g - gh;
    let xs = splitter * x;
    let xh = xs - (xs - x);
    let xl = x - xh;
    (((gh * xh - product) + gh * xl) + gl * xh) + gl * xl > T::ZERO
}

/// Returns a positive finite value's significand in `[1, 2)` and binary exponent.
fn normalized<T: Float>(mut value: T) -> (T, i32) {
    let mut exponent = 0;
    while value >= T::TWO {
        value = value * T::HALF;
        exponent += 1;
    }
    while value < T::ONE {
        value = value * T::TWO;
        exponent -= 1;
    }
    (value, exponent)
}

/// Finds where direct rays stop reaching the receiver in an upward-bending model. Use it to locate the start of the shadow zone.
/// Returns the start distance of the shadow zone for upward refraction, in metres.
///
/// For `H = c0 / (-g)`, the distance is
/// `sqrt(hs) sqrt(2 H - hs) + sqrt(hr) sqrt(2 H - hr)`.
/// `source_height` and `receiver_height` are finite and nonnegative, in metres;
/// `sound_speed` is finite and positive, in m/s; `gradient` is finite, in 1/s.
///
/// # How it fits
/// Complements the individual paths computed by [`crate::ray_height`].
/// Read about [Refraction](https://en.wikipedia.org/wiki/Refraction).
///
/// # Errors
///
/// Returns [`Error::InvalidInput`] for an invalid input, checked in argument order.
/// Returns [`Error::NoValue`] for a nonnegative gradient, a height at or above
/// `H`, or a nonfinite result.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::refraction::shadow_zone_distance;
/// let distance = shadow_zone_distance(0.0_f64, 0.0, 340.0, -0.1).unwrap();
/// assert_eq!(distance.to_bits(), 0.0_f64.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Derived in this repository: see `docs/methods/refraction.md#shadow_zone_distance`.
/// <!-- bibliography:end -->
pub fn shadow_zone_distance<T: Float>(
    source_height: T,
    receiver_height: T,
    sound_speed: T,
    gradient: T,
) -> Result<T, Error> {
    check_non_negative("source_height", source_height)?;
    check_non_negative("receiver_height", receiver_height)?;
    check_positive("sound_speed", sound_speed)?;
    check_finite("gradient", gradient)?;
    if gradient >= T::ZERO {
        return Err(no_value("a shadow zone requires a negative gradient"));
    }
    let hh = sound_speed / (-gradient);
    if source_height >= hh || receiver_height >= hh {
        return Err(no_value(
            "heights must be below the zero sound speed height",
        ));
    }
    value(
        source_height.sqrt() * (T::TWO * hh - source_height).sqrt()
            + receiver_height.sqrt() * (T::TWO * hh - receiver_height).sqrt(),
    )
}

/// Checks the open interval of launch angles using the pi of the input type.
fn check_launch_angle<T: Float>(launch_angle: T) -> Result<(), Error> {
    check_finite("launch_angle", launch_angle)?;
    if launch_angle.abs() >= T::PI * T::HALF {
        return Err(invalid(
            "launch_angle",
            "absolute value must be less than pi/2",
        ));
    }
    Ok(())
}

use crate::uncertain::{
    FREE, Limit, Measured, NON_NEGATIVE, POSITIVE, Propagated, Unavailable, Uncertain,
    UncertainError, near_edge, run, unit,
};

/// The open range of a launch angle, minus to plus pi/2.
const ANGLE: Limit = Limit::new(
    -core::f64::consts::FRAC_PI_2,
    false,
    core::f64::consts::FRAC_PI_2,
    false,
);
/// The open range of a gradient with a shadow zone: below 0.
const NEGATIVE: Limit = Limit::new(f64::NEG_INFINITY, false, 0.0, false);
/// The reasons of `ray_height` for an infinite slope, by input.
const RAY_VERTICAL: [&str; 4] = [
    "the slope for sound_speed is infinite where the ray turns vertical",
    "the slope for gradient is infinite where the ray turns vertical",
    "the slope for launch_angle is infinite where the ray turns vertical",
    "the slope for distance is infinite where the ray turns vertical",
];
/// The reasons of `shadow_zone_distance` for an infinite slope, by input.
const ZERO_HEIGHT: [&str; 2] = [
    "the slope for source_height is infinite at height 0",
    "the slope for receiver_height is infinite at height 0",
];

/// The discriminant `q`, its derivative along the tangent `t`, and the derivative of the height
/// (`None` when it is infinite). All in `f64`.
fn ray_height_dual(v: &[f64; 4], t: &[f64; 4]) -> (f64, f64, Option<f64>) {
    let [c0, g, th, x] = *v;
    let [dc0, dg, dth, dx] = *t;
    let (s, c) = (libm::sin(th), libm::cos(th));
    let (ds, dc) = (c * dth, -s * dth);
    let a = g * c / c0;
    let da = dg * c / c0 + g * dc / c0 - g * c * dc0 / (c0 * c0);
    let tt = a * x - s;
    let dt = da * x + a * dx - ds;
    let q = (1.0 - tt) * (1.0 + tt);
    let dq = -2.0 * tt * dt;
    let num = x * (2.0 * s - a * x);
    let dnum = dx * (2.0 * s - a * x) + x * (2.0 * ds - da * x - a * dx);
    let ddn = if q > 0.0 {
        dc + dq / (2.0 * libm::sqrt(q))
    } else if dq == 0.0 {
        dc
    } else {
        return (q, dq, None);
    };
    let dn = c + libm::sqrt(if q > 0.0 { q } else { 0.0 });
    (q, dq, Some((dnum * dn - num * ddn) / (dn * dn)))
}

/// Finds the result of [`ray_radius_of_curvature`] and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`ray_radius_of_curvature`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`ray_radius_of_curvature_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::refraction::ray_radius_of_curvature_propagate;
/// let p = ray_radius_of_curvature_propagate(&[340.0, 0.1, 0.2], &[2.0, 0.01, 0.01], None).unwrap();
/// assert_eq!(p.gradient.len(), 3);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `ray_radius_of_curvature`.
/// <!-- bibliography:end -->
pub fn ray_radius_of_curvature_propagate<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    ray_radius_of_curvature_core(values, std_devs, correlation, true)
}

fn ray_radius_of_curvature_core<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
    strict: bool,
) -> Result<Propagated<T, 3>, UncertainError> {
    run(
        ["sound_speed", "gradient", "launch_angle"],
        [POSITIVE, FREE, ANGLE],
        values,
        std_devs,
        correlation,
        || ray_radius_of_curvature(values[0], values[1], values[2]),
        |v, ctx| {
            let _ = strict;
            let [c0, g, th] = *v;
            let rad = c0 / (libm::fabs(g) * libm::cos(th));
            let gq = [0.0, g.signum(), 0.0];
            let seam = near_edge(ctx, libm::fabs(g), &gq);
            Ok(([rad / c0, -rad / g, rad * libm::tan(th)], seam))
        },
    )
}

/// Finds the result of [`ray_radius_of_curvature`] for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`ray_radius_of_curvature`]. An exact input (standard deviation 0) never makes the result unavailable.
///
/// # How it fits
/// [`ray_radius_of_curvature`] is the plain call. [`ray_radius_of_curvature_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`ray_radius_of_curvature_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{refraction::{ray_radius_of_curvature, ray_radius_of_curvature_u}, uncertain::Measured};
/// let r = ray_radius_of_curvature_u(Measured::new(340.0_f64, 2.0).unwrap(), Measured::new(0.1, 0.01).unwrap(), Measured::new(0.2, 0.01).unwrap()).unwrap();
/// let plain = ray_radius_of_curvature(340.0_f64, 0.1, 0.2).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `ray_radius_of_curvature`.
/// <!-- bibliography:end -->
pub fn ray_radius_of_curvature_u<T: Float + Copy>(
    sound_speed: Measured<T>,
    gradient: Measured<T>,
    launch_angle: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    ray_radius_of_curvature_core(
        &[sound_speed.value(), gradient.value(), launch_angle.value()],
        &[
            sound_speed.std_dev(),
            gradient.std_dev(),
            launch_angle.std_dev(),
        ],
        None,
        false,
    )
    .map(|p| p.output)
}

/// Finds the result of [`ray_height`] and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`ray_height`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`ray_height_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::refraction::ray_height_propagate;
/// let p = ray_height_propagate(&[340.0, -0.05, 0.1, 500.0], &[2.0, 0.005, 0.01, 1.0], None).unwrap();
/// assert_eq!(p.gradient.len(), 4);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `ray_height`.
/// <!-- bibliography:end -->
pub fn ray_height_propagate<T: Float + Copy>(
    values: &[T; 4],
    std_devs: &[T; 4],
    correlation: Option<&[[T; 4]; 4]>,
) -> Result<Propagated<T, 4>, UncertainError> {
    ray_height_core(values, std_devs, correlation, true)
}

fn ray_height_core<T: Float + Copy>(
    values: &[T; 4],
    std_devs: &[T; 4],
    correlation: Option<&[[T; 4]; 4]>,
    strict: bool,
) -> Result<Propagated<T, 4>, UncertainError> {
    run(
        ["sound_speed", "gradient", "launch_angle", "distance"],
        [POSITIVE, FREE, ANGLE, NON_NEGATIVE],
        values,
        std_devs,
        correlation,
        || ray_height(values[0], values[1], values[2], values[3]),
        |v, ctx| {
            let mut g = [0.0_f64; 4];
            let mut gq = [0.0_f64; 4];
            let mut q = 0.0;
            let sources = g.iter_mut().zip(gq.iter_mut());
            for (i, ((gi, gqi), (ui, reason))) in
                sources.zip(ctx.u.iter().zip(RAY_VERTICAL)).enumerate()
            {
                let (qi, dq, slope) = ray_height_dual(v, &unit::<4>(i));
                q = qi;
                *gqi = dq;
                match slope {
                    Some(sl) => *gi = sl,
                    None if strict || *ui > 0.0 => return Err(Unavailable { reason }),
                    None => {}
                }
            }
            Ok((g, near_edge(ctx, q, &gq)))
        },
    )
}

/// Finds the result of [`ray_height`] for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`ray_height`]. An exact input (standard deviation 0) never makes the result unavailable.
///
/// # How it fits
/// [`ray_height`] is the plain call. [`ray_height_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`ray_height_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{refraction::{ray_height, ray_height_u}, uncertain::Measured};
/// let r = ray_height_u(Measured::new(340.0_f64, 2.0).unwrap(), Measured::new(-0.05, 0.005).unwrap(), Measured::new(0.1, 0.01).unwrap(), Measured::new(500.0, 1.0).unwrap()).unwrap();
/// let plain = ray_height(340.0_f64, -0.05, 0.1, 500.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `ray_height`.
/// <!-- bibliography:end -->
pub fn ray_height_u<T: Float + Copy>(
    sound_speed: Measured<T>,
    gradient: Measured<T>,
    launch_angle: Measured<T>,
    distance: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    ray_height_core(
        &[
            sound_speed.value(),
            gradient.value(),
            launch_angle.value(),
            distance.value(),
        ],
        &[
            sound_speed.std_dev(),
            gradient.std_dev(),
            launch_angle.std_dev(),
            distance.std_dev(),
        ],
        None,
        false,
    )
    .map(|p| p.output)
}

/// Finds the result of [`shadow_zone_distance`] and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`shadow_zone_distance`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`shadow_zone_distance_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::refraction::shadow_zone_distance_propagate;
/// let p = shadow_zone_distance_propagate(&[2.0, 1.5, 340.0, -0.1], &[0.1, 0.1, 2.0, 0.01], None).unwrap();
/// assert_eq!(p.gradient.len(), 4);
/// assert!(p.output.std_dev > 0.0);
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `shadow_zone_distance`.
/// <!-- bibliography:end -->
pub fn shadow_zone_distance_propagate<T: Float + Copy>(
    values: &[T; 4],
    std_devs: &[T; 4],
    correlation: Option<&[[T; 4]; 4]>,
) -> Result<Propagated<T, 4>, UncertainError> {
    shadow_zone_distance_core(values, std_devs, correlation, true)
}

fn shadow_zone_distance_core<T: Float + Copy>(
    values: &[T; 4],
    std_devs: &[T; 4],
    correlation: Option<&[[T; 4]; 4]>,
    strict: bool,
) -> Result<Propagated<T, 4>, UncertainError> {
    run(
        [
            "source_height",
            "receiver_height",
            "sound_speed",
            "gradient",
        ],
        [NON_NEGATIVE, NON_NEGATIVE, POSITIVE, NEGATIVE],
        values,
        std_devs,
        correlation,
        || shadow_zone_distance(values[0], values[1], values[2], values[3]),
        |v, ctx| {
            let [hs, hr, c0, g] = *v;
            let hh = -c0 / g;
            let (dhh_c0, dhh_g) = (-1.0 / g, c0 / (g * g));
            let (mut o2, mut o3) = (0.0, 0.0);
            let mut slopes = [0.0_f64; 2];
            let mut seam = None;
            let sources = [hs, hr].into_iter().zip(slopes.iter_mut());
            for (k, ((h, slot), (ui, reason))) in
                sources.zip(ctx.u.iter().zip(ZERO_HEIGHT)).enumerate()
            {
                let sh = libm::sqrt(h);
                let sw = libm::sqrt(2.0 * hh - h);
                if h == 0.0 {
                    if strict || *ui > 0.0 {
                        return Err(Unavailable { reason });
                    }
                } else {
                    *slot = sw / (2.0 * sh) - sh / (2.0 * sw);
                }
                let dhh = sh / sw;
                o2 += dhh * dhh_c0;
                o3 += dhh * dhh_g;
                let gq = [
                    if k == 0 { -1.0 } else { 0.0 },
                    if k == 1 { -1.0 } else { 0.0 },
                    dhh_c0,
                    dhh_g,
                ];
                seam = seam.or(near_edge(ctx, hh - h, &gq));
            }
            let out = [slopes[0], slopes[1], o2, o3];
            Ok((out, seam))
        },
    )
}

/// Finds the result of [`shadow_zone_distance`] for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`shadow_zone_distance`]. An exact input (standard deviation 0) never makes the result unavailable.
///
/// # How it fits
/// [`shadow_zone_distance`] is the plain call. [`shadow_zone_distance_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`shadow_zone_distance_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{refraction::{shadow_zone_distance, shadow_zone_distance_u}, uncertain::Measured};
/// let r = shadow_zone_distance_u(Measured::new(2.0_f64, 0.1).unwrap(), Measured::new(1.5, 0.1).unwrap(), Measured::new(340.0, 2.0).unwrap(), Measured::new(-0.1, 0.01).unwrap()).unwrap();
/// let plain = shadow_zone_distance(2.0_f64, 1.5, 340.0, -0.1).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
/// # References
/// <!-- bibliography:begin -->
/// - Same method as `shadow_zone_distance`.
/// <!-- bibliography:end -->
pub fn shadow_zone_distance_u<T: Float + Copy>(
    source_height: Measured<T>,
    receiver_height: Measured<T>,
    sound_speed: Measured<T>,
    gradient: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    shadow_zone_distance_core(
        &[
            source_height.value(),
            receiver_height.value(),
            sound_speed.value(),
            gradient.value(),
        ],
        &[
            source_height.std_dev(),
            receiver_height.std_dev(),
            sound_speed.std_dev(),
            gradient.std_dev(),
        ],
        None,
        false,
    )
    .map(|p| p.output)
}

#[rustfmt::skip]
#[path = "generated/refraction.rs"]
mod forms;
pub use forms::*;
