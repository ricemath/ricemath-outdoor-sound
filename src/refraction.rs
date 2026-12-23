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
