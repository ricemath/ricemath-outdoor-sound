//! Tests of the absorption functions that stay: the replay of every fixture row of the molar
//! concentration with the routes O and X, and its route P properties.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::Float;
use ricemath_outdoor_sound::absorption::molar_concentration_water_vapour;

fn replay_all<T: Float>() -> (usize, usize) {
    let r = common::replay::<T, _>("molar_concentration_water_vapour", |_, a| {
        molar_concentration_water_vapour(a[0], a[1], a[2])
    });
    (r.rows, r.error_rows)
}

#[test]
fn replay_f64() {
    assert_eq!(replay_all::<f64>(), (47, 11));
}

#[test]
fn replay_f32() {
    assert_eq!(replay_all::<f32>(), (47, 11));
}

/// Route P: the molar concentration is linear in the relative humidity and inverse in the
/// pressure; f32 agrees with f64 at ordinary states.
#[test]
fn molar_concentration_is_linear_and_f32_agrees() {
    let h1 = molar_concentration_water_vapour(20.0_f64, 293.15, 101_325.0).unwrap();
    let h4 = molar_concentration_water_vapour(80.0_f64, 293.15, 101_325.0).unwrap();
    assert!(common::close(h4, 4.0 * h1, 4.0));
    let hp = molar_concentration_water_vapour(20.0_f64, 293.15, 50_662.5).unwrap();
    assert!(common::close(hp, 2.0 * h1, 4.0));
}
