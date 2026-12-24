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
        _ => rust_error(
            module,
            &Error::NoValue {
                reason: "unknown uncertain error",
            },
        ),
    }
}

/// The inputs of one call.
struct Request {
    single: bool,
    values: Vec<f64>,
    std_devs: Vec<f64>,
    correlation: Option<Vec<Vec<f64>>>,
}

/// What a call gives: `None` for a wrong length, else the outputs or the error.
type Outcome = Option<Result<Vec<Output>, UncertainError>>;

/// Defines the function that calls one `_propagate` function in `f64` or `f32`.
macro_rules! entry {
    ($entry:ident, $path:path, $n:literal, real) => {
        fn $entry(r: &Request) -> Outcome {
            let (v, s, c) = (
                r.values.as_slice(),
                r.std_devs.as_slice(),
                r.correlation.as_ref(),
            );
            if r.single {
                call::<f32, $n, _>(v, s, c, |a, b, m| $path(a, b, m).map(|p| vec![output(&p)]))
            } else {
                call::<f64, $n, _>(v, s, c, |a, b, m| $path(a, b, m).map(|p| vec![output(&p)]))
            }
        }
    };
    ($entry:ident, $path:path, $n:literal, complex) => {
        fn $entry(r: &Request) -> Outcome {
            let (v, s, c) = (
                r.values.as_slice(),
                r.std_devs.as_slice(),
                r.correlation.as_ref(),
            );
            if r.single {
                call::<f32, $n, _>(v, s, c, |a, b, m| {
                    $path(a, b, m).map(|z| vec![output(&z.re), output(&z.im)])
                })
            } else {
                call::<f64, $n, _>(v, s, c, |a, b, m| {
                    $path(a, b, m).map(|z| vec![output(&z.re), output(&z.im)])
                })
            }
        }
    };
}

entry!(
    e_saturation_pressure_ratio,
    core::absorption::saturation_pressure_ratio_propagate,
    1,
    real
);
entry!(
    e_molar_concentration_water_vapour,
    core::absorption::molar_concentration_water_vapour_propagate,
    3,
    real
);
entry!(
    e_relaxation_frequency_oxygen,
    core::absorption::relaxation_frequency_oxygen_propagate,
    2,
    real
);
entry!(
    e_relaxation_frequency_nitrogen,
    core::absorption::relaxation_frequency_nitrogen_propagate,
    3,
    real
);
entry!(
    e_attenuation_coefficient,
    core::absorption::attenuation_coefficient_propagate,
    4,
    real
);
entry!(
    e_barrier_path_difference,
    core::barrier::barrier_path_difference_propagate,
    6,
    real
);
entry!(
    e_fresnel_number,
    core::barrier::fresnel_number_propagate,
    2,
    real
);
entry!(
    e_barrier_attenuation,
    core::barrier::barrier_attenuation_propagate,
    5,
    real
);
entry!(
    e_kurze_anderson_attenuation,
    core::barrier::kurze_anderson_attenuation_propagate,
    1,
    real
);
entry!(
    e_meteorological_correction,
    core::budget::meteorological_correction_propagate,
    4,
    real
);
entry!(
    e_ground_attenuation_alternative,
    core::budget::ground_attenuation_alternative_propagate,
    2,
    real
);
entry!(
    e_path_length_difference,
    core::ground::path_length_difference_propagate,
    3,
    real
);
entry!(
    e_specular_cos_angle,
    core::ground::specular_cos_angle_propagate,
    3,
    real
);
entry!(
    e_two_ray_excess_attenuation,
    core::ground::two_ray_excess_attenuation_propagate,
    6,
    real
);
entry!(
    e_delany_bazley_impedance,
    core::reflection::delany_bazley_impedance_propagate,
    2,
    complex
);
entry!(
    e_plane_wave_reflection_coefficient,
    core::reflection::plane_wave_reflection_coefficient_propagate,
    3,
    complex
);
entry!(
    e_ray_radius_of_curvature,
    core::refraction::ray_radius_of_curvature_propagate,
    3,
    real
);
entry!(
    e_ray_height,
    core::refraction::ray_height_propagate,
    4,
    real
);
entry!(
    e_shadow_zone_distance,
    core::refraction::shadow_zone_distance_propagate,
    4,
    real
);
entry!(
    e_point_source_level,
    core::spreading::point_source_level_propagate,
    3,
    real
);
entry!(
    e_divergence_between,
    core::spreading::divergence_between_propagate,
    2,
    real
);
entry!(
    e_line_source_level,
    core::spreading::line_source_level_propagate,
    2,
    real
);
entry!(
    e_finite_line_source_level,
    core::spreading::finite_line_source_level_propagate,
    4,
    real
);

/// Finds the entry of a function by name.
fn find(name: &str) -> Option<fn(&Request) -> Outcome> {
    Some(match name {
        "saturation_pressure_ratio" => e_saturation_pressure_ratio,
        "molar_concentration_water_vapour" => e_molar_concentration_water_vapour,
        "relaxation_frequency_oxygen" => e_relaxation_frequency_oxygen,
        "relaxation_frequency_nitrogen" => e_relaxation_frequency_nitrogen,
        "attenuation_coefficient" => e_attenuation_coefficient,
        "barrier_path_difference" => e_barrier_path_difference,
        "fresnel_number" => e_fresnel_number,
        "barrier_attenuation" => e_barrier_attenuation,
        "kurze_anderson_attenuation" => e_kurze_anderson_attenuation,
        "meteorological_correction" => e_meteorological_correction,
        "ground_attenuation_alternative" => e_ground_attenuation_alternative,
        "path_length_difference" => e_path_length_difference,
        "specular_cos_angle" => e_specular_cos_angle,
        "two_ray_excess_attenuation" => e_two_ray_excess_attenuation,
        "delany_bazley_impedance" => e_delany_bazley_impedance,
        "plane_wave_reflection_coefficient" => e_plane_wave_reflection_coefficient,
        "ray_radius_of_curvature" => e_ray_radius_of_curvature,
        "ray_height" => e_ray_height,
        "shadow_zone_distance" => e_shadow_zone_distance,
        "point_source_level" => e_point_source_level,
        "divergence_between" => e_divergence_between,
        "line_source_level" => e_line_source_level,
        "finite_line_source_level" => e_finite_line_source_level,
        _ => return None,
    })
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
    let request = Request {
        single,
        values,
        std_devs,
        correlation,
    };
    let entry = find(name).ok_or_else(|| PyValueError::new_err("unknown function name"))?;
    match entry(&request) {
        None => Err(PyValueError::new_err(
            "wrong number of values or correlation rows",
        )),
        Some(Ok(outputs)) => Ok(outputs),
        Some(Err(error)) => Err(uncertain_error(module, &error)),
    }
}
