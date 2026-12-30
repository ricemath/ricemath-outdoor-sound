//! Edge inputs: NaN, infinity, -0.0, the smallest and the largest numbers in each argument of each plain function,
//! and wrong lengths. The result is an error or a value without NaN, never a panic. The message names the function.
//!
//! // not here: saturation_pressure_ratio: withdrawn, see docs/withdrawn.txt
//! // not here: relaxation_frequency_oxygen: withdrawn, see docs/withdrawn.txt
//! // not here: relaxation_frequency_nitrogen: withdrawn, see docs/withdrawn.txt
//! // not here: attenuation_coefficient: withdrawn, see docs/withdrawn.txt
//! // not here: meteorological_correction: withdrawn, see docs/withdrawn.txt
//! // not here: batch_kernel: helper that selects a kernel, it has no number to test
//! // not here: force_scalar_kernel: helper that selects a kernel, it has no number to test
//! // not here: error_kind: gives a text or a code for an error, no number to test
//! // not here: error_kind_name: gives a text or a code for an error, no number to test
//! // not here: version: gives a text, no number to test

use core::fmt::Debug;
use core::panic::AssertUnwindSafe;
use ricemath_outdoor_sound::*;
use std::panic::catch_unwind;

const SPECIAL: [f64; 12] = [
    f64::NAN,
    f64::INFINITY,
    f64::NEG_INFINITY,
    0.0,
    -0.0,
    5.0e-324,
    -5.0e-324,
    f64::MIN_POSITIVE,
    f64::MAX,
    f64::MIN,
    1.0,
    -1.0,
];

/// Runs the call; a panic gives the name of the function.
fn run<R: Debug, E: Debug>(name: &str, a: &[f64], call: impl FnOnce() -> Result<R, E>) {
    let result = catch_unwind(AssertUnwindSafe(call));
    let result = result.unwrap_or_else(|_| panic!("panic in {name}{a:?}"));
    if let Ok(value) = result {
        assert!(
            !a.iter().any(|x| x.is_nan()),
            "{name}{a:?}: NaN was accepted"
        );
        let text = format!("{value:?}");
        assert!(!text.contains("NaN"), "{name}{a:?} gave {text}");
    }
}

/// Puts each special value in each argument, alone and in two arguments at the same time.
fn sweep<const N: usize, R: Debug, E: Debug>(
    name: &str,
    good: [f64; N],
    call: impl Fn([f64; N]) -> Result<R, E>,
) {
    assert!(call(good).is_ok(), "{name}: the good input fails");
    for i in 0..N {
        for j in i..N {
            for x in SPECIAL {
                for y in SPECIAL {
                    let mut a = good;
                    a[j] = y;
                    a[i] = x;
                    run(name, &a, || call(a));
                }
            }
        }
    }
}

macro_rules! sweeps {
    ($($name:ident($($a:ident = $good:expr),+) => $call:expr;)+) => {
        $(sweep(stringify!($name), [$($good),+], |[$($a),+]| $call);)+
    };
}

#[test]
fn absorption_and_barrier() {
    sweeps! {
        molar_concentration_water_vapour(h = 50.0, t = 293.15, p = 101_325.0)
            => molar_concentration_water_vapour(h, t, p);
        barrier_path_difference(a = 0.0, b = 2.0, c = 10.0, d = 4.0, e = 30.0, f = 1.5)
            => barrier_path_difference([a, b], [c, d], [e, f]);
        fresnel_number(a = 0.3, b = 0.343) => fresnel_number(a, b);
        barrier_attenuation(a = 0.3, b = 0.343, c = 20.0, d = 40.0, e = 1.0)
            => barrier_attenuation(a, b, c, d, e);
        kurze_anderson_attenuation(a = 0.5) => kurze_anderson_attenuation(a);
    }
}

#[test]
fn budget_and_ground() {
    sweeps! {
        receiver_level(a = 100.0, b = 3.0, c = 40.0, d = 2.0, e = 1.0)
            => receiver_level(a, b, &[c, d, e]);
        a_weighted_level(a = 70.0, b = 65.0, c = -16.1, d = -8.6)
            => a_weighted_level(&[a, b], &[c, d]);
        ground_attenuation_alternative(a = 1.5, b = 100.0) => ground_attenuation_alternative(a, b);
        path_length_difference(a = 2.0, b = 1.5, c = 50.0) => path_length_difference(a, b, c);
        specular_cos_angle(a = 2.0, b = 1.5, c = 50.0) => specular_cos_angle(a, b, c);
        two_ray_excess_attenuation(a = 2.0, b = 1.5, c = 50.0, d = 2.5, e = 0.6, f = -0.2)
            => two_ray_excess_attenuation(a, b, c, d, Complex::new(e, f));
    }
}

#[test]
fn reflection_refraction_and_spreading() {
    sweeps! {
        delany_bazley_impedance(a = 1000.0, b = 200_000.0) => delany_bazley_impedance(a, b);
        plane_wave_reflection_coefficient(a = 8.0, b = -6.0, c = 0.2)
            => plane_wave_reflection_coefficient(Complex::new(a, b), c);
        ray_radius_of_curvature(a = 340.0, b = 0.1, c = 0.05) => ray_radius_of_curvature(a, b, c);
        ray_height(a = 340.0, b = 0.1, c = 0.05, d = 100.0) => ray_height(a, b, c, d);
        shadow_zone_distance(a = 2.0, b = 1.5, c = 340.0, d = -0.1)
            => shadow_zone_distance(a, b, c, d);
        point_source_level(a = 100.0, b = 1.0, c = 50.0) => point_source_level(a, b, c);
        divergence_between(a = 10.0, b = 100.0) => divergence_between(a, b);
        line_source_level(a = 80.0, b = 50.0) => line_source_level(a, b);
        finite_line_source_level(a = 80.0, b = 50.0, c = -20.0, d = 30.0)
            => finite_line_source_level(a, b, c, d);
    }
}

#[test]
fn empty_lists_and_wrong_lengths() {
    let none: [f64; 0] = [];
    run("receiver_level", &[], || receiver_level(1.0, 1.0, &none));
    run("a_weighted_level", &[], || a_weighted_level(&none, &none));
    run("a_weighted_level", &[1.0], || {
        a_weighted_level(&[1.0], &none)
    });
    run("a_weighted_level", &[1.0], || {
        a_weighted_level(&none, &[1.0])
    });
    run("a_weighted_level", &[1.0, 2.0], || {
        a_weighted_level(&[1.0, 2.0], &[1.0])
    });
    run("a_weighted_level", &[1.0], || {
        a_weighted_level(&[1.0], &[1.0, 2.0])
    });
}
