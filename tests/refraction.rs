//! Fixture replay and route P properties for rays in a linear sound speed profile.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::refraction::{
    ray_height, ray_radius_of_curvature, shadow_zone_distance,
};
use ricemath_outdoor_sound::{Error, Float};

fn replay_radius<T: Float>() {
    let r = common::replay::<T, _>("ray_radius_of_curvature", |_, a| {
        ray_radius_of_curvature(a[0], a[1], a[2])
    });
    assert_eq!((r.rows, r.error_rows), (36, 11));
}

fn replay_height<T: Float>() {
    let r = common::replay::<T, _>("ray_height", |_, a| ray_height(a[0], a[1], a[2], a[3]));
    assert_eq!((r.rows, r.error_rows), (86, 20));
}

fn replay_shadow<T: Float>() {
    let r = common::replay::<T, _>("shadow_zone_distance", |_, a| {
        shadow_zone_distance(a[0], a[1], a[2], a[3])
    });
    assert_eq!((r.rows, r.error_rows), (34, 20));
}

#[test]
fn replay_radius_f64() {
    replay_radius::<f64>();
}

#[test]
fn replay_height_f64() {
    replay_height::<f64>();
}

#[test]
fn replay_shadow_f64() {
    replay_shadow::<f64>();
}

#[test]
fn replay_radius_f32() {
    replay_radius::<f32>();
}

#[test]
fn replay_height_f32() {
    replay_height::<f32>();
}

#[test]
fn replay_shadow_f32() {
    replay_shadow::<f32>();
}

#[test]
fn straight_ray_and_gradient_direction() {
    for angle in [-0.4_f64, 0.0, 0.3] {
        for distance in [0.0, 1.0, 200.0] {
            let straight = distance * Float::sin(angle) / Float::cos(angle);
            let z = ray_height(340.0, 0.0, angle, distance).unwrap();
            assert!(common::within((z - straight).abs(), 1e-14 * straight.abs()));
            if distance > 0.0 {
                assert!(ray_height(340.0, 0.1, angle, distance).unwrap() < z);
                assert!(ray_height(340.0, -0.1, angle, distance).unwrap() > z);
            }
        }
    }
}

#[test]
fn horizontal_ray_reaches_shadow_height() {
    for height in [0.1_f64, 2.0, 100.0] {
        for gradient in [-0.1, -0.01, -1e-9] {
            let distance = shadow_zone_distance(height, 0.0, 340.0, gradient).unwrap();
            let z = ray_height(340.0, gradient, 0.0, distance).unwrap();
            assert!(common::within((z / height - 1.0).abs(), 1e-10));
        }
    }
}

#[test]
fn ray_points_lie_on_the_circle() {
    for gradient in [-0.1_f64, 0.1] {
        for angle in [-0.2_f64, 0.0, 0.3] {
            let radius = ray_radius_of_curvature(340.0, gradient, angle).unwrap();
            let centre_x = 340.0 * Float::sin(angle) / (gradient * Float::cos(angle));
            let centre_z = -340.0 / gradient;
            for distance in [0.0, 50.0, 200.0] {
                let z = ray_height(340.0, gradient, angle, distance).unwrap();
                let radial_distance = Float::hypot(distance - centre_x, z - centre_z);
                assert!(common::within(
                    (radial_distance / radius - 1.0).abs(),
                    1e-10
                ));
            }
        }
    }
}

#[test]
fn no_radius_and_invalid_angle() {
    assert!(matches!(
        ray_radius_of_curvature(340.0_f64, 0.0, 0.0),
        Err(Error::NoValue { .. })
    ));
    assert!(matches!(
        ray_height(340.0_f64, 0.1, 2.0, 1.0),
        Err(Error::InvalidInput {
            name: "launch_angle",
            ..
        })
    ));
}

#[test]
fn single_precision_agrees() {
    for gradient in [-0.1_f32, 0.1, 1e-9] {
        let g64 = f64::from(gradient);
        let r32 = ray_radius_of_curvature(340.0_f32, gradient, 0.3).unwrap();
        let r64 = ray_radius_of_curvature(340.0_f64, g64, 0.3).unwrap();
        assert!(common::within((f64::from(r32) / r64 - 1.0).abs(), 1e-4));
        let z32 = ray_height(340.0_f32, gradient, 0.3, 100.0).unwrap();
        let z64 = ray_height(340.0_f64, g64, 0.3, 100.0).unwrap();
        assert!(common::within((f64::from(z32) / z64 - 1.0).abs(), 1e-4));
        let x32 = shadow_zone_distance(2.0_f32, 1.0, 340.0, -gradient.abs()).unwrap();
        let x64 = shadow_zone_distance(2.0_f64, 1.0, 340.0, -g64.abs()).unwrap();
        assert!(common::within((f64::from(x32) / x64 - 1.0).abs(), 1e-4));
    }
}

#[test]
fn horizontal_endpoint_respects_input_precision() {
    check_horizontal_endpoint::<f32>();
    check_horizontal_endpoint::<f64>();
}

fn check_horizontal_endpoint<T: Float>() {
    // Given a nonbinary gradient, its exact product with ten exceeds one.
    let gradient = T::from_f64(0.1);
    for sign in [-T::ONE, T::ONE] {
        // When rounding places a point beyond the circle on its endpoint,
        // then the domain check must still reject it.
        assert!(matches!(
            ray_height(T::ONE, sign * gradient, T::ZERO, T::TEN),
            Err(Error::NoValue { .. })
        ));
        // Exact endpoints and nearby interior points remain reachable.
        let endpoint = ray_height(T::ONE, sign, T::ZERO, T::ONE).unwrap();
        assert!(common::within((endpoint + sign).abs().to_f64(), 0.0));
        let inside = T::TEN * (T::ONE - T::TWO * T::EPSILON);
        assert!(ray_height(T::ONE, sign * gradient, T::ZERO, inside).is_ok());
        let outside = T::TEN * (T::ONE + T::TWO * T::EPSILON);
        assert!(matches!(
            ray_height(T::ONE, sign * gradient, T::ZERO, outside),
            Err(Error::NoValue { .. })
        ));
    }
}

#[test]
fn vertical_endpoint_and_shadow_symmetry() {
    let endpoint = ray_height(340.0_f64, -1.0, 0.0, 340.0).unwrap();
    assert!(common::close(endpoint, 340.0, 1.0));
    assert!(matches!(
        ray_height(340.0_f64, -1.0, 0.0, 341.0),
        Err(Error::NoValue { .. })
    ));
    let forward = shadow_zone_distance(1.0_f64, 5.0, 340.0, -0.1).unwrap();
    let reverse = shadow_zone_distance(5.0_f64, 1.0, 340.0, -0.1).unwrap();
    assert!(common::close(forward, reverse, 1.0));
}

#[test]
fn input_errors_precede_model_errors() {
    assert!(matches!(
        ray_radius_of_curvature(0.0_f64, 0.0, 2.0),
        Err(Error::InvalidInput {
            name: "sound_speed",
            ..
        })
    ));
    assert!(matches!(
        ray_height(340.0_f64, 1.0, 2.0, -1.0),
        Err(Error::InvalidInput {
            name: "launch_angle",
            ..
        })
    ));
    assert!(matches!(
        shadow_zone_distance(-1.0_f64, -1.0, 0.0, 0.0),
        Err(Error::InvalidInput {
            name: "source_height",
            ..
        })
    ));
    assert!(matches!(
        shadow_zone_distance(340.0_f64, 0.0, 340.0, -1.0),
        Err(Error::NoValue { .. })
    ));
}
