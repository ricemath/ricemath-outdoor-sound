//! Atmospheric absorption of sound by the equations of ISO 9613-1: the saturation vapour
//! pressure, the molar concentration of water vapour, the relaxation frequencies of oxygen and
//! nitrogen, and the pure-tone attenuation coefficient.
//!
//! Row: seed. Spec: `spec/absorption.yaml`. Fixture rows: `tests/fixtures/values.tsv` (and the
//! `_f32` twin), the functions of this module.
//!
//! Units: frequency in hertz, temperature in kelvin, pressure in pascal, relative humidity and
//! molar concentration in percent; the attenuation coefficient is in decibels per metre. The
//! reference values are `pr = 101325 Pa`, `T0 = 293.15 K` and the triple-point temperature
//! `T01 = 273.16 K`. With `tau = T / T0`:
//!
//! ```text
//! psat / pr = 10^C,   C = -6.8346 (T01 / T)^1.261 + 4.6151
//! h   = hr (psat / pr) / (pa / pr)
//! frO = (pa / pr) (24 + 4.04e4 h (0.02 + h) / (0.391 + h))
//! frN = (pa / pr) tau^(-1/2) (9 + 280 h exp(-4.170 (tau^(-1/3) - 1)))
//! alpha = 8.686 f^2 [1.84e-11 (pr / pa) tau^(1/2)
//!         + tau^(-5/2) (0.01275 exp(-2239.1 / T) / (frO + f^2 / frO)
//!                      + 0.1068 exp(-3352.0 / T) / (frN + f^2 / frN))]
//! ```
//!
//! Method of `attenuation_coefficient` (no overflow of `f^2` and no loss of a relaxation term):
//! the classical term is `f (f K)`, and each relaxation term `X f^2 / (fr + f^2 / fr)` is
//! `X fr / (1 + (fr / f)^2)` when `f >= fr` and `X f (f / fr) / (1 + (f / fr)^2)` when
//! `f < fr`. The standard states a range of validity for the equations; it was not read in the
//! seed session, and the functions compute outside it: the caller checks the range.

use crate::error::{Error, check_closed, check_non_negative, check_positive, value};
use crate::float::Float;

/// The reference pressure `pr` in pascal.
pub const REFERENCE_PRESSURE: f64 = 101_325.0;
/// The reference temperature `T0` in kelvin.
pub const REFERENCE_TEMPERATURE: f64 = 293.15;
/// The triple-point isotherm temperature `T01` in kelvin.
pub const TRIPLE_POINT_TEMPERATURE: f64 = 273.16;

/// `psat / pr` by the method of the module doc.
fn saturation<T: Float>(temperature: T) -> T {
    let c = T::from_f64(4.6151)
        - T::from_f64(6.8346)
            * (T::from_f64(TRIPLE_POINT_TEMPERATURE) / temperature).powf(T::from_f64(1.261));
    c.exp10()
}

/// `h` in percent.
fn molar<T: Float>(relative_humidity: T, temperature: T, pressure: T) -> T {
    (relative_humidity * saturation(temperature)) * (T::from_f64(REFERENCE_PRESSURE) / pressure)
}

/// `frO` in hertz.
fn oxygen<T: Float>(h: T, pressure: T) -> T {
    let q = T::from_f64(40_400.0) * h * ((T::from_f64(0.02) + h) / (T::from_f64(0.391) + h));
    (pressure / T::from_f64(REFERENCE_PRESSURE)) * (T::from_f64(24.0) + q)
}

/// `frN` in hertz.
fn nitrogen<T: Float>(h: T, temperature: T, pressure: T) -> T {
    let tau = temperature / T::from_f64(REFERENCE_TEMPERATURE);
    let e = (T::from_f64(-4.17) * (tau.powf(T::from_f64(-1.0 / 3.0)) - T::ONE)).exp();
    (pressure / T::from_f64(REFERENCE_PRESSURE)) * (T::from_f64(9.0) + T::from_f64(280.0) * h * e)
        / tau.sqrt()
}

/// `X f^2 / (fr + f^2 / fr)` without overflow (module doc).
fn debye<T: Float>(x: T, fr: T, f: T) -> T {
    let r = f / fr;
    if r >= T::ONE {
        let u = T::ONE / r;
        (x * fr) / (T::ONE + u * u)
    } else {
        (x * f * r) / (T::ONE + r * r)
    }
}

