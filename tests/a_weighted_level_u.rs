//! Analytic uncertainty, plain-result bits and input errors for the A-weighted sum.
#[cfg(test)]
mod common;

use ricemath_outdoor_sound::Error;
use ricemath_outdoor_sound::budget::{a_weighted_level, a_weighted_level_u};
use ricemath_outdoor_sound::uncertain::{Measured, UncertainError};

#[test]
fn energy_fractions_give_the_analytic_standard_deviation() {
    // Corrected energies are in the ratio 1:10; both arguments have that band's slope.
    let bands = [
        Measured::new(60.0_f64, 0.3).unwrap(),
        Measured::new(80.0, 0.4).unwrap(),
    ];
    let corrections = [
        Measured::new(0.0, 0.5).unwrap(),
        Measured::new(-10.0, 0.6).unwrap(),
    ];
    let r = a_weighted_level_u(&bands, &corrections, &mut [0.0; 4]).unwrap();
    let expected = ((0.3_f64.powi(2) + 0.5_f64.powi(2)) / 121.0
        + 100.0 * (0.4_f64.powi(2) + 0.6_f64.powi(2)) / 121.0)
        .sqrt();
    assert!((r.std_dev - expected).abs() <= 1e-6 * expected);
    assert_eq!(
        r.value.to_bits(),
        a_weighted_level(&[60.0_f64, 80.0], &[0.0, -10.0])
            .unwrap()
            .to_bits()
    );
    assert!(r.warning.is_none());
}

#[test]
fn exact_inputs_extreme_levels_and_long_lists_preserve_plain_bits() {
    for level in [-3500.0_f64, 0.0, 3500.0] {
        let bands = [Measured::exact(level); 129];
        let corrections = [Measured::exact(-3.0); 129];
        let r = a_weighted_level_u(&bands, &corrections, &mut [0.0; 260]).unwrap();
        let plain = a_weighted_level(&[level; 129], &[-3.0; 129]).unwrap();
        assert_eq!(r.value.to_bits(), plain.to_bits());
        assert_eq!(r.std_dev.to_bits(), 0.0_f64.to_bits());
    }
    let r = a_weighted_level_u(
        &[Measured::new(380.0_f32, 1.0).unwrap(); 2],
        &[Measured::exact(-3.0); 2],
        &mut [0.0; 4],
    )
    .unwrap();
    assert_eq!(
        r.value.to_bits(),
        a_weighted_level(&[380.0_f32; 2], &[-3.0; 2])
            .unwrap()
            .to_bits()
    );
    assert!((r.std_dev - 0.5_f32.sqrt()).abs() <= 1e-6);
    // f32 addition rounds here; slope normalization must use f64 corrected levels.
    let r = a_weighted_level_u(
        &[Measured::new(1e20_f32, 3.0).unwrap()],
        &[Measured::new(3e20_f32, 4.0).unwrap()],
        &mut [0.0; 2],
    )
    .unwrap();
    assert_eq!(
        r.value.to_bits(),
        a_weighted_level(&[1e20_f32], &[3e20_f32])
            .unwrap()
            .to_bits()
    );
    assert!((r.std_dev - 5.0).abs() <= 1e-6);
}

#[test]
fn a_dominant_band_and_single_band_have_the_expected_slopes() {
    let r = a_weighted_level_u(
        &[
            Measured::new(3500.0_f64, 3.0).unwrap(),
            Measured::new(-3500.0, 9.0).unwrap(),
        ],
        &[Measured::new(0.0, 4.0).unwrap(); 2],
        &mut [0.0; 4],
    )
    .unwrap();
    assert!((r.std_dev - 5.0).abs() < 1e-12);
    let r = a_weighted_level_u(
        &[Measured::new(-3500.0_f64, 3.0).unwrap()],
        &[Measured::new(1.0, 4.0).unwrap()],
        &mut [0.0; 2],
    )
    .unwrap();
    assert!((r.std_dev - 5.0).abs() < 1e-12);
}

#[test]
fn errors_name_the_plain_argument_and_short_scratch_is_rejected() {
    let exact = Measured::<f64>::exact;
    for (bands, corrections, name) in [
        (vec![], vec![], "band_levels"),
        (vec![exact(f64::NAN)], vec![], "band_levels"),
        (vec![exact(1.0)], vec![], "a_corrections"),
        (
            vec![exact(1.0)],
            vec![exact(f64::INFINITY)],
            "a_corrections",
        ),
    ] {
        assert!(
            matches!(a_weighted_level_u(&bands, &corrections, &mut [0.0; 4]),
            Err(UncertainError::Plain(Error::InvalidInput { name: got, .. })) if got == name)
        );
    }
    assert!(matches!(
        a_weighted_level_u(&[exact(1.0)], &[exact(0.0)], &mut [0.0; 1]),
        Err(UncertainError::Unavailable(_))
    ));
    assert!(matches!(
        a_weighted_level_u(&[exact(f64::MAX)], &[exact(f64::MAX)], &mut [0.0; 2]),
        Err(UncertainError::Plain(Error::NoValue { .. }))
    ));
    assert!(matches!(
        a_weighted_level_u(
            &[Measured::new(0.0_f32, f32::MAX).unwrap()],
            &[Measured::new(0.0_f32, f32::MAX).unwrap()],
            &mut [0.0; 2]
        ),
        Err(UncertainError::Unavailable(_))
    ));
}
