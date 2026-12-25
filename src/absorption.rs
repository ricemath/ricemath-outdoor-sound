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

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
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
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::saturation_pressure_ratio;
/// let r = saturation_pressure_ratio(1.0_f64);
/// assert!(r.is_err());
/// ```
pub fn saturation_pressure_ratio<T: Float>(temperature: T) -> Result<T, Error> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (temperature,);
    Err(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" })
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

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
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
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::relaxation_frequency_oxygen;
/// let r = relaxation_frequency_oxygen(1.0_f64, 1.0_f64);
/// assert!(r.is_err());
/// ```
pub fn relaxation_frequency_oxygen<T: Float>(
    molar_concentration: T,
    pressure: T,
) -> Result<T, Error> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (molar_concentration, pressure);
    Err(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" })
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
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
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::relaxation_frequency_nitrogen;
/// let r = relaxation_frequency_nitrogen(1.0_f64, 1.0_f64, 1.0_f64);
/// assert!(r.is_err());
/// ```
pub fn relaxation_frequency_nitrogen<T: Float>(
    molar_concentration: T,
    temperature: T,
    pressure: T,
) -> Result<T, Error> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (molar_concentration, temperature, pressure);
    Err(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" })
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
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
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::attenuation_coefficient;
/// let r = attenuation_coefficient(1.0_f64, 1.0_f64, 1.0_f64, 1.0_f64);
/// assert!(r.is_err());
/// ```
pub fn attenuation_coefficient<T: Float>(
    frequency: T,
    temperature: T,
    relative_humidity: T,
    pressure: T,
) -> Result<T, Error> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (frequency, temperature, relative_humidity, pressure);
    Err(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" })
}

use crate::uncertain::{
    Measured, NON_NEGATIVE, PERCENT, POSITIVE, Propagated, Uncertain, UncertainError, run,
};

fn psat_d(t: f64) -> (f64, f64) {
    let x = libm::pow(TRIPLE_POINT_TEMPERATURE / t, 1.261);
    let p = libm::exp10(4.6151 - 6.8346 * x);
    (p, core::f64::consts::LN_10 * p * 6.8346 * 1.261 * x / t)
}

fn molar_d(rh: f64, t: f64, p: f64) -> (f64, [f64; 3]) {
    let (ps, dps) = psat_d(t);
    let k = REFERENCE_PRESSURE / p;
    let h = rh * ps * k;
    (h, [ps * k, rh * dps * k, -h / p])
}

fn oxygen_d(h: f64, p: f64) -> (f64, [f64; 2]) {
    let (a, b) = (0.02 + h, 0.391 + h);
    let q = 40_400.0 * h * a / b;
    let dq = 40_400.0 * ((0.02 + 2.0 * h) * b - h * a) / (b * b);
    let k = p / REFERENCE_PRESSURE;
    (k * (24.0 + q), [k * dq, (24.0 + q) / REFERENCE_PRESSURE])
}

fn nitrogen_d(h: f64, t: f64, p: f64) -> (f64, [f64; 3]) {
    let tau = t / REFERENCE_TEMPERATURE;
    let e = libm::exp(-4.17 * (libm::pow(tau, -1.0 / 3.0) - 1.0));
    let de = e * (4.17 / 3.0) * libm::pow(tau, -4.0 / 3.0) / REFERENCE_TEMPERATURE;
    let a = 9.0 + 280.0 * h * e;
    let k = p / REFERENCE_PRESSURE;
    let ts = libm::pow(tau, -0.5);
    let dt = 280.0 * h * de * ts - 0.5 * a * libm::pow(tau, -1.5) / REFERENCE_TEMPERATURE;
    (
        k * a * ts,
        [k * 280.0 * e * ts, k * dt, a * ts / REFERENCE_PRESSURE],
    )
}

/// The relaxation term `x f^2 fr / (fr^2 + f^2)` and its partial derivatives for `x`, `fr`, `f`.
fn debye_d(x: f64, fr: f64, f: f64) -> (f64, f64, f64, f64) {
    let s = fr * fr + f * f;
    (
        x * f * f * fr / s,
        f * f * fr / s,
        x * f * f * (f * f - fr * fr) / (s * s),
        2.0 * x * fr * fr * fr * f / (s * s),
    )
}

fn attenuation_grad(v: &[f64; 4]) -> [f64; 4] {
    let [f, t, rh, p] = *v;
    let (h, dh) = molar_d(rh, t, p);
    let (fro, oxygen_gradient) = oxygen_d(h, p);
    let (frn, nitrogen_gradient) = nitrogen_d(h, t, p);
    let tau = t / REFERENCE_TEMPERATURE;
    let xo = 0.012_75 * libm::exp(-2239.1 / t);
    let xn = 0.1068 * libm::exp(-3352.0 / t);
    let (dxo, dxn) = (xo * 2239.1 / (t * t), xn * 3352.0 / (t * t));
    let (d_o, o_x, o_r, o_f) = debye_d(xo, fro, f);
    let (d_n, n_x, n_r, n_f) = debye_d(xn, frn, f);
    let tm = libm::pow(tau, -2.5);
    let ts = libm::sqrt(tau);
    let cl = 1.84e-11 * (REFERENCE_PRESSURE / p);
    let c = 8.686;
    let d_f = c * (2.0 * cl * ts * f + tm * (o_f + n_f));
    let d_t = c
        * (cl * f * f * 0.5 / ts / REFERENCE_TEMPERATURE
            - 2.5 * libm::pow(tau, -3.5) / REFERENCE_TEMPERATURE * (d_o + d_n)
            + tm * (o_x * dxo
                + n_x * dxn
                + o_r * oxygen_gradient[0] * dh[1]
                + n_r * (nitrogen_gradient[1] + nitrogen_gradient[0] * dh[1])));
    let d_rh = c * tm * (o_r * oxygen_gradient[0] + n_r * nitrogen_gradient[0]) * dh[0];
    let d_p = c
        * (-cl / p * ts * f * f
            + tm * (o_r * (oxygen_gradient[1] + oxygen_gradient[0] * dh[2])
                + n_r * (nitrogen_gradient[2] + nitrogen_gradient[0] * dh[2])));
    [d_f, d_t, d_rh, d_p]
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the saturation pressure ratio and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`saturation_pressure_ratio`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`saturation_pressure_ratio_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::saturation_pressure_ratio_propagate;
/// let r = saturation_pressure_ratio_propagate(&[1.0_f64; 1], &[0.0; 1], None);
/// assert!(r.is_err());
/// ```
pub fn saturation_pressure_ratio_propagate<T: Float + Copy>(
    values: &[T; 1],
    std_devs: &[T; 1],
    correlation: Option<&[[T; 1]; 1]>,
) -> Result<Propagated<T, 1>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (values, std_devs, correlation);
    Err(UncertainError::Plain(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" }))
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the saturation pressure ratio for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`saturation_pressure_ratio`].
///
/// # How it fits
/// [`saturation_pressure_ratio`] is the plain call. [`saturation_pressure_ratio_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::{absorption::saturation_pressure_ratio_u, uncertain::Measured};
/// let r = saturation_pressure_ratio_u(Measured::new(1.0_f64, 0.0).unwrap());
/// assert!(r.is_err());
/// ```
pub fn saturation_pressure_ratio_u<T: Float + Copy>(
    temperature: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (temperature,);
    Err(UncertainError::Plain(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" }))
}

/// Finds the molar concentration of water vapour and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`molar_concentration_water_vapour`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`molar_concentration_water_vapour_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] for a bad standard deviation or correlation matrix, for an error of the plain call, and when the output is unavailable.
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::absorption::molar_concentration_water_vapour_propagate;
/// let p = molar_concentration_water_vapour_propagate(&[50.0, 293.15, 101325.0], &[2.0, 0.5, 0.0], None).unwrap();
/// assert_eq!(p.gradient.len(), 3);
/// assert!(p.output.std_dev > 0.0);
/// ```
pub fn molar_concentration_water_vapour_propagate<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    run(
        ["relative_humidity", "temperature", "pressure"],
        [PERCENT, POSITIVE, POSITIVE],
        values,
        std_devs,
        correlation,
        || molar_concentration_water_vapour(values[0], values[1], values[2]),
        |v, _| {
            let (_, d) = molar_d(v[0], v[1], v[2]);
            Ok((d, None))
        },
    )
}

/// Finds the molar concentration of water vapour for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`molar_concentration_water_vapour`].
///
/// # How it fits
/// [`molar_concentration_water_vapour`] is the plain call. [`molar_concentration_water_vapour_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
/// [`UncertainError`] as for [`molar_concentration_water_vapour_propagate`].
///
/// # Examples
/// ```
/// use ricemath_outdoor_sound::{absorption::{molar_concentration_water_vapour, molar_concentration_water_vapour_u}, uncertain::Measured};
/// let r = molar_concentration_water_vapour_u(Measured::new(50.0_f64, 2.0).unwrap(), Measured::new(293.15, 0.5).unwrap(), Measured::new(101325.0, 0.0).unwrap()).unwrap();
/// let plain = molar_concentration_water_vapour(50.0_f64, 293.15, 101325.0).unwrap();
/// assert_eq!(r.value.to_bits(), plain.to_bits());
/// ```
pub fn molar_concentration_water_vapour_u<T: Float + Copy>(
    relative_humidity: Measured<T>,
    temperature: Measured<T>,
    pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    molar_concentration_water_vapour_propagate(
        &[
            relative_humidity.value(),
            temperature.value(),
            pressure.value(),
        ],
        &[
            relative_humidity.std_dev(),
            temperature.std_dev(),
            pressure.std_dev(),
        ],
        None,
    )
    .map(|p| p.output)
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the relaxation frequency of oxygen and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`relaxation_frequency_oxygen`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`relaxation_frequency_oxygen_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::relaxation_frequency_oxygen_propagate;
/// let r = relaxation_frequency_oxygen_propagate(&[1.0_f64; 2], &[0.0; 2], None);
/// assert!(r.is_err());
/// ```
pub fn relaxation_frequency_oxygen_propagate<T: Float + Copy>(
    values: &[T; 2],
    std_devs: &[T; 2],
    correlation: Option<&[[T; 2]; 2]>,
) -> Result<Propagated<T, 2>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (values, std_devs, correlation);
    Err(UncertainError::Plain(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" }))
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the relaxation frequency of oxygen for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`relaxation_frequency_oxygen`].
///
/// # How it fits
/// [`relaxation_frequency_oxygen`] is the plain call. [`relaxation_frequency_oxygen_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::{absorption::relaxation_frequency_oxygen_u, uncertain::Measured};
/// let r = relaxation_frequency_oxygen_u(Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap());
/// assert!(r.is_err());
/// ```
pub fn relaxation_frequency_oxygen_u<T: Float + Copy>(
    molar_concentration: Measured<T>,
    pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (molar_concentration, pressure);
    Err(UncertainError::Plain(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" }))
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the relaxation frequency of nitrogen and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`relaxation_frequency_nitrogen`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`relaxation_frequency_nitrogen_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::relaxation_frequency_nitrogen_propagate;
/// let r = relaxation_frequency_nitrogen_propagate(&[1.0_f64; 3], &[0.0; 3], None);
/// assert!(r.is_err());
/// ```
pub fn relaxation_frequency_nitrogen_propagate<T: Float + Copy>(
    values: &[T; 3],
    std_devs: &[T; 3],
    correlation: Option<&[[T; 3]; 3]>,
) -> Result<Propagated<T, 3>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (values, std_devs, correlation);
    Err(UncertainError::Plain(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" }))
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the relaxation frequency of nitrogen for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`relaxation_frequency_nitrogen`].
///
/// # How it fits
/// [`relaxation_frequency_nitrogen`] is the plain call. [`relaxation_frequency_nitrogen_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::{absorption::relaxation_frequency_nitrogen_u, uncertain::Measured};
/// let r = relaxation_frequency_nitrogen_u(Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap());
/// assert!(r.is_err());
/// ```
pub fn relaxation_frequency_nitrogen_u<T: Float + Copy>(
    molar_concentration: Measured<T>,
    temperature: Measured<T>,
    pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (molar_concentration, temperature, pressure);
    Err(UncertainError::Plain(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" }))
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the pure-tone attenuation coefficient and its propagated uncertainty. Use it when the arrays of values and standard deviations are known, with an optional correlation matrix, and the gradient is needed.
///
/// The arrays are in the order of the arguments of [`attenuation_coefficient`]. `correlation` is `None` for
/// independent inputs, else a symmetric, positive semidefinite matrix with 1 on the diagonal.
/// The gradient holds the exact partial derivative for every input, also an exact one.
///
/// # How it fits
/// [`attenuation_coefficient_u`] takes one `Measured` for each input and gives the output only. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::absorption::attenuation_coefficient_propagate;
/// let r = attenuation_coefficient_propagate(&[1.0_f64; 4], &[0.0; 4], None);
/// assert!(r.is_err());
/// ```
pub fn attenuation_coefficient_propagate<T: Float + Copy>(
    values: &[T; 4],
    std_devs: &[T; 4],
    correlation: Option<&[[T; 4]; 4]>,
) -> Result<Propagated<T, 4>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (values, std_devs, correlation);
    Err(UncertainError::Plain(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" }))
}

/// Withdrawn: a paid standard fitted the numbers, and the free reports repeat them without the original papers; see [docs/WITHDRAWN.md](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md).
/// Finds the pure-tone attenuation coefficient for measured inputs. Use it when each input has a standard deviation; the value has the same bits as the plain call.
///
/// One [`Measured`] for each input, in the order of [`attenuation_coefficient`].
///
/// # How it fits
/// [`attenuation_coefficient`] is the plain call. [`attenuation_coefficient_propagate`] takes arrays and gives the gradient. Read about [Propagation of uncertainty](https://en.wikipedia.org/wiki/Propagation_of_uncertainty).
///
/// # Errors
///
/// Always [`Error::NoValue`] (`UncertainError::Plain` for the forms with uncertainty), for every input.
///
/// # Example
///
/// ```
/// use ricemath_outdoor_sound::{absorption::attenuation_coefficient_u, uncertain::Measured};
/// let r = attenuation_coefficient_u(Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap(), Measured::new(1.0_f64, 0.0).unwrap());
/// assert!(r.is_err());
/// ```
pub fn attenuation_coefficient_u<T: Float + Copy>(
    frequency: Measured<T>,
    temperature: Measured<T>,
    relative_humidity: Measured<T>,
    pressure: Measured<T>,
) -> Result<Uncertain<T>, UncertainError> {
    // Withdrawn by the owner's decision of 2026-12-25. See docs/WITHDRAWN.md.
    let _ = (frequency, temperature, relative_humidity, pressure);
    Err(UncertainError::Plain(Error::NoValue { reason: "withdrawn: no clear free source, see docs/WITHDRAWN.md" }))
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
