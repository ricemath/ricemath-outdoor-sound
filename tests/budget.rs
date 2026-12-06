//! Replay routes O and X and route P properties of the combination equations.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::budget::{
    a_weighted_level, ground_attenuation_alternative, meteorological_correction, receiver_level,
};
use ricemath_outdoor_sound::{Error, Float};

fn replay_all<T: Float>() {
    let r = common::replay::<T, _>("receiver_level", |_, a| receiver_level(a[0], a[1], &a[2..]));
    assert_eq!((r.rows, r.error_rows), (8, 3));
    let r = common::replay::<T, _>("meteorological_correction", |_, a| {
        meteorological_correction(a[0], a[1], a[2], a[3])
    });
    assert_eq!((r.rows, r.error_rows), (26, 8));
    let r = common::replay::<T, _>("a_weighted_level", |_, a| {
        let (l, c) = common::halves(a);
        a_weighted_level(l, c)
    });
    assert_eq!((r.rows, r.error_rows), (9, 3));
    let r = common::replay::<T, _>("ground_attenuation_alternative", |_, a| {
        ground_attenuation_alternative(a[0], a[1])
    });
    assert_eq!((r.rows, r.error_rows), (31, 6));
}

#[test]
fn replay_f64() {
    replay_all::<f64>();
}

#[test]
fn replay_f32() {
    replay_all::<f32>();
}

#[test]
fn receiver_level_is_independent_of_attenuation_order() {
    let a = receiver_level(100.0_f64, 3.0, &[10.3, -2.1, 5.7, 0.02]).unwrap();
    let b = receiver_level(100.0_f64, 3.0, &[0.02, 5.7, -2.1, 10.3]).unwrap();
    assert!((a - b).abs() <= 1e-12);
    assert!(common::close(
        receiver_level(100.0, 3.0, &[]).unwrap(),
        103.0,
        0.0
    ));
}

#[test]
fn meteorological_correction_is_continuous_and_tends_to_c0() {
    let threshold = 10.0 * (2.0 + 3.0);
    for d in [1.0, threshold] {
        assert!(common::close(
            meteorological_correction(3.0_f64, 2.0, 3.0, d).unwrap(),
            0.0,
            0.0,
        ));
    }
    let above = meteorological_correction(3.0_f64, 2.0, 3.0, threshold + 1e-10).unwrap();
    assert!((0.0..1e-10).contains(&above));
    let far = meteorological_correction(3.0_f64, 2.0, 3.0, 1e16).unwrap();
    assert!((far - 3.0).abs() < 1e-12);
}

#[test]
fn equal_bands_add_energy_at_extreme_levels() {
    for level in [-3500.0_f64, 0.0, 65.0, 3500.0] {
        for n in 1..=8 {
            let bands = [level; 8];
            let corrections = [0.0; 8];
            let actual = a_weighted_level(&bands[..n], &corrections[..n]).unwrap();
            let count = u32::try_from(n).unwrap();
            let expected = level + 10.0 * f64::from(count).log10();
            assert!((actual - expected).abs() <= 1e-12);
        }
    }
}

#[test]
fn ground_attenuation_has_zero_height_limit_and_short_range_floor() {
    for distance in [1e-6_f64, 1.0, 100.0, 1e30] {
        assert!(common::close(
            ground_attenuation_alternative(0.0, distance).unwrap(),
            4.8,
            0.0,
        ));
    }
    assert!(common::close(
        ground_attenuation_alternative(1.0_f64, 1.0).unwrap(),
        0.0,
        0.0,
    ));
}

#[test]
fn slice_checks_name_the_first_invalid_argument() {
    for (levels, corrections, want) in [
        (&[][..], &[][..], "band_levels"),
        (&[f64::NAN][..], &[][..], "band_levels"),
        (&[1.0][..], &[][..], "a_corrections"),
        (&[1.0][..], &[0.0, 0.0][..], "a_corrections"),
        (&[1.0][..], &[f64::INFINITY][..], "a_corrections"),
    ] {
        assert!(matches!(a_weighted_level(levels, corrections),
            Err(Error::InvalidInput { name, .. }) if name == want));
    }
    assert!(matches!(
        receiver_level(f64::NAN, f64::NAN, &[f64::NAN]),
        Err(Error::InvalidInput {
            name: "sound_power_level",
            ..
        })
    ));
    assert!(matches!(
        receiver_level(0.0, f64::NAN, &[f64::NAN]),
        Err(Error::InvalidInput {
            name: "directivity_correction",
            ..
        })
    ));
}

#[test]
fn non_finite_results_are_errors() {
    assert!(matches!(
        receiver_level(f64::MAX, f64::MAX, &[]),
        Err(Error::NoValue { .. })
    ));
    assert!(matches!(
        a_weighted_level(&[f64::MAX], &[f64::MAX]),
        Err(Error::NoValue { .. })
    ));
}

#[test]
fn f32_agrees_with_f64() {
    let pairs = [
        (
            receiver_level(100.0_f32, 3.0, &[10.3, 5.7]).unwrap(),
            receiver_level(100.0_f64, 3.0, &[10.3, 5.7]).unwrap(),
        ),
        (
            meteorological_correction(3.0_f32, 2.0, 3.0, 1000.0).unwrap(),
            meteorological_correction(3.0_f64, 2.0, 3.0, 1000.0).unwrap(),
        ),
        (
            a_weighted_level(&[60.0_f32, 65.0, 70.0], &[-10.0, -3.0, 0.0]).unwrap(),
            a_weighted_level(&[60.0_f64, 65.0, 70.0], &[-10.0, -3.0, 0.0]).unwrap(),
        ),
        (
            ground_attenuation_alternative(1.0_f32, 100.0).unwrap(),
            ground_attenuation_alternative(1.0_f64, 100.0).unwrap(),
        ),
    ];
    for (single, double) in pairs {
        assert!((f64::from(single) - double).abs() < 1e-4);
    }
}
