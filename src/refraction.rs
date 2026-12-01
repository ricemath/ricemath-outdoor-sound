//! Refraction in a linear sound speed profile `c(z) = c0 + g z` above flat ground: the radius
//! of curvature of a ray, the height of a ray at a horizontal distance, and the distance to the
//! shadow zone for a sound speed that decreases with height.
//!
//! Status: planned. Row `LINEAR-PROFILE-REFRACTION` writes this module and its test file
//! `tests/refraction.rs`, and sets `status: implemented` in `spec/refraction.yaml`. Nothing
//! else is in this file yet.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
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
