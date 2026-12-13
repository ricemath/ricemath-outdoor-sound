//! The 25 functions of the crate in the module: `<name>` calculates in `f64` and `<name>_f32`
//! in `f32`. The names, the parameter names and their order are those of the Rust functions.
//!
//! A complex value is a Python `complex`, a point is a pair of numbers and a slice is any
//! iterable of numbers. Every error of the crate becomes an exception of the module.

use pyo3::prelude::*;
use pyo3::types::{PyComplex, PyComplexMethods};
use ricemath_outdoor_sound as core;
use ricemath_outdoor_sound::{Complex, Error, Float};

use crate::rust_error;

/// The numbers of an iterable (a list, a tuple, an array or a buffer of numbers).
fn numbers<T: Float>(values: &Bound<'_, PyAny>) -> PyResult<Vec<T>> {
    values
        .try_iter()?
        .map(|item| Ok(T::from_f64(item?.extract::<f64>()?)))
        .collect()
}

/// A point `[x, y]` from an iterable of two numbers.
fn point<T: Float>(
    module: &Bound<'_, PyModule>,
    name: &'static str,
    value: &Bound<'_, PyAny>,
) -> PyResult<[T; 2]> {
    <[T; 2]>::try_from(numbers::<T>(value)?).map_err(|_| {
        let reason = "must be a pair of numbers";
        rust_error(module, &Error::InvalidInput { name, reason })
    })
}

/// A complex number from a Python `complex`, or from a real number.
fn complex_argument<T: Float>(value: &Bound<'_, PyAny>) -> PyResult<Complex<T>> {
    let (re, im) = match value.cast::<PyComplex>() {
        Ok(number) => (number.real(), number.imag()),
        Err(_) => (value.extract::<f64>()?, 0.0),
    };
    Ok(Complex::new(T::from_f64(re), T::from_f64(im)))
}

/// The Python `complex` of a complex result.
fn complex_result<'py, T: Float>(
    module: &Bound<'py, PyModule>,
    result: Result<Complex<T>, Error>,
) -> PyResult<Bound<'py, PyComplex>> {
    let z = result.map_err(|error| rust_error(module, &error))?;
    Ok(PyComplex::from_doubles(
        module.py(),
        z.re.to_f64(),
        z.im.to_f64(),
    ))
}

