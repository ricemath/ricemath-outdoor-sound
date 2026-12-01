//! Screening by a thin barrier: the path difference over the top edge, the Fresnel number, the
//! barrier attenuation in the form of the ISO 9613-2 equation with the coefficients as caller
//! inputs, and the approximation of Kurze and Anderson to the curve of Maekawa.
//!
//! Status: planned. Row `BARRIER-PATH-DIFFERENCE-AND-ATTENUATION` writes this module and its
//! test file `tests/barrier.rs`, and sets `status: implemented` in `spec/barrier.yaml`.
//! Nothing else is in this file yet.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn barrier_path_difference<T: Float>(source: [T; 2], edge: [T; 2], receiver: [T; 2]) -> Result<T, Error>
//! pub fn fresnel_number<T: Float>(path_difference: T, wavelength: T) -> Result<T, Error>
//! pub fn barrier_attenuation<T: Float>(path_difference: T, wavelength: T, c2: T, c3: T, meteorological_factor: T) -> Result<T, Error>
//! pub fn kurze_anderson_attenuation<T: Float>(fresnel_number: T) -> Result<T, Error>
//! ```
//!
//! Geometry: a vertical section, points `[x, y]` with `y` up, the source left of the receiver
//! (`receiver[0] > source[0]`). With `a = |SE|`, `b = |ER|`, `d = |SR|` the path difference
//! is `z = a + b - d` when the edge is above the straight line from the source to the
//! receiver (no line of sight), else `z = -(a + b - d)`. The Fresnel number is
//! `N = 2 z / lambda`. The barrier attenuation in decibels is
//! `Dz = 10 log10(3 + (C2 / lambda) C3 z Kmet)`: the coefficients `C2` and `C3`, the
//! meteorological factor `Kmet` and the upper limits of `Dz` are values of the standard that
//! the caller gives and applies (this crate copies no table of a standard). The approximation
//! of Kurze and Anderson for `N >= 0` is `5 + 20 log10(s / tanh s)`, `s = sqrt(2 pi N)`, and
//! 5 dB at `N = 0`; negative `N` is not in 0.1.
//!
//! Inputs, checked first in the order of the arguments: each point with finite coordinates,
//! else `Error::InvalidInput` with the name of the point; `receiver[0] > source[0]`, else
//! `"receiver"`; `path_difference` finite (`crate::error::check_finite`); `wavelength`, `c2`
//! and `c3` finite and greater than 0 (`check_positive`); `meteorological_factor` finite in
//! `(0, 1]`, else `"meteorological_factor"`; `fresnel_number` finite and at least 0
//! (`check_non_negative`). `Error::NoValue`: the argument of the logarithm of `Dz` is not
//! greater than 0, or a result is not finite.
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! barrier_path_difference:
//!     ux = ex - sx;  uy = ey - sy;  vx = rx - ex;  vy = ry - ey
//!     a = hypot(ux, uy);  b = hypot(vx, vy);  d = hypot(rx - sx, ry - sy)
//!     cr = ux vy - uy vx;  dt = ux vx + uy vy
//!     if dt > 0:  delta = ((2 cr) (cr / (a b + dt))) / (a + b + d)
//!     else:       delta = 2 (a b - dt) / (a + b + d)
//!     result: delta when cr < 0 (edge above the line), else -delta
//! fresnel_number:              (2 z) / lambda
//! barrier_attenuation:         g = (((c2 / lambda) c3) z) kmet;  10 log10(3 + g)
//! kurze_anderson_attenuation:  N = 0: 5;  else s = sqrt((2 T::PI) N);  5 + 20 log10(s / tanh(s))
//! ```
//!
//! The textbook form `a + b - d` cancels when the edge is near the line of sight or far away:
//! the fixture rows with the edge at `y = 1e-6` and at `x = 1e4` reject it.
