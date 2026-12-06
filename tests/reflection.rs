//! Fixture replay and route P properties of ground impedance and plane-wave reflection.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::reflection::{
    delany_bazley_impedance, plane_wave_reflection_coefficient,
};
use ricemath_outdoor_sound::{Complex, Error, Float};

fn replay_all<T: Float>() {
    let r = common::replay::<T, _>("delany_bazley_impedance", |v, a| {
        delany_bazley_impedance(a[0], a[1]).map(|z| common::part(v, z))
    });
    assert_eq!((r.rows, r.error_rows), (44, 8));
    let r = common::replay::<T, _>("plane_wave_reflection_coefficient", |v, a| {
        plane_wave_reflection_coefficient(common::complex(&a[0..2]), a[2])
            .map(|z| common::part(v, z))
    });
    assert_eq!((r.rows, r.error_rows), (88, 8));
}

#[test]
fn replay_f64() {
    replay_all::<f64>();
}

#[test]
fn replay_f32() {
    replay_all::<f32>();
}

fn impedance_tends_to_air<T: Float>() {
    let mut last = delany_bazley_impedance(T::from_f64(10.0), T::from_f64(20_000.0)).unwrap();
    for f in [100.0, 1000.0, 10_000.0, 1e6, 1e9] {
        let z = delany_bazley_impedance(T::from_f64(f), T::from_f64(20_000.0)).unwrap();
        assert!(z.re < last.re && z.re >= T::ONE);
        assert!(z.im > last.im && z.im < T::ZERO);
        last = z;
    }
    assert!((last.re - T::ONE).abs() < T::from_f64(1e-4));
    assert!(last.im.abs() < T::from_f64(1e-4));
}

#[test]
fn impedance_parts_approach_air_with_frequency() {
    impedance_tends_to_air::<f64>();
    impedance_tends_to_air::<f32>();
}

fn reflection_limits<T: Float>() {
    for z in [
        Complex::new(T::ZERO, T::ZERO),
        Complex::new(T::from_f64(2.0), T::from_f64(-3.0)),
        Complex::new(T::from_f64(1e6), T::from_f64(1e6)),
    ] {
        let r = plane_wave_reflection_coefficient(z, T::ZERO).unwrap();
        assert!(common::within((r.re + T::ONE).abs().to_f64(), 0.0));
        assert!(common::within(r.im.abs().to_f64(), 0.0));
    }
    let r = plane_wave_reflection_coefficient(Complex::new(T::ONE, T::ZERO), T::ONE).unwrap();
    assert!(common::within(r.re.abs().to_f64(), 0.0));
    assert!(common::within(r.im.abs().to_f64(), 0.0));
}

#[test]
fn grazing_and_matched_normal_incidence_are_exact() {
    reflection_limits::<f64>();
    reflection_limits::<f32>();
}

fn passive_surface<T: Float>() {
    for i in 0..20 {
        let re = T::from_f64(f64::from(i) / 4.0);
        let im = T::from_f64(f64::from(i) - 10.0);
        for cos in [0.0, 0.01, 0.5, 1.0] {
            let r =
                plane_wave_reflection_coefficient(Complex::new(re, im), T::from_f64(cos)).unwrap();
            assert!(r.re.hypot(r.im) <= T::ONE + T::from_f64(4.0) * T::EPSILON);
        }
    }
}

#[test]
fn passive_reflection_has_magnitude_at_most_one() {
    passive_surface::<f64>();
    passive_surface::<f32>();
}

#[test]
fn invalid_inputs_are_named_in_argument_order() {
    for z in [
        Complex::new(-1.0, 0.0),
        Complex::new(f64::NAN, 0.0),
        Complex::new(1.0, f64::INFINITY),
    ] {
        assert!(matches!(
            plane_wave_reflection_coefficient(z, 1.5),
            Err(Error::InvalidInput {
                name: "impedance",
                ..
            })
        ));
    }
    for cos in [-0.1, 1.5, f64::NAN, f64::INFINITY] {
        assert!(matches!(
            plane_wave_reflection_coefficient(Complex::new(1.0, 0.0), cos),
            Err(Error::InvalidInput {
                name: "cos_angle",
                ..
            })
        ));
    }
    assert!(matches!(
        delany_bazley_impedance(0.0, 0.0),
        Err(Error::InvalidInput {
            name: "frequency",
            ..
        })
    ));
    assert!(matches!(
        delany_bazley_impedance(1.0, 0.0),
        Err(Error::InvalidInput {
            name: "flow_resistivity",
            ..
        })
    ));
}

#[test]
fn f32_agrees_with_f64() {
    for f in [20.0_f32, 100.0, 1000.0, 20_000.0] {
        let z32 = delany_bazley_impedance(f, 20_000.0).unwrap();
        let z64 = delany_bazley_impedance(f64::from(f), 20_000.0).unwrap();
        assert!((f64::from(z32.re) / z64.re - 1.0).abs() < 1e-5);
        assert!((f64::from(z32.im) / z64.im - 1.0).abs() < 1e-5);
        for cos in [0.01_f32, 0.5, 1.0] {
            let r32 = plane_wave_reflection_coefficient(z32, cos).unwrap();
            let r64 = plane_wave_reflection_coefficient(z64, f64::from(cos)).unwrap();
            assert!((f64::from(r32.re) / r64.re - 1.0).abs() < 1e-5);
            assert!((f64::from(r32.im) / r64.im - 1.0).abs() < 1e-5);
        }
    }
}