/// Defines the `f64` and the `f32` form of the functions that take and give real numbers.
macro_rules! real_functions {
    ($($(#[$doc:meta])+ $name:ident, $single:ident, ($($argument:ident),+);)+) => {
        $(
            $(#[$doc])+
            #[pyfunction(pass_module)]
            fn $name(module: &Bound<'_, PyModule>, $($argument: f64),+) -> PyResult<f64> {
                core::$name::<f64>($($argument),+).map_err(|error| rust_error(module, &error))
            }

            $(#[$doc])+
            /// The calculation is in single precision.
            #[pyfunction(pass_module)]
            fn $single(module: &Bound<'_, PyModule>, $($argument: f32),+) -> PyResult<f32> {
                core::$name::<f32>($($argument),+).map_err(|error| rust_error(module, &error))
            }
        )+

        /// Adds the functions of the macro to the module.
        fn register_real(module: &Bound<'_, PyModule>) -> PyResult<()> {
            $(
                module.add_function(wrap_pyfunction!($name, module)?)?;
                module.add_function(wrap_pyfunction!($single, module)?)?;
            )+
            Ok(())
        }
    };
}

real_functions! {
    /// Return the saturation vapour pressure of water divided by the reference pressure.
    ///
    /// `temperature` is in kelvin.
    saturation_pressure_ratio, saturation_pressure_ratio_f32, (temperature);
    /// Return the molar concentration of water vapour, in percent.
    ///
    /// The relative humidity is in percent, the temperature in kelvin and the pressure in
    /// pascal.
    molar_concentration_water_vapour, molar_concentration_water_vapour_f32, (relative_humidity, temperature, pressure);
    /// Return the relaxation frequency of oxygen, in hertz.
    ///
    /// The molar concentration of water vapour is in percent and the pressure in pascal.
    relaxation_frequency_oxygen, relaxation_frequency_oxygen_f32, (molar_concentration, pressure);
    /// Return the relaxation frequency of nitrogen, in hertz.
    ///
    /// The molar concentration of water vapour is in percent, the temperature in kelvin and
    /// the pressure in pascal.
    relaxation_frequency_nitrogen, relaxation_frequency_nitrogen_f32, (molar_concentration, temperature, pressure);
    /// Return the pure-tone atmospheric attenuation coefficient, in decibels per metre.
    ///
    /// The frequency is in hertz, the temperature in kelvin, the relative humidity in
    /// percent and the pressure in pascal.
    attenuation_coefficient, attenuation_coefficient_f32, (frequency, temperature, relative_humidity, pressure);
    /// Return the sound pressure level of a point source, in decibels.
    ///
    /// The power level is in decibels, the directivity factor is dimensionless and the
    /// distance is in metres.
    point_source_level, point_source_level_f32, (sound_power_level, directivity_factor, distance);
    /// Return the spreading difference between two distances, in decibels.
    ///
    /// Both distances are in metres.
    divergence_between, divergence_between_f32, (reference_distance, distance);
    /// Return the sound pressure level of an infinite incoherent line source, in decibels.
    ///
    /// The power level is in decibels for each metre of the line and the distance is in
    /// metres.
    line_source_level, line_source_level_f32, (sound_power_level, distance);
    /// Return the sound pressure level of a finite incoherent line segment, in decibels.
    ///
    /// `start` and `end` are positions on the line, in metres from the foot of the
    /// perpendicular.
    finite_line_source_level, finite_line_source_level_f32, (sound_power_level, distance, start, end);
    /// Return the reflected path minus the direct path over flat ground.
    ///
    /// The result has the length unit of the arguments.
    path_length_difference, path_length_difference_f32, (source_height, receiver_height, distance);
    /// Return the cosine of the angle of incidence of the reflected ray.
    ///
    /// The angle is measured from the normal of the ground.
    specular_cos_angle, specular_cos_angle_f32, (source_height, receiver_height, distance);
    /// Return the Fresnel number of a path difference.
    ///
    /// Both lengths have the same unit. A negative path difference gives a negative number.
    fresnel_number, fresnel_number_f32, (path_difference, wavelength);
    /// Return the barrier attenuation in the form of ISO 9613-2, in decibels.
    ///
    /// The caller gives the coefficients `c2` and `c3` and applies any limit of the
    /// attenuation.
    barrier_attenuation, barrier_attenuation_f32, (path_difference, wavelength, c2, c3, meteorological_factor);
    /// Return the Kurze-Anderson barrier attenuation, in decibels.
    ///
    /// The Fresnel number is at least 0.
    kurze_anderson_attenuation, kurze_anderson_attenuation_f32, (fresnel_number);
    /// Return the radius of a ray in a linear sound speed profile, in metres.
    ///
    /// The sound speed is in m/s, its gradient in 1/s and the launch angle in radians.
    ray_radius_of_curvature, ray_radius_of_curvature_f32, (sound_speed, gradient, launch_angle);
    /// Return the height of a ray above its launch point, in metres.
    ///
    /// The sound speed is in m/s, its gradient in 1/s, the launch angle in radians and the
    /// distance in metres.
    ray_height, ray_height_f32, (sound_speed, gradient, launch_angle, distance);
    /// Return the distance to the shadow zone for upward refraction, in metres.
    ///
    /// The heights are in metres, the sound speed is in m/s and its gradient, less than 0,
    /// in 1/s.
    shadow_zone_distance, shadow_zone_distance_f32, (source_height, receiver_height, sound_speed, gradient);
    /// Return the meteorological correction, in decibels.
    ///
    /// The caller gives `c0` in decibels. The heights and the distance are in metres.
    meteorological_correction, meteorological_correction_f32, (c0, source_height, receiver_height, distance);
    /// Return the ground attenuation of the alternative method, in decibels.
    ///
    /// The mean height and the distance are in metres.
    ground_attenuation_alternative, ground_attenuation_alternative_f32, (mean_height, distance);
}

/// Return the normalized Delany-Bazley impedance of porous ground.
///
/// The frequency is in hertz and the flow resistivity in Pa s/m^2.
#[pyfunction(pass_module)]
fn delany_bazley_impedance<'py>(
    module: &Bound<'py, PyModule>,
    frequency: f64,
    flow_resistivity: f64,
) -> PyResult<Bound<'py, PyComplex>> {
    let result = core::delany_bazley_impedance::<f64>(frequency, flow_resistivity);
    complex_result(module, result)
}

/// Return the normalized Delany-Bazley impedance of porous ground.
///
/// The frequency is in hertz and the flow resistivity in Pa s/m^2.
/// The calculation is in single precision.
#[pyfunction(pass_module)]
fn delany_bazley_impedance_f32<'py>(
    module: &Bound<'py, PyModule>,
    frequency: f32,
    flow_resistivity: f32,
) -> PyResult<Bound<'py, PyComplex>> {
    let result = core::delany_bazley_impedance::<f32>(frequency, flow_resistivity);
    complex_result(module, result)
}