/// Finds how much water vapour air can hold relative to the reference pressure. Use it to inspect the temperature part of the humidity model.
/// The saturation vapour pressure of water over the reference pressure, `psat / pr`, at the
/// temperature `temperature` in kelvin.
///
/// # How it fits
/// Feeds the humidity calculation in [`crate::molar_concentration_water_vapour`].
/// Read about [Vapor pressure](https://en.wikipedia.org/wiki/Vapor_pressure).
///
/// # Errors
///
/// [`Error::InvalidInput`] `"temperature"` when the temperature is not finite and greater
/// than 0; [`Error::NoValue`] when the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::saturation_pressure_ratio;
/// let r = saturation_pressure_ratio(293.15_f64).unwrap();
/// assert!((r - 0.023_06).abs() < 1e-5);
/// ```
pub fn saturation_pressure_ratio<T: Float>(temperature: T) -> Result<T, Error> {
    check_positive("temperature", temperature)?;
    value(saturation(temperature))
}

/// Finds the share of water vapour in air. Use it to prepare humidity for the gas relaxation calculations.
/// The molar concentration of water vapour `h` in percent from the relative humidity
/// `relative_humidity` in percent, the temperature in kelvin and the pressure in pascal.
///
/// # How it fits
/// Its result is an input to [`crate::relaxation_frequency_oxygen`] and [`crate::relaxation_frequency_nitrogen`].
/// Read about [Molar concentration](https://en.wikipedia.org/wiki/Molar_concentration).
///
/// # Errors
///
/// [`Error::InvalidInput`] `"relative_humidity"` (not in `[0, 100]`), `"temperature"` or
/// `"pressure"` (not finite and greater than 0); [`Error::NoValue`] when the result is not
/// finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::molar_concentration_water_vapour;
/// let h = molar_concentration_water_vapour(50.0_f64, 293.15, 101_325.0).unwrap();
/// assert!((h - 1.153).abs() < 1e-3);
/// ```
pub fn molar_concentration_water_vapour<T: Float>(
    relative_humidity: T,
    temperature: T,
    pressure: T,
) -> Result<T, Error> {
    check_closed(
        "relative_humidity",
        relative_humidity,
        T::ZERO,
        T::from_f64(100.0),
    )?;
    check_positive("temperature", temperature)?;
    check_positive("pressure", pressure)?;
    value(molar(relative_humidity, temperature, pressure))
}

/// Finds the frequency at which oxygen takes up and releases sound energy. Use it to inspect the oxygen part of air absorption.
/// The relaxation frequency of oxygen `frO` in hertz from the molar concentration of water
/// vapour `molar_concentration` in percent and the pressure in pascal.
///
/// # How it fits
/// Uses humidity from [`crate::molar_concentration_water_vapour`]; [`crate::attenuation_coefficient`] includes this contribution.
/// Read about [Relaxation (physics)](https://en.wikipedia.org/wiki/Relaxation_(physics)).
///
/// # Errors
///
/// [`Error::InvalidInput`] `"molar_concentration"` (not finite and at least 0) or
/// `"pressure"` (not finite and greater than 0); [`Error::NoValue`] when the result is not
/// finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::relaxation_frequency_oxygen;
/// let f = relaxation_frequency_oxygen(0.0_f64, 101_325.0).unwrap();
/// assert!((f - 24.0).abs() < 1e-12);
/// ```
pub fn relaxation_frequency_oxygen<T: Float>(
    molar_concentration: T,
    pressure: T,
) -> Result<T, Error> {
    check_non_negative("molar_concentration", molar_concentration)?;
    check_positive("pressure", pressure)?;
    value(oxygen(molar_concentration, pressure))
}

/// Finds the frequency at which nitrogen takes up and releases sound energy. Use it to inspect the nitrogen part of air absorption.
/// The relaxation frequency of nitrogen `frN` in hertz from the molar concentration of water
/// vapour `molar_concentration` in percent, the temperature in kelvin and the pressure in
/// pascal.
///
/// # How it fits
/// Uses humidity from [`crate::molar_concentration_water_vapour`]; [`crate::attenuation_coefficient`] includes this contribution.
/// Read about [Relaxation (physics)](https://en.wikipedia.org/wiki/Relaxation_(physics)).
///
/// # Errors
///
/// [`Error::InvalidInput`] `"molar_concentration"` (not finite and at least 0),
/// `"temperature"` or `"pressure"` (not finite and greater than 0); [`Error::NoValue`] when
/// the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::relaxation_frequency_nitrogen;
/// let f = relaxation_frequency_nitrogen(0.0_f64, 293.15, 101_325.0).unwrap();
/// assert!((f - 9.0).abs() < 1e-12);
/// ```
pub fn relaxation_frequency_nitrogen<T: Float>(
    molar_concentration: T,
    temperature: T,
    pressure: T,
) -> Result<T, Error> {
    check_non_negative("molar_concentration", molar_concentration)?;
    check_positive("temperature", temperature)?;
    check_positive("pressure", pressure)?;
    value(nitrogen(molar_concentration, temperature, pressure))
}

