//! Fixture replay (routes O and X) and geometric spreading properties (route P).

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::spreading::{
    divergence_between, finite_line_source_level, line_source_level, point_source_level,
};
use ricemath_outdoor_sound::{Error, Float};

fn replay_all<T: Float>() {
    let r = common::replay::<T, _>("point_source_level", |_, a| {
        point_source_level(a[0], a[1], a[2])
    });
    assert_eq!((r.rows, r.error_rows), (73, 10));
    let r = common::replay::<T, _>("divergence_between", |_, a| divergence_between(a[0], a[1]));
    assert_eq!((r.rows, r.error_rows), (17, 8));
    let r = common::replay::<T, _>("line_source_level", |_, a| line_source_level(a[0], a[1]));
    assert_eq!((r.rows, r.error_rows), (21, 6));
    let r = common::replay::<T, _>("finite_line_source_level", |_, a| {
        finite_line_source_level(a[0], a[1], a[2], a[3])
    });
    assert_eq!((r.rows, r.error_rows), (30, 12));
}

#[test]
fn replay_f64() {
    replay_all::<f64>();
}

#[test]
fn replay_f32() {
    replay_all::<f32>();
}

#[test]
fn doubling_distance_and_directivity() {
    let log_two = libm::log10(2.0);
    for distance in [0.125, 1.0, 10.0, 1e20] {
        let point = point_source_level(90.0_f64, 1.0, distance).unwrap();
        let farther = point_source_level(90.0_f64, 1.0, 2.0 * distance).unwrap();
        assert!(common::within(
            ((point - farther) / (20.0 * log_two) - 1.0).abs(),
            1e-12,
        ));
        let line = line_source_level(90.0_f64, distance).unwrap();
        let farther = line_source_level(90.0_f64, 2.0 * distance).unwrap();
        assert!(common::within(
            ((line - farther) / (10.0 * log_two) - 1.0).abs(),
            1e-12,
        ));
        let directed = point_source_level(90.0_f64, 2.0, distance).unwrap();
        assert!(common::within(
            ((directed - point) / (10.0 * log_two) - 1.0).abs(),
            1e-12,
        ));
    }
}

#[test]
fn symmetric_segment_approaches_infinite_line() {
    let infinite = line_source_level(90.0_f64, 1.0).unwrap();
    let mut previous_gap = f64::INFINITY;
    for length in [1.0, 10.0, 100.0, 1e4] {
        let finite = finite_line_source_level(90.0_f64, 1.0, -length, length).unwrap();
        let gap = infinite - finite;
        assert!(gap > 0.0 && gap < previous_gap);
        previous_gap = gap;
    }
    assert!(common::within(previous_gap, 1e-3));
}

#[test]
fn divergence_is_antisymmetric() {
    for (a, b) in [(1.0_f64, 2.0), (0.1, 1000.0), (1e-300, 1e300)] {
        let forward = divergence_between(a, b).unwrap();
        let backward = divergence_between(b, a).unwrap();
        assert!(common::within((forward + backward).abs(), 1e-12));
    }
}

#[test]
fn segment_end_must_follow_start() {
    for end in [-2.0_f64, -1.0] {
        assert!(matches!(
            finite_line_source_level(90.0, 1.0, -1.0, end),
            Err(Error::InvalidInput { name: "end", .. })
        ));
    }
    assert!(matches!(
        finite_line_source_level(90.0_f32, 1.0, 1.0, 1.0),
        Err(Error::InvalidInput { name: "end", .. })
    ));
}

#[test]
fn ordinary_inputs_agree_across_types() {
    for distance in [0.5_f32, 1.0, 10.0, 100.0] {
        let d64 = f64::from(distance);
        let pairs = [
            (
                point_source_level(90.0_f32, 2.0, distance).unwrap(),
                point_source_level(90.0_f64, 2.0, d64).unwrap(),
            ),
            (
                divergence_between(2.0_f32, distance).unwrap(),
                divergence_between(2.0_f64, d64).unwrap(),
            ),
            (
                line_source_level(90.0_f32, distance).unwrap(),
                line_source_level(90.0_f64, d64).unwrap(),
            ),
            (
                finite_line_source_level(90.0_f32, distance, -3.0, 7.0).unwrap(),
                finite_line_source_level(90.0_f64, d64, -3.0, 7.0).unwrap(),
            ),
        ];
        for (single, double) in pairs {
            assert!(common::within(
                (f64::from(single) / double - 1.0).abs(),
                1e-5
            ));
        }
    }
}