/// Return the plane-wave reflection coefficient of a locally reacting surface.
///
/// `impedance` is normalized. `cos_angle` is the cosine of the angle from the normal.
#[pyfunction(pass_module)]
fn plane_wave_reflection_coefficient<'py>(
    module: &Bound<'py, PyModule>,
    impedance: &Bound<'py, PyAny>,
    cos_angle: f64,
) -> PyResult<Bound<'py, PyComplex>> {
    let result =
        core::plane_wave_reflection_coefficient::<f64>(complex_argument(impedance)?, cos_angle);
    complex_result(module, result)
}

/// Return the plane-wave reflection coefficient of a locally reacting surface.
///
/// `impedance` is normalized. `cos_angle` is the cosine of the angle from the normal.
/// The calculation is in single precision.
#[pyfunction(pass_module)]
fn plane_wave_reflection_coefficient_f32<'py>(
    module: &Bound<'py, PyModule>,
    impedance: &Bound<'py, PyAny>,
    cos_angle: f32,
) -> PyResult<Bound<'py, PyComplex>> {
    let result =
        core::plane_wave_reflection_coefficient::<f32>(complex_argument(impedance)?, cos_angle);
    complex_result(module, result)
}

/// Return the excess attenuation of a direct and a reflected ray, in decibels.
///
/// The wavenumber is in radians for each unit of length. `reflection` is the coefficient of
/// the ground.
#[pyfunction(pass_module)]
fn two_ray_excess_attenuation<'py>(
    module: &Bound<'py, PyModule>,
    source_height: f64,
    receiver_height: f64,
    distance: f64,
    wavenumber: f64,
    reflection: &Bound<'py, PyAny>,
) -> PyResult<f64> {
    let result = core::two_ray_excess_attenuation::<f64>(
        source_height,
        receiver_height,
        distance,
        wavenumber,
        complex_argument(reflection)?,
    );
    result.map_err(|error| rust_error(module, &error))
}

/// Return the excess attenuation of a direct and a reflected ray, in decibels.
///
/// The wavenumber is in radians for each unit of length. `reflection` is the coefficient of
/// the ground.
/// The calculation is in single precision.
#[pyfunction(pass_module)]
fn two_ray_excess_attenuation_f32<'py>(
    module: &Bound<'py, PyModule>,
    source_height: f32,
    receiver_height: f32,
    distance: f32,
    wavenumber: f32,
    reflection: &Bound<'py, PyAny>,
) -> PyResult<f32> {
    let result = core::two_ray_excess_attenuation::<f32>(
        source_height,
        receiver_height,
        distance,
        wavenumber,
        complex_argument(reflection)?,
    );
    result.map_err(|error| rust_error(module, &error))
}

/// Return the signed path difference over a thin barrier edge.
///
/// Each point is a pair `(x, y)` with `y` up. The result is positive when the edge is above
/// the line of sight.
#[pyfunction(pass_module)]
fn barrier_path_difference<'py>(
    module: &Bound<'py, PyModule>,
    source: &Bound<'py, PyAny>,
    edge: &Bound<'py, PyAny>,
    receiver: &Bound<'py, PyAny>,
) -> PyResult<f64> {
    let result = core::barrier_path_difference::<f64>(
        point(module, "source", source)?,
        point(module, "edge", edge)?,
        point(module, "receiver", receiver)?,
    );
    result.map_err(|error| rust_error(module, &error))
}

