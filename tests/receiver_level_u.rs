//! `receiver_level_u`: value bits of the plain call, standard deviation of the first-order rule.
use ricemath_outdoor_sound::budget::{receiver_level, receiver_level_u};
use ricemath_outdoor_sound::uncertain::Measured;

#[test]
fn value_is_plain_and_std_dev_is_the_root_sum_of_squares() {
    let m = |v: f64, s: f64| Measured::new(v, s).unwrap();
    let a = [m(20.0, 1.0), m(5.0, 2.0), m(7.5, 0.0)];
    let r = receiver_level_u(m(100.0, 0.5), m(3.0, 0.25), &a).unwrap();
    let plain = receiver_level(100.0_f64, 3.0, &[20.0, 5.0, 7.5]).unwrap();
    assert_eq!(r.value.to_bits(), plain.to_bits());
    let want = (0.25_f64 + 0.0625 + 1.0 + 4.0).sqrt();
    assert!((r.std_dev - want).abs() <= 1e-12 * want);
    assert!(r.warning.is_none());
}

#[test]
fn plain_error_and_empty_list() {
    let m = |v: f64| Measured::exact(v);
    assert!(receiver_level_u(m(f64::NAN), m(0.0), &[]).is_err());
    let r = receiver_level_u(m(10.0), m(1.0), &[]).unwrap();
    assert_eq!(r.std_dev.to_bits(), 0.0_f64.to_bits());
}
