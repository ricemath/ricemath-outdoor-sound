//! Outdoor sound propagation for `f32` and `f64`: atmospheric absorption, geometric spreading,
//! ground impedance and reflection, the two-ray ground effect, barriers, refraction in a linear
//! sound speed profile, and the combination equations of the ISO 9613-2 method.
//!
//! Atmospheric absorption by the equations of ISO 9613-1 (the saturation vapour pressure, the
//! molar concentration of water vapour, the relaxation frequencies of oxygen and nitrogen, the
//! attenuation coefficient); the level of a point source and of an incoherent line source; the
//! surface impedance of Delany and Bazley and the plane-wave reflection coefficient; the path
//! difference and the excess attenuation of a direct and a reflected ray; the path difference
//! over a thin barrier, the Fresnel number and two barrier attenuations; the rays of a linear
//! sound speed profile and the shadow zone; the level at the receiver, the A-weighted level
//! and the alternative ground attenuation. Every function
//! returns a value or an [`Error`]. The functions are generic over the sealed trait [`Float`].
//!
//! This crate gives equations only. Every value of a table of a standard (coefficients,
//! limits, band corrections) is a caller input. It is not a substitute for the judgement of a
//! qualified engineer or for the text of the standards.
//!
//! This crate is at its start: `PLAN.md` in the repository lists the rows that build it.
//! Today the module [`absorption`] is written. Each other function module holds the
//! description of the functions that a row writes; functions are called by their module path,
//! for example `ricemath_outdoor_sound::absorption::molar_concentration_water_vapour`.
//!
//! Five functions and their `_propagate` and `_u` forms are withdrawn: each call returns
//! [`Error::NoValue`]. The reason and the decision of 2026-12-25 are in `docs/WITHDRAWN.md`.
//!
//! The `_f32` forms take `f32`. The `_ratio` forms take integers and exact ratios ([`ExactNumber`]).
//!
//! The crate is `no_std` without the default feature `std`. It allocates nothing. All
//! transcendental math goes through `libm`, so results are the same bits on every platform.
//!
//! ```
//! use ricemath_outdoor_sound::molar_concentration_water_vapour;
//! // 10 degrees C, 70 percent relative humidity, 1 atm.
//! let h = molar_concentration_water_vapour(70.0_f64, 283.15, 101_325.0).unwrap();
//! assert!(h > 0.5 && h < 2.0);
//! ```
//!
//! One function of each function module, through the root path:
//!
//! ```
//! use ricemath_outdoor_sound as r;
//! let l = r::point_source_level(90.0_f64, 1.0, 10.0).unwrap();
//! let t = r::delany_bazley_impedance(1000.0_f64, 20_000.0).unwrap();
//! let d = r::path_length_difference(2.0_f64, 2.0, 50.0).unwrap();
//! let n = r::fresnel_number(0.5_f64, 0.34).unwrap();
//! let b = r::ray_radius_of_curvature(340.0_f64, 0.1, 0.0).unwrap();
//! let g = r::ground_attenuation_alternative(1.5_f64, 100.0).unwrap();
//! assert!(l.is_finite() && t.re.is_finite() && d > 0.0 && n > 0.0 && b.is_finite() && g.is_finite());
//! ```
#![cfg_attr(not(feature = "std"), no_std)]
#![cfg_attr(not(feature = "simd"), forbid(unsafe_code))]
#![cfg_attr(feature = "simd", deny(unsafe_code))]

mod error;
mod float;
mod number;
mod types;

pub mod absorption;
pub mod barrier;
pub mod batch;
pub mod budget;
pub mod ground;
pub mod reflection;
pub mod refraction;
pub mod spreading;
pub mod uncertain;

#[cfg(all(
    feature = "simd",
    feature = "std",
    any(target_arch = "x86_64", target_arch = "aarch64")
))]
#[expect(
    unsafe_code,
    reason = "the unsafe intrinsics in src/simd/x86_64.rs and src/simd/aarch64.rs need it"
)]
mod simd {
    #[cfg(target_arch = "aarch64")]
    pub(crate) mod aarch64;
    #[cfg(target_arch = "x86_64")]
    pub(crate) mod x86_64;
}

pub use error::Error;
pub use float::Float;
pub use number::{ExactNumber, Fraction};
pub use types::Complex;

// Root-level re-exports of all 25 functions of the six function modules and the seed module.
pub use absorption::{
    attenuation_coefficient, molar_concentration_water_vapour,
    molar_concentration_water_vapour_ratio, relaxation_frequency_nitrogen,
    relaxation_frequency_oxygen, saturation_pressure_ratio,
};
pub use barrier::{
    barrier_attenuation, barrier_attenuation_ratio, barrier_path_difference, fresnel_number,
    fresnel_number_ratio, kurze_anderson_attenuation, kurze_anderson_attenuation_ratio,
};
pub use budget::{
    a_weighted_level, a_weighted_level_ratio, ground_attenuation_alternative,
    ground_attenuation_alternative_ratio, meteorological_correction, receiver_level,
    receiver_level_ratio,
};
pub use ground::{
    path_length_difference, path_length_difference_ratio, specular_cos_angle,
    specular_cos_angle_ratio, two_ray_excess_attenuation, two_ray_excess_attenuation_ratio,
};
pub use reflection::{
    delany_bazley_impedance, delany_bazley_impedance_ratio, plane_wave_reflection_coefficient,
    plane_wave_reflection_coefficient_ratio,
};
pub use refraction::{
    ray_height, ray_height_ratio, ray_radius_of_curvature, ray_radius_of_curvature_ratio,
    shadow_zone_distance, shadow_zone_distance_ratio,
};
pub use spreading::{
    divergence_between, divergence_between_ratio, finite_line_source_level,
    finite_line_source_level_ratio, line_source_level, line_source_level_ratio, point_source_level,
    point_source_level_ratio,
};

/// The crate version, from `Cargo.toml`.
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

#[cfg(test)]
mod tests {
    #[test]
    fn version_is_set() {
        assert_eq!(super::VERSION, "0.1.2");
    }
}