/// Return the signed path difference over a thin barrier edge.
///
/// Each point is a pair `(x, y)` with `y` up. The result is positive when the edge is above
/// the line of sight.
/// The calculation is in single precision.
#[pyfunction(pass_module)]
fn barrier_path_difference_f32<'py>(
    module: &Bound<'py, PyModule>,
    source: &Bound<'py, PyAny>,
    edge: &Bound<'py, PyAny>,
    receiver: &Bound<'py, PyAny>,
) -> PyResult<f32> {
    let result = core::barrier_path_difference::<f32>(
        point(module, "source", source)?,
        point(module, "edge", edge)?,
        point(module, "receiver", receiver)?,
    );
    result.map_err(|error| rust_error(module, &error))
}

/// Return the level at the receiver, in decibels.
///
/// The result is the power level plus the correction minus the sum of the attenuations.
#[pyfunction(pass_module)]
fn receiver_level<'py>(
    module: &Bound<'py, PyModule>,
    sound_power_level: f64,
    directivity_correction: f64,
    attenuations: &Bound<'py, PyAny>,
) -> PyResult<f64> {
    let result = core::receiver_level::<f64>(
        sound_power_level,
        directivity_correction,
        &numbers::<f64>(attenuations)?,
    );
    result.map_err(|error| rust_error(module, &error))
}

/// Return the level at the receiver, in decibels.
///
/// The result is the power level plus the correction minus the sum of the attenuations.
/// The calculation is in single precision.
#[pyfunction(pass_module)]
fn receiver_level_f32<'py>(
    module: &Bound<'py, PyModule>,
    sound_power_level: f32,
    directivity_correction: f32,
    attenuations: &Bound<'py, PyAny>,
) -> PyResult<f32> {
    let result = core::receiver_level::<f32>(
        sound_power_level,
        directivity_correction,
        &numbers::<f32>(attenuations)?,
    );
    result.map_err(|error| rust_error(module, &error))
}

/// Return the A-weighted level of band levels, in decibels.
///
/// The caller gives one correction for each band, in decibels.
#[pyfunction(pass_module)]
fn a_weighted_level<'py>(
    module: &Bound<'py, PyModule>,
    band_levels: &Bound<'py, PyAny>,
    a_corrections: &Bound<'py, PyAny>,
) -> PyResult<f64> {
    let result = core::a_weighted_level::<f64>(
        &numbers::<f64>(band_levels)?,
        &numbers::<f64>(a_corrections)?,
    );
    result.map_err(|error| rust_error(module, &error))
}

/// Return the A-weighted level of band levels, in decibels.
///
/// The caller gives one correction for each band, in decibels.
/// The calculation is in single precision.
#[pyfunction(pass_module)]
fn a_weighted_level_f32<'py>(
    module: &Bound<'py, PyModule>,
    band_levels: &Bound<'py, PyAny>,
    a_corrections: &Bound<'py, PyAny>,
) -> PyResult<f32> {
    let result = core::a_weighted_level::<f32>(
        &numbers::<f32>(band_levels)?,
        &numbers::<f32>(a_corrections)?,
    );
    result.map_err(|error| rust_error(module, &error))
}

/// Adds every function to the module.
pub(crate) fn register(module: &Bound<'_, PyModule>) -> PyResult<()> {
    register_real(module)?;
    for function in [
        wrap_pyfunction!(delany_bazley_impedance, module)?,
        wrap_pyfunction!(delany_bazley_impedance_f32, module)?,
        wrap_pyfunction!(plane_wave_reflection_coefficient, module)?,
        wrap_pyfunction!(plane_wave_reflection_coefficient_f32, module)?,
        wrap_pyfunction!(two_ray_excess_attenuation, module)?,
        wrap_pyfunction!(two_ray_excess_attenuation_f32, module)?,
        wrap_pyfunction!(barrier_path_difference, module)?,
        wrap_pyfunction!(barrier_path_difference_f32, module)?,
        wrap_pyfunction!(receiver_level, module)?,
        wrap_pyfunction!(receiver_level_f32, module)?,
        wrap_pyfunction!(a_weighted_level, module)?,
        wrap_pyfunction!(a_weighted_level_f32, module)?,
    ] {
        module.add_function(function)?;
    }
    Ok(())
}
