//! Criteria of the shared C propagation contract, proved on the Rust `_propagate` calls that the C
//! exports wrap: nominal bits, the full correlated gradient formula, errors, `near_limit`, corners
//! and jumps at nearby seams, selective unavailability.

use ricemath_outdoor_sound::absorption::attenuation_coefficient_propagate;
use ricemath_outdoor_sound::barrier::{
    barrier_path_difference_propagate, kurze_anderson_attenuation_propagate,
};
use ricemath_outdoor_sound::budget::{
    ground_attenuation_alternative, ground_attenuation_alternative_propagate,
    meteorological_correction_propagate,
};
use ricemath_outdoor_sound::spreading::{
    divergence_between, divergence_between_propagate, line_source_level_propagate,
};
use ricemath_outdoor_sound::uncertain::{UncertainError, WarningKind};

fn sd(g: &[f64], s: &[f64], r: &[&[f64]]) -> f64 {
    let mut t = 0.0;
    for i in 0..g.len() {
        for j in 0..g.len() {
            t += g[i] * s[i] * r[i][j] * s[j] * g[j];
        }
    }
    t.sqrt()
}

#[test]
fn correlated_propagation_preserves_nominal_bits() {
    let v: [f64; 2] = [10.0, 100.0];
    let s: [f64; 2] = [0.2, 3.0];
    let p = divergence_between_propagate(&v, &s, None).unwrap();
    assert_eq!(
        p.output.value.to_bits(),
        divergence_between(10.0_f64, 100.0).unwrap().to_bits()
    );
    let ident: [&[f64]; 2] = [&[1.0, 0.0], &[0.0, 1.0]];
    let d = (sd(&p.gradient, &s, &ident) - p.output.std_dev).abs();
    assert!(d <= 1e-12 * p.output.std_dev, "identity default {d}");
    let corr: [[f64; 2]; 2] = [[1.0, 0.7], [0.7, 1.0]];
    let c = divergence_between_propagate(&v, &s, Some(&corr)).unwrap();
    let rr: [&[f64]; 2] = [&corr[0], &corr[1]];
    let want = sd(&c.gradient, &s, &rr);
    assert!((want - c.output.std_dev).abs() <= 1e-12 * want);
    assert_eq!(c.output.value.to_bits(), p.output.value.to_bits());
    let z = divergence_between_propagate(&v, &[0.0_f64, 0.0], None).unwrap();
    assert_eq!(z.output.std_dev.to_bits(), 0.0_f64.to_bits());
}

#[test]
fn reject_invalid_propagation_inputs() {
    for bad in [-1.0, f64::INFINITY, f64::NAN] {
        let r = line_source_level_propagate(&[100.0, 50.0], &[0.5, bad], None);
        assert!(matches!(
            r,
            Err(UncertainError::BadStdDev { input: "distance" })
        ));
    }
    let r = line_source_level_propagate(&[100.0, -5.0], &[0.5, 0.1], None);
    assert!(matches!(r, Err(UncertainError::Plain(_))));
}

#[test]
fn warn_at_input_limits() {
    // relative_humidity 99.5 with std_dev 1 reaches 100 within two std_dev.
    let p = attenuation_coefficient_propagate(
        &[1000.0, 293.15, 99.5, 101_325.0],
        &[0.0, 0.0, 1.0, 0.0],
        None,
    )
    .unwrap();
    let w = p.output.warning.unwrap();
    assert_eq!(w.kind, WarningKind::NearLimit);
    assert_eq!(w.input, "relative_humidity");
    assert!(p.output.std_dev > 0.0);
}

#[test]
fn compare_complete_gradients_at_nearby_seams() {
    // distance = 10 (hs + hr) = 35: linked heights change the band and the result.
    let v: [f64; 4] = [2.0, 2.0, 1.5, 35.0];
    let s: [f64; 4] = [0.0, 0.1, 0.1, 1.0];
    let a = meteorological_correction_propagate(&v, &s, None).unwrap();
    let corr: [[f64; 4]; 4] = [
        [1.0, 0.0, 0.0, 0.0],
        [0.0, 1.0, 0.8, 0.0],
        [0.0, 0.8, 1.0, 0.0],
        [0.0, 0.0, 0.0, 1.0],
    ];
    let b = meteorological_correction_propagate(&v, &s, Some(&corr)).unwrap();
    assert!(a.output.warning.is_some() && b.output.warning.is_some());
    assert!(b.gradient.iter().any(|g| g.abs() > 0.0));
    // Far from the seam the left side is an exact zero slope.
    let far = meteorological_correction_propagate(&[2.0_f64, 2.0, 1.5, 5.0], &s, None).unwrap();
    assert!(far.gradient.iter().all(|g| g.abs() == 0.0) && far.output.warning.is_none());
}

#[test]
fn return_consistent_corner_gradients() {
    let s: [f64; 2] = [0.05, 0.5];
    let p = ground_attenuation_alternative_propagate(&[1.5_f64, 20.0], &s, None).unwrap();
    assert_eq!(
        p.output.warning.map(|w| w.kind),
        Some(WarningKind::NearLimit)
    );
    let id: [&[f64]; 2] = [&[1.0, 0.0], &[0.0, 1.0]];
    let want = sd(&p.gradient, &s, &id);
    assert!((want - p.output.std_dev).abs() <= 1e-12 * want);
    assert!(p.output.std_dev > 0.0);
    assert_eq!(
        p.output.value.to_bits(),
        ground_attenuation_alternative(1.5_f64, 20.0)
            .unwrap()
            .to_bits()
    );
    // s = u = 0: exact input at the corner, no division by zero.
    let z = kurze_anderson_attenuation_propagate(&[0.0_f64], &[0.0_f64], None).unwrap();
    assert_eq!(z.output.std_dev.to_bits(), 0.0_f64.to_bits());
    assert!(z.gradient[0].is_finite());
}

#[test]
fn reject_jump_outputs_selectively() {
    // Edge behind the source: the value jumps at the seam; a single-output function errors.
    let v: [f64; 6] = [0.0, 0.0, -5.0, 0.0, 30.0, 0.0];
    let s: [f64; 6] = [0.0, 0.0, 0.0, 0.01, 0.0, 0.0];
    match barrier_path_difference_propagate(&v, &s, None) {
        Err(UncertainError::Unavailable(u)) => assert_ne!(u.reason, ""),
        other => panic!("expected unavailable, got {other:?}"),
    }
    // The same call away from the seam stays available.
    let ok: [f64; 6] = [0.0, 0.0, 10.0, 5.0, 30.0, 0.0];
    assert!(barrier_path_difference_propagate(&ok, &s, None).is_ok());
}