/// Finds how much sound the air removes per metre. Use it to estimate the air loss at one frequency.
/// The pure-tone attenuation coefficient `alpha` of atmospheric absorption in decibels per
/// metre at the frequency in hertz, the temperature in kelvin, the relative humidity in
/// percent and the pressure in pascal. The attenuation over a path of length `d` metres is
/// `alpha d`.
///
/// # How it fits
/// Multiply by path length for the atmospheric loss passed to [`crate::receiver_level`].
/// Read about [Acoustic attenuation](https://en.wikipedia.org/wiki/Acoustic_attenuation).
///
/// # Errors
///
/// [`Error::InvalidInput`] `"frequency"`, `"temperature"` (not finite and greater than 0),
/// `"relative_humidity"` (not in `[0, 100]`) or `"pressure"` (not finite and greater than 0);
/// [`Error::NoValue`] when the result is not finite.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::attenuation_coefficient;
/// // 1 kHz, 20 degrees C, 50 percent, 1 atm: about 4.66 dB per kilometre.
/// let a = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap();
/// assert!((a - 0.004_665).abs() < 1e-6);
/// ```
pub fn attenuation_coefficient<T: Float>(
    frequency: T,
    temperature: T,
    relative_humidity: T,
    pressure: T,
) -> Result<T, Error> {
    check_positive("frequency", frequency)?;
    check_positive("temperature", temperature)?;
    check_closed(
        "relative_humidity",
        relative_humidity,
        T::ZERO,
        T::from_f64(100.0),
    )?;
    check_positive("pressure", pressure)?;
    let h = molar(relative_humidity, temperature, pressure);
    let (fro, frn) = (oxygen(h, pressure), nitrogen(h, temperature, pressure));
    let tau = temperature / T::from_f64(REFERENCE_TEMPERATURE);
    let classical =
        T::from_f64(1.84e-11) * (T::from_f64(REFERENCE_PRESSURE) / pressure) * tau.sqrt();
    let xo = T::from_f64(0.012_75) * (T::from_f64(-2239.1) / temperature).exp();
    let xn = T::from_f64(0.1068) * (T::from_f64(-3352.0) / temperature).exp();
    let relax =
        tau.powf(T::from_f64(-2.5)) * (debye(xo, fro, frequency) + debye(xn, frn, frequency));
    value(T::from_f64(8.686) * (frequency * (frequency * classical) + relax))
}

#[cfg(test)]
mod tests {
    use super::{
        REFERENCE_PRESSURE, attenuation_coefficient, debye, molar_concentration_water_vapour,
        relaxation_frequency_oxygen, saturation_pressure_ratio,
    };
    use crate::error::Error;
    use crate::float::Float;

    #[test]
    fn both_debye_branches_agree_at_the_switch() {
        let (x, fr) = (0.01_f64, 500.0);
        let below = debye(x, fr, fr * (1.0 - 1e-12));
        let at = debye(x, fr, fr);
        assert!(Float::abs(below - at) <= 1e-10 * at);
        assert!(Float::abs(at - x * fr / 2.0) <= 4.0 * f64::EPSILON * at);
    }

    #[test]
    fn debye_does_not_overflow_far_above_the_relaxation_frequency() {
        // f / fr = 2e157: the form `x f (f / fr)` would overflow; the form `x fr / (1 + u^2)` gives x fr.
        let (x, fr) = (0.01_f64, 500.0);
        let far = debye(x, fr, 1e160);
        assert!(far.is_finite());
        assert!(Float::abs(far - x * fr) <= 4.0 * f64::EPSILON * (x * fr));
    }

    #[test]
    fn errors() {
        assert!(matches!(
            saturation_pressure_ratio(0.0_f64),
            Err(Error::InvalidInput {
                name: "temperature",
                ..
            })
        ));
        assert!(matches!(
            molar_concentration_water_vapour(100.5_f32, 293.15, 101_325.0),
            Err(Error::InvalidInput {
                name: "relative_humidity",
                ..
            })
        ));
        assert!(matches!(
            relaxation_frequency_oxygen(-1.0_f64, REFERENCE_PRESSURE),
            Err(Error::InvalidInput {
                name: "molar_concentration",
                ..
            })
        ));
        assert!(matches!(
            attenuation_coefficient(1000.0_f64, 293.15, 50.0, f64::NAN),
            Err(Error::InvalidInput {
                name: "pressure",
                ..
            })
        ));
    }
}
