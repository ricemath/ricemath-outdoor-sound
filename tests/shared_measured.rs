//! The shared `num_core::measured` types go into the `_u` functions with no conversion.

use num_core::measured::Measured;
use ricemath_outdoor_sound::uncertain::UncertainError;
use ricemath_outdoor_sound::spreading::line_source_level_u;

#[test]
fn shared_measured_goes_into_a_u_function() {
    let a = Measured::new(100.0_f64, 1.0).expect("valid");
    let b = Measured::new(50.0_f64, 0.5).expect("valid");
    let r = line_source_level_u(a, b).expect("result");
    assert!(r.std_dev > 0.0);
}

#[test]
fn from_fraction_gives_no_uncertainty() {
    let f = num_core::Fraction::new(1, 2).expect("fraction");
    let m = Measured::<f64>::from_fraction(f).expect("float");
    assert_eq!(m.std_dev().to_bits(), 0.0_f64.to_bits());
    assert_eq!(m.value().to_bits(), 0.5_f64.to_bits());
    let f2 = ricemath_outdoor_sound::uncertain::Fraction::new(1, 4).expect("fraction");
    assert!(Measured::<f32>::from_fraction(f2).is_some());
}

#[test]
fn shared_error_text_is_the_same() {
    let e = Measured::new(1.0_f64, -1.0).expect_err("bad");
    let local = UncertainError::from(e);
    assert_eq!(local.to_string(), "std_dev is negative, infinite or NaN");
}
