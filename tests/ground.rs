//! Replay and independent property tests for two-ray ground effect.
#[cfg(test)]
mod common;

use ricemath_outdoor_sound::ground::{
    path_length_difference, specular_cos_angle, two_ray_excess_attenuation,
};
use ricemath_outdoor_sound::{Complex, Error, Float};

fn replay<T: Float>() {
    let r = common::replay::<T, _>("path_length_difference", |_, a| {
        path_length_difference(a[0], a[1], a[2])
    });
    assert_eq!((r.rows, r.error_rows), (18, 10));
    let r = common::replay::<T, _>("specular_cos_angle", |_, a| {
        specular_cos_angle(a[0], a[1], a[2])
    });
    assert_eq!((r.rows, r.error_rows), (18, 10));
    let r = common::replay::<T, _>("two_ray_excess_attenuation", |_, a| {
        two_ray_excess_attenuation(a[0], a[1], a[2], a[3], common::complex(&a[4..6]))
    });
    assert_eq!((r.rows, r.error_rows), (71, 11));
}

#[test]
fn replay_f64() {
    replay::<f64>();
}

#[test]
fn replay_f32() {
    replay::<f32>();
}

#[test]
fn zero_reflection_is_free_field() {
    for distance in [1.0, 50.0, 1e8] {
        let a =
            two_ray_excess_attenuation(2.0, 1.0, distance, 3.0, Complex::new(0.0, 0.0)).unwrap();
        assert!(common::within(a.abs(), 0.0));
    }
}

#[test]
fn constructive_phase_matches_spherical_wave_sum() {
    let (hs, hr, d) = (2.0_f64, 1.0_f64, 50.0_f64);
    let r1 = d.hypot(hs - hr);
    let r2 = d.hypot(hs + hr);
    let k = 2.0 * core::f64::consts::PI / (r2 - r1);
    let a = two_ray_excess_attenuation(hs, hr, d, k, Complex::new(1.0, 0.0)).unwrap();
    let expected = -20.0 * (1.0 + r1 / r2).log10();
    assert!(common::within((a - expected).abs(), 1e-9));
}

#[test]
fn far_field_geometry() {
    let delta = path_length_difference(2.0, 1.0, 1e4).unwrap();
    assert!(common::within((delta / (4.0 / 1e4) - 1.0_f64).abs(), 1e-6));
    let near = specular_cos_angle(2.0, 1.0, 1.0).unwrap();
    let far = specular_cos_angle(2.0, 1.0, 1e8).unwrap();
    assert!(far > 0.0 && far < near);
    assert!(common::within(far, 3e-8));
    assert!(common::within(
        path_length_difference(0.0, 1.0, 50.0).unwrap(),
        0.0
    ));
    assert!(common::within(
        specular_cos_angle(0.0, 0.0, 50.0).unwrap(),
        0.0
    ));
}

#[test]
fn invalid_inputs_follow_argument_order() {
    assert!(matches!(
        path_length_difference(-1.0, f64::NAN, 0.0),
        Err(Error::InvalidInput {
            name: "source_height",
            ..
        })
    ));
    assert!(matches!(
        specular_cos_angle(-1.0, 1.0, 50.0),
        Err(Error::InvalidInput {
            name: "source_height",
            ..
        })
    ));
    assert!(matches!(
        two_ray_excess_attenuation(-1.0, 1.0, 50.0, 0.0, Complex::new(f64::NAN, 0.0)),
        Err(Error::InvalidInput {
            name: "source_height",
            ..
        })
    ));
    assert!(matches!(
        two_ray_excess_attenuation(2.0, 1.0, 50.0, 0.0, Complex::new(f64::NAN, 0.0)),
        Err(Error::InvalidInput {
            name: "wavenumber",
            ..
        })
    ));
}

#[test]
fn precision_agrees_at_fifty_metres() {
    let a64 = two_ray_excess_attenuation(2.0_f64, 1.0, 50.0, 3.0, Complex::new(-0.8, 0.1)).unwrap();
    let a32 = two_ray_excess_attenuation(2.0_f32, 1.0, 50.0, 3.0, Complex::new(-0.8, 0.1)).unwrap();
    assert!(common::within((f64::from(a32) - a64).abs(), 1e-3));
}

#[test]
fn destructive_reflection_has_deep_minimum_and_exact_null_has_no_value() {
    let a = two_ray_excess_attenuation(2.0, 1.0, 1e8, 3.0, Complex::new(-1.0, 0.0)).unwrap();
    assert!(a > 100.0);
    assert!(matches!(
        two_ray_excess_attenuation(0.0, 1.0, 50.0, 3.0, Complex::new(-1.0, 0.0)),
        Err(Error::NoValue { .. })
    ));
}
