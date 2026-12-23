//! Tests of `barrier_path_difference_u` and `barrier_path_difference_propagate`: the bits of the
//! value, the corner at `cr = 0` from both sides with linked inputs, the unavailable output for
//! coincident points and for a jump at the seam, `near_limit` when the receiver x comes near the
//! source x, and errors. The reference rows are replayed by `tests/uncertain_u.rs`.

use ricemath_outdoor_sound::barrier::{
    barrier_path_difference, barrier_path_difference_propagate, barrier_path_difference_u,
};
use ricemath_outdoor_sound::uncertain::{Measured, UncertainError, WarningKind};

fn m(v: f64, s: f64) -> Measured<f64> {
    Measured::new(v, s).unwrap()
}

#[test]
fn value_has_the_bits_of_the_plain_call() {
    let plain: f64 = barrier_path_difference([0.0, 0.0], [10.0, 0.45], [30.0, 1.5]).unwrap();
    let v: [f64; 6] = [0.0, 0.0, 10.0, 0.45, 30.0, 1.5];
    let s: [f64; 6] = [0.001; 6];
    let p = barrier_path_difference_propagate(&v, &s, None).unwrap();
    assert_eq!(p.output.value.to_bits(), plain.to_bits());
    let r = barrier_path_difference_u(
        m(0.0, 0.001),
        m(0.0, 0.001),
        m(10.0, 0.001),
        m(0.45, 0.001),
        m(30.0, 0.001),
        m(1.5, 0.001),
    )
    .unwrap();
    assert_eq!(r.value.to_bits(), plain.to_bits());
}

#[test]
fn corner_from_both_sides_with_linked_edge_y() {
    // The edge lies on the line from source to receiver at y = 0.5; the edge y is linked to the
    // seam, so both sides are inside the band `|cr| <= 2 sd(cr)`.
    for ey in [0.499, 0.501] {
        let v: [f64; 6] = [0.0, 0.0, 10.0, ey, 30.0, 1.5];
        let s: [f64; 6] = [0.0, 0.0, 0.0, 0.001, 0.0, 0.0];
        let p = barrier_path_difference_propagate(&v, &s, None).unwrap();
        assert!(p.output.std_dev.is_finite() && p.output.std_dev > 0.0);
        for g in p.gradient {
            assert!(
                g.is_finite() && g.abs() < 1e-2,
                "gradient {g} at edge y {ey}"
            );
        }
    }
}

#[test]
fn corner_with_the_edge_between_points_has_zero_slope() {
    // Exactly on the seam with the edge between the points: the value and its slope are zero.
    let v: [f64; 6] = [0.0, 0.0, 10.0, 0.5, 30.0, 1.5];
    let s: [f64; 6] = [0.0, 0.0, 0.0, 0.001, 0.0, 0.0];
    let p = barrier_path_difference_propagate(&v, &s, None).unwrap();
    assert_eq!(p.output.value, 0.0);
    for g in p.gradient {
        assert!(g.abs() < 1e-12, "gradient {g} should be 0 on the seam");
    }
}

#[test]
fn corner_with_the_edge_outside_the_points_is_unavailable() {
    // The edge lies behind the source on the line: the value jumps at the seam.
    let v: [f64; 6] = [0.0, 0.0, -5.0, 0.0, 30.0, 0.0];
    let s: [f64; 6] = [0.0, 0.0, 0.0, 0.01, 0.0, 0.0];
    let r = barrier_path_difference_propagate(&v, &s, None);
    assert!(matches!(r, Err(UncertainError::Unavailable(_))));
}

#[test]
fn coincident_points_are_unavailable_with_a_reason() {
    // The edge is the source: there is no single slope.
    let v: [f64; 6] = [0.0, 0.0, 0.0, 0.0, 30.0, 1.5];
    let s: [f64; 6] = [0.001; 6];
    let r = barrier_path_difference_propagate(&v, &s, None);
    match r {
        Err(UncertainError::Unavailable(u)) => assert!(u.reason.contains("no single slope")),
        other => panic!("expected an unavailable output, got {other:?}"),
    }
}

#[test]
fn near_limit_when_receiver_x_comes_near_source_x() {
    // The receiver is 0.03 from the source in x with 0.02 standard deviations: the warning names
    // an input of the band at the seam.
    let v: [f64; 6] = [0.0, 0.0, 0.01, 0.2, 0.03, 0.5];
    let s: [f64; 6] = [0.02, 0.0, 0.0, 0.0, 0.02, 0.0];
    let p = barrier_path_difference_propagate(&v, &s, None).unwrap();
    let w = p.output.warning.expect("a near_limit warning");
    assert!(matches!(w.kind, WarningKind::NearLimit));
    let names = [
        "source_x",
        "source_y",
        "edge_x",
        "edge_y",
        "receiver_x",
        "receiver_y",
    ];
    assert!(names.contains(&w.input));
}

#[test]
fn errors() {
    let v: [f64; 6] = [0.0, 0.0, 10.0, 0.45, 30.0, 1.5];
    let bad = barrier_path_difference_propagate(&v, &[-1.0, 0.0, 0.0, 0.0, 0.0, 0.0], None);
    assert!(matches!(bad, Err(UncertainError::BadStdDev { .. })));
    // The receiver left of the source is an error of the plain call.
    let left: [f64; 6] = [0.0, 0.0, -1.0, 0.0, -2.0, 0.0];
    assert!(barrier_path_difference_propagate(&left, &[0.001; 6], None).is_err());
}
