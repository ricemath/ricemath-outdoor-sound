//! Tests of the absorption functions (seed): the replay of every fixture row with the routes O
//! and X, and the route P properties of the ISO 9613-1 equations.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::Float;
use ricemath_outdoor_sound::absorption::{
    attenuation_coefficient, molar_concentration_water_vapour, relaxation_frequency_nitrogen,
    relaxation_frequency_oxygen, saturation_pressure_ratio,
};

fn counts(r: &common::Report) -> (usize, usize) {
    (r.rows, r.error_rows)
}

fn replay_all<T: Float>() -> [(usize, usize); 5] {
    [
        counts(&common::replay::<T, _>(
            "saturation_pressure_ratio",
            |_, a| saturation_pressure_ratio(a[0]),
        )),
        counts(&common::replay::<T, _>(
            "molar_concentration_water_vapour",
            |_, a| molar_concentration_water_vapour(a[0], a[1], a[2]),
        )),
        counts(&common::replay::<T, _>(
            "relaxation_frequency_oxygen",
            |_, a| relaxation_frequency_oxygen(a[0], a[1]),
        )),
        counts(&common::replay::<T, _>(
            "relaxation_frequency_nitrogen",
            |_, a| relaxation_frequency_nitrogen(a[0], a[1], a[2]),
        )),
        counts(&common::replay::<T, _>(
            "attenuation_coefficient",
            |_, a| attenuation_coefficient(a[0], a[1], a[2], a[3]),
        )),
    ]
}

#[test]
fn replay_f64() {
    assert_eq!(
        replay_all::<f64>(),
        [(16, 4), (47, 11), (31, 7), (41, 11), (116, 15)]
    );
}

#[test]
fn replay_f32() {
    assert_eq!(
        replay_all::<f32>(),
        [(16, 4), (47, 11), (31, 7), (41, 11), (115, 15)]
    );
}

/// Route P: the attenuation rises with the frequency, and far above both relaxation
/// frequencies it is the classical term `8.686 f^2 1.84e-11 (pr / pa) tau^(1/2)`.
#[test]
fn attenuation_rises_and_tends_to_the_classical_term() {
    let mut last = 0.0_f64;
    for f in [10.0, 63.0, 125.0, 500.0, 1000.0, 4000.0, 16_000.0, 1e5] {
        let a = attenuation_coefficient(f, 283.15, 70.0, 101_325.0).unwrap();
        assert!(a > last, "{f}");
        last = a;
    }
    let (f, t, p) = (1e7_f64, 293.15, 90_000.0);
    let classical = 8.686 * f * f * 1.84e-11 * (101_325.0 / p) * Float::sqrt(t / 293.15);
    let a = attenuation_coefficient(f, t, 50.0, p).unwrap();
    assert!(Float::abs(a / classical - 1.0) < 1e-3);
}

/// Route P: the relaxation frequencies are proportional to the pressure at a fixed molar
/// concentration, and dry air gives 24 (pa / pr) and 9 (pa / pr) tau^(-1/2).
#[test]
fn relaxation_frequencies_scale_with_pressure() {
    for h in [0.0_f64, 0.5, 2.3] {
        let o1 = relaxation_frequency_oxygen(h, 50_000.0).unwrap();
        let o2 = relaxation_frequency_oxygen(h, 100_000.0).unwrap();
        assert!(common::close(o2, 2.0 * o1, 4.0));
        let n1 = relaxation_frequency_nitrogen(h, 300.0, 50_000.0).unwrap();
        let n2 = relaxation_frequency_nitrogen(h, 300.0, 100_000.0).unwrap();
        assert!(common::close(n2, 2.0 * n1, 4.0));
    }
    let o = relaxation_frequency_oxygen(0.0_f32, 101_325.0).unwrap();
    assert!(common::close(o, 24.0, 2.0));
    let n = relaxation_frequency_nitrogen(0.0_f64, 4.0 * 293.15, 101_325.0).unwrap();
    assert!(common::close(n, 4.5, 4.0));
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
    let s = saturation_pressure_ratio(273.16_f64).unwrap();
    assert!(Float::abs(s - 0.006_03) < 1e-5);
    let a64 = attenuation_coefficient(2000.0_f64, 288.15, 60.0, 101_325.0).unwrap();
    let a32 = attenuation_coefficient(2000.0_f32, 288.15, 60.0, 101_325.0).unwrap();
    assert!(Float::abs(f64::from(a32) / a64 - 1.0) < 1e-5);
}
