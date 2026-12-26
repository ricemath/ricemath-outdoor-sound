//! The withdrawn functions give `Error::NoValue` for every input, and the functions that stay
//! keep a value (owner decision of 2026-12-25, `docs/WITHDRAWN.md`).

use ricemath_outdoor_sound::Error;
use ricemath_outdoor_sound::absorption::{
    attenuation_coefficient, attenuation_coefficient_propagate, attenuation_coefficient_u,
    molar_concentration_water_vapour, relaxation_frequency_nitrogen,
    relaxation_frequency_nitrogen_propagate, relaxation_frequency_nitrogen_u,
    relaxation_frequency_oxygen, relaxation_frequency_oxygen_propagate,
    relaxation_frequency_oxygen_u, saturation_pressure_ratio, saturation_pressure_ratio_propagate,
    saturation_pressure_ratio_u,
};
use ricemath_outdoor_sound::barrier::{
    barrier_attenuation, barrier_path_difference, fresnel_number, kurze_anderson_attenuation,
};
use ricemath_outdoor_sound::budget::{
    a_weighted_level, ground_attenuation_alternative, meteorological_correction,
    meteorological_correction_propagate, meteorological_correction_u, receiver_level,
};
use ricemath_outdoor_sound::uncertain::{Measured, UncertainError};

fn m(v: f64) -> Measured<f64> {
    Measured::new(v, 0.1).unwrap()
}

fn withdrawn<T>(r: &Result<T, Error>) -> bool {
    matches!(r, Err(Error::NoValue { reason }) if *reason == "withdrawn: no clear free source, see docs/WITHDRAWN.md")
}

fn withdrawn_u<T>(r: &Result<T, UncertainError>) -> bool {
    matches!(r, Err(UncertainError::Plain(Error::NoValue { reason })) if *reason == "withdrawn: no clear free source, see docs/WITHDRAWN.md")
}

#[test]
fn withdrawn_functions_return_the_error_for_every_input() {
    // A normal input and a wrong one for each plain function.
    for x in [1.0_f64, -1.0, 0.0, f64::NAN] {
        assert!(withdrawn(&saturation_pressure_ratio(x)));
        assert!(withdrawn(&relaxation_frequency_oxygen(x, x)));
        assert!(withdrawn(&relaxation_frequency_nitrogen(x, x, x)));
        assert!(withdrawn(&attenuation_coefficient(x, x, x, x)));
        assert!(withdrawn(&meteorological_correction(x, x, x, x)));
    }
    assert!(withdrawn(&attenuation_coefficient(
        1000.0_f32, 293.15, 50.0, 101_325.0
    )));
}

#[test]
fn dependent_forms_return_the_error_for_every_input() {
    assert!(withdrawn_u(&saturation_pressure_ratio_propagate(
        &[293.15],
        &[0.1],
        None
    )));
    assert!(withdrawn_u(&saturation_pressure_ratio_u(m(293.15))));
    assert!(withdrawn_u(&relaxation_frequency_oxygen_propagate(
        &[1.0, 101_325.0],
        &[0.1; 2],
        None
    )));
    assert!(withdrawn_u(&relaxation_frequency_oxygen_u(
        m(1.0),
        m(101_325.0)
    )));
    assert!(withdrawn_u(&relaxation_frequency_nitrogen_propagate(
        &[1.0, 293.15, 101_325.0],
        &[0.1; 3],
        None
    )));
    assert!(withdrawn_u(&relaxation_frequency_nitrogen_u(
        m(1.0),
        m(293.15),
        m(101_325.0)
    )));
    assert!(withdrawn_u(&attenuation_coefficient_propagate(
        &[1000.0, 293.15, 50.0, 101_325.0],
        &[0.1; 4],
        None
    )));
    assert!(withdrawn_u(&attenuation_coefficient_u(
        m(1000.0),
        m(293.15),
        m(50.0),
        m(101_325.0)
    )));
    assert!(withdrawn_u(&meteorological_correction_propagate(
        &[2.0, 2.0, 1.5, 100.0],
        &[0.1; 4],
        None
    )));
    assert!(withdrawn_u(&meteorological_correction_u(
        m(2.0),
        m(2.0),
        m(1.5),
        m(100.0)
    )));
    // A wrong input gives the same error.
    assert!(withdrawn_u(&saturation_pressure_ratio_u(m(-5.0))));
}

#[test]
fn functions_that_stay_keep_a_value() {
    let h = molar_concentration_water_vapour(50.0_f64, 293.15, 101_325.0).unwrap();
    assert!((h - 1.153).abs() < 1e-3);
    assert!(
        barrier_attenuation(1.0_f64, 0.5, 20.0, 40.0, 1.0)
            .unwrap()
            .is_finite()
    );
    assert!(barrier_path_difference([0.0_f64, 0.0], [5.0, 3.0], [10.0, 0.0]).unwrap() > 0.0);
    assert!((fresnel_number(1.0_f64, 0.5).unwrap() - 4.0).abs() < 1e-12);
    assert!(kurze_anderson_attenuation(1.0_f64).unwrap().is_finite());
    assert!(
        a_weighted_level(&[60.0_f64, 65.0], &[-10.0, -3.0])
            .unwrap()
            .is_finite()
    );
    assert!(
        ground_attenuation_alternative(1.0_f64, 100.0)
            .unwrap()
            .is_finite()
    );
    assert!((receiver_level(100.0_f64, 3.0, &[10.0, 5.0]).unwrap() - 88.0).abs() < 1e-12);
}
