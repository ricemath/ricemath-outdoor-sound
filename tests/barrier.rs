//! Barrier fixture replay (routes O and X) and independent route P properties.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::barrier::{
    barrier_attenuation, barrier_path_difference, fresnel_number, kurze_anderson_attenuation,
};
use ricemath_outdoor_sound::{Error, Float};

fn replay_all<T: Float>() -> [(usize, usize); 4] {
    let r = common::replay::<T, _>("barrier_path_difference", |_, a| {
        barrier_path_difference(
            common::point(&a[0..2]),
            common::point(&a[2..4]),
            common::point(&a[4..6]),
        )
    });
    let path = (r.rows, r.error_rows);
    let r = common::replay::<T, _>("fresnel_number", |_, a| fresnel_number(a[0], a[1]));
    let fresnel = (r.rows, r.error_rows);
    let r = common::replay::<T, _>("barrier_attenuation", |_, a| {
        barrier_attenuation(a[0], a[1], a[2], a[3], a[4])
    });
    let attenuation = (r.rows, r.error_rows);
    let r = common::replay::<T, _>("kurze_anderson_attenuation", |_, a| {
        kurze_anderson_attenuation(a[0])
    });
    [path, fresnel, attenuation, (r.rows, r.error_rows)]
}

#[test]
fn replay_f64() {
    assert_eq!(replay_all::<f64>(), [(14, 5), (12, 6), (57, 18), (14, 3)]);
}

#[test]
fn replay_f32() {
    assert_eq!(replay_all::<f32>(), [(14, 5), (12, 7), (57, 18), (14, 3)]);
}

fn geometry_properties<T: Float>() {
    let p = |x, y| [T::from_f64(x), T::from_f64(y)];
    let source = p(0.0, 1.0);
    let receiver = p(20.0, 5.0);
    let on_line = barrier_path_difference(source, p(10.0, 3.0), receiver).unwrap();
    assert!(common::close(on_line, T::ZERO, 0.0));
    for height in [2.0, 4.0] {
        let z = barrier_path_difference(source, p(10.0, height), receiver).unwrap();
        assert!(if height > 3.0 {
            z > T::ZERO
        } else {
            z < T::ZERO
        });
        let mirrored =
            barrier_path_difference(p(0.0, -1.0), p(10.0, -height), p(20.0, -5.0)).unwrap();
        assert!(common::close(mirrored, -z, 0.0));
    }
}

#[test]
fn path_sign_and_vertical_mirror() {
    geometry_properties::<f64>();
    geometry_properties::<f32>();
}

#[test]
fn attenuation_limits() {
    let dz = barrier_attenuation(0.0_f64, 0.5, 20.0, 1.0, 0.8).unwrap();
    assert!((dz - 10.0 * 3.0_f64.log10()).abs() < 1e-14);
    assert_eq!(
        kurze_anderson_attenuation(0.0_f64).unwrap().to_bits(),
        5.0_f64.to_bits()
    );
    assert_eq!(
        kurze_anderson_attenuation(0.0_f32).unwrap().to_bits(),
        5.0_f32.to_bits()
    );
    let n = 1e6_f64;
    let limit = 5.0 + 10.0 * (2.0 * core::f64::consts::PI * n).log10();
    assert!((kurze_anderson_attenuation(n).unwrap() - limit).abs() < 1e-6);
}

#[test]
fn invalid_inputs_and_check_order() {
    for x in [-1.0, 0.0] {
        assert!(matches!(
            barrier_path_difference([0.0_f64, 0.0], [1.0, 2.0], [x, 0.0]),
            Err(Error::InvalidInput {
                name: "receiver",
                ..
            })
        ));
    }
    assert!(matches!(
        barrier_attenuation(1.0_f64, 0.5, 20.0, 1.0, 1.5),
        Err(Error::InvalidInput {
            name: "meteorological_factor",
            ..
        })
    ));
    assert!(matches!(
        barrier_path_difference([f64::NAN, 0.0], [f64::NAN, 0.0], [f64::NAN, 0.0]),
        Err(Error::InvalidInput { name: "source", .. })
    ));
    assert!(matches!(
        barrier_path_difference([0.0_f64, 0.0], [0.0, f64::NAN], [-1.0, 0.0]),
        Err(Error::InvalidInput { name: "edge", .. })
    ));
    assert!(matches!(
        fresnel_number(f64::NAN, 0.0),
        Err(Error::InvalidInput {
            name: "path_difference",
            ..
        })
    ));
    assert!(matches!(
        barrier_attenuation(0.0_f64, 0.0, 0.0, 0.0, 0.0),
        Err(Error::InvalidInput {
            name: "wavelength",
            ..
        })
    ));
}

#[test]
fn f32_agrees_at_ordinary_geometry() {
    let z64 = barrier_path_difference([0.0_f64, 1.0], [8.0, 4.0], [20.0, 2.0]).unwrap();
    let z32 = barrier_path_difference([0.0_f32, 1.0], [8.0, 4.0], [20.0, 2.0]).unwrap();
    let n64 = fresnel_number(z64, 0.34).unwrap();
    let n32 = fresnel_number(z32, 0.34).unwrap();
    let d64 = barrier_attenuation(z64, 0.34, 20.0, 1.0, 0.9).unwrap();
    let d32 = barrier_attenuation(z32, 0.34, 20.0, 1.0, 0.9).unwrap();
    let k64 = kurze_anderson_attenuation(n64).unwrap();
    let k32 = kurze_anderson_attenuation(n32).unwrap();
    for (single, double) in [(z32, z64), (n32, n64), (d32, d64), (k32, k64)] {
        assert!((f64::from(single) / double - 1.0).abs() < 1e-4);
    }
}
