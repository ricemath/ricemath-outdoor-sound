//! The generic `_propagate` entry: one Python function that calls a `_propagate` function of the
//! crate by name. The Python package builds the uncertain result from the gradient with the
//! arithmetic of the caller.

use pyo3::exceptions::PyValueError;
use pyo3::prelude::*;
use ricemath_outdoor_sound as core;
use ricemath_outdoor_sound::uncertain::{Propagated, UncertainError};
use ricemath_outdoor_sound::{Error, Float};

use crate::rust_error;

/// One output: value, standard deviation, gradient and the input of a `near_limit` warning.
type Output = (f64, f64, Vec<f64>, Option<&'static str>);

/// Reads the arrays as fixed arrays and calls the function.
fn call<T: Float + Copy, const N: usize, R>(
    values: &[f64],
    std_devs: &[f64],
    correlation: Option<&Vec<Vec<f64>>>,
    function: impl Fn(&[T; N], &[T; N], Option<&[[T; N]; N]>) -> Result<R, UncertainError>,
) -> Option<Result<R, UncertainError>> {
    let cast = |slice: &[f64]| -> Option<[T; N]> {
        <[T; N]>::try_from(slice.iter().map(|v| T::from_f64(*v)).collect::<Vec<T>>()).ok()
    };
    let v = cast(values)?;
    let s = cast(std_devs)?;
    let Some(rows) = correlation else {
        return Some(function(&v, &s, None));
    };
    let matrix: Vec<[T; N]> = rows.iter().map(|row| cast(row)).collect::<Option<_>>()?;
    let matrix = <[[T; N]; N]>::try_from(matrix).ok()?;
    Some(function(&v, &s, Some(&matrix)))
}

/// The outputs of a `Propagated`.
fn output<T: Float, const N: usize>(p: &Propagated<T, N>) -> Output {
    (
        p.output.value.to_f64(),
        p.output.std_dev.to_f64(),
        p.gradient.iter().map(|g| g.to_f64()).collect(),
        p.output.warning.map(|w| w.input),
    )
}

/// The exception of an uncertain error.
fn uncertain_error(module: &Bound<'_, PyModule>, error: &UncertainError) -> PyErr {
    match *error {
        UncertainError::BadStdDev { input } => rust_error(
            module,
            &Error::InvalidInput {
                name: if input.is_empty() { "std_dev" } else { input },
                reason: "std_dev is negative, infinite or NaN",
            },
        ),
        UncertainError::BadCorrelation { reason } => rust_error(
            module,
            &Error::InvalidInput {
                name: "correlation",
                reason,
            },
        ),
        UncertainError::Unavailable(u) => rust_error(module, &Error::NoValue { reason: u.reason }),
        UncertainError::Plain(ref e) => rust_error(module, e),
        _ => rust_error(module, &Error::NoValue { reason: "unknown uncertain error" }),
    }
}

/// Calls `<name>_propagate` and gives the outputs: one for a real function, two (real part and
/// imaginary part) for a complex one.
#[pyfunction(pass_module)]
#[pyo3(signature = (name, single, values, std_devs, correlation=None))]
pub(crate) fn propagate_native(
    module: &Bound<'_, PyModule>,
    name: &str,
    single: bool,
    values: Vec<f64>,
    std_devs: Vec<f64>,
    correlation: Option<Vec<Vec<f64>>>,
) -> PyResult<Vec<Output>> {
    let corr = correlation.as_ref();
    let (v, s) = (values.as_slice(), std_devs.as_slice());
    macro_rules! arm {
        ($path:path, $n:literal, real) => {{
            let r = if single {
                call::<f32, $n, _>(v, s, corr, |a, b, c| $path(a, b, c).map(|p| vec![output(&p)]))
            } else {
                call::<f64, $n, _>(v, s, corr, |a, b, c| $path(a, b, c).map(|p| vec![output(&p)]))
            };
            r
        }};
        ($path:path, $n:literal, complex) => {{
            let r = if single {
                call::<f32, $n, _>(v, s, corr, |a, b, c| {
                    $path(a, b, c).map(|z| vec![output(&z.re), output(&z.im)])
                })
            } else {
                call::<f64, $n, _>(v, s, corr, |a, b, c| {
                    $path(a, b, c).map(|z| vec![output(&z.re), output(&z.im)])
                })
            };
            r
        }};
    }
    let result = match name {
        "saturation_pressure_ratio" => arm!(core::absorption::saturation_pressure_ratio_propagate, 1, real),
        "molar_concentration_water_vapour" => arm!(core::absorption::molar_concentration_water_vapour_propagate, 3, real),
        "relaxation_frequency_oxygen" => arm!(core::absorption::relaxation_frequency_oxygen_propagate, 2, real),
        "relaxation_frequency_nitrogen" => arm!(core::absorption::relaxation_frequency_nitrogen_propagate, 3, real),
        "attenuation_coefficient" => arm!(core::absorption::attenuation_coefficient_propagate, 4, real),
        "barrier_path_difference" => arm!(core::barrier::barrier_path_difference_propagate, 6, real),
        "fresnel_number" => arm!(core::barrier::fresnel_number_propagate, 2, real),
        "barrier_attenuation" => arm!(core::barrier::barrier_attenuation_propagate, 5, real),
        "kurze_anderson_attenuation" => arm!(core::barrier::kurze_anderson_attenuation_propagate, 1, real),
        "meteorological_correction" => arm!(core::budget::meteorological_correction_propagate, 4, real),
        "ground_attenuation_alternative" => arm!(core::budget::ground_attenuation_alternative_propagate, 2, real),
        "path_length_difference" => arm!(core::ground::path_length_difference_propagate, 3, real),
        "specular_cos_angle" => arm!(core::ground::specular_cos_angle_propagate, 3, real),
        "two_ray_excess_attenuation" => arm!(core::ground::two_ray_excess_attenuation_propagate, 6, real),
        "delany_bazley_impedance" => arm!(core::reflection::delany_bazley_impedance_propagate, 2, complex),
        "plane_wave_reflection_coefficient" => arm!(core::reflection::plane_wave_reflection_coefficient_propagate, 3, complex),
        "ray_radius_of_curvature" => arm!(core::refraction::ray_radius_of_curvature_propagate, 3, real),
        "ray_height" => arm!(core::refraction::ray_height_propagate, 4, real),
        "shadow_zone_distance" => arm!(core::refraction::shadow_zone_distance_propagate, 4, real),
        "point_source_level" => arm!(core::spreading::point_source_level_propagate, 3, real),
        "divergence_between" => arm!(core::spreading::divergence_between_propagate, 2, real),
        "line_source_level" => arm!(core::spreading::line_source_level_propagate, 2, real),
        "finite_line_source_level" => arm!(core::spreading::finite_line_source_level_propagate, 4, real),
        _ => return Err(PyValueError::new_err("unknown function name")),
    };
    match result {
        None => Err(PyValueError::new_err("wrong number of values or correlation rows")),
        Some(Ok(outputs)) => Ok(outputs),
        Some(Err(error)) => Err(uncertain_error(module, &error)),
    }
}
