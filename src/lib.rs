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
//! sound speed profile and the shadow zone; the level at the receiver, the meteorological
//! correction, the A-weighted level and the alternative ground attenuation. Every function
//! returns a value or an [`Error`]. The functions are generic over the sealed trait [`Float`].
//!
//! This crate gives equations only. Every value of a table of a standard (coefficients,
//! limits, band corrections) is a caller input. It is not a substitute for the judgement of a
//! qualified engineer or for the text of the standards.
//!
//! This crate is at its start: `PLAN.md` in the repository lists the rows that build it.
//! Today the module [`absorption`] is written. Each other function module holds the
//! description of the functions that a row writes; functions are called by their module path,
//! for example `ricemath_outdoor_sound::absorption::attenuation_coefficient`.
//!
//! The crate is `no_std` without the default feature `std`. It allocates nothing. All
//! transcendental math goes through `libm`, so results are the same bits on every platform.
//!
//! ```
//! use ricemath_outdoor_sound::attenuation_coefficient;
//! // 4 kHz, 10 degrees C, 70 percent relative humidity, 1 atm, over 500 m.
//! let alpha = attenuation_coefficient(4000.0_f64, 283.15, 70.0, 101_325.0).unwrap();
//! let a_atm = alpha * 500.0;
//! assert!(a_atm > 10.0 && a_atm < 20.0);
//! ```
#![cfg_attr(not(feature = "std"), no_std)]
#![forbid(unsafe_code)]

mod error;
mod float;
mod types;

pub mod absorption;
pub mod barrier;
pub mod budget;
pub mod ground;
pub mod reflection;
pub mod refraction;
pub mod spreading;

pub use error::Error;
pub use float::Float;
pub use types::Complex;

// Root-level re-exports of the functions. A function row adds nothing here: the report row of
// release 0.1 adds the re-exports of the functions that the other rows wrote.
pub use absorption::{
    attenuation_coefficient, molar_concentration_water_vapour, relaxation_frequency_nitrogen,
    relaxation_frequency_oxygen, saturation_pressure_ratio,
};

/// The crate version, from `Cargo.toml`.
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

#[cfg(test)]
mod tests {
    #[test]
    fn version_is_set() {
        assert!(super::VERSION.contains('.'));
    }
}
