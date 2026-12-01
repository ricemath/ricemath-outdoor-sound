//! Ground effect by two rays: the path length difference of the reflected and the direct ray,
//! the cosine of the angle of incidence of the reflected ray, and the excess attenuation of a
//! direct and a reflected spherical wave with a reflection coefficient that the caller gives.
//!
//! Status: planned. Row `TWO-RAY-GROUND-EFFECT` writes this module and its test file
//! `tests/ground.rs`, and sets `status: implemented` in `spec/ground.yaml`. Nothing else is in
//! this file yet.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn path_length_difference<T: Float>(source_height: T, receiver_height: T, distance: T) -> Result<T, Error>
//! pub fn specular_cos_angle<T: Float>(source_height: T, receiver_height: T, distance: T) -> Result<T, Error>
//! pub fn two_ray_excess_attenuation<T: Float>(source_height: T, receiver_height: T, distance: T, wavenumber: T, reflection: Complex<T>) -> Result<T, Error>
//! ```
//!
//! Geometry: flat ground, source and receiver at the heights `hs` and `hr` above it, at the
//! horizontal distance `d` (one length unit). `r1 = sqrt(d^2 + (hs - hr)^2)` (direct ray),
//! `r2 = sqrt(d^2 + (hs + hr)^2)` (reflected ray, from the image source). The cosine of the
//! angle of incidence from the normal is `(hs + hr) / r2`; give it to
//! `crate::reflection::plane_wave_reflection_coefficient` for a plane-wave coefficient. The
//! excess attenuation in decibels (positive: the level is below the free-field level of the
//! direct ray; negative: above it) with the reflection coefficient `Q` (`crate::Complex`, time
//! convention `exp(+i omega t)`) and the wavenumber `k` (radians per length unit):
//!
//! ```text
//! A = -10 log10 |1 + Q (r1 / r2) exp(-i k (r2 - r1))|^2
//! ```
//!
//! Inputs, checked first in the order of the arguments: `source_height` and
//! `receiver_height` finite and at least 0 (`crate::error::check_non_negative`); `distance`
//! and `wavenumber` finite and greater than 0 (`check_positive`); `reflection` with finite
//! parts, else `Error::InvalidInput` `"reflection"`. A result that is not finite gives
//! `Error::NoValue` (also `|1 + w| = 0`).
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! r1 = hypot(d, hs - hr);  r2 = hypot(d, hs + hr)
//! path_length_difference:  delta = 4 hs (hr / (r1 + r2))        (= r2 - r1, no cancellation)
//! specular_cos_angle:      s = hs + hr;  s / hypot(d, s)
//! two_ray_excess_attenuation:
//!     delta as above;  rho = r1 / r2;  phi = k delta;  c = cos(phi);  s = sin(phi)
//!     wr = rho (Q.re c + Q.im s);  wi = rho (Q.im c - Q.re s)
//!     u = 2 wr + (wr wr + wi wi)
//!     if u > -1/2:  -(10 / T::LN_10) ln_1p(u)
//!     else:         m = (1 + wr) (1 + wr) + wi wi;  -10 log10(m)
//! ```
//!
//! The textbook form `sqrt(...) - sqrt(...)` of the path difference cancels at long range:
//! the fixture rows at `d = 1e4` and `d = 1e8` reject it.
