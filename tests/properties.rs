//! Property tests with a fixed seed: laws, symmetry and round trips. A failure gives the seed case.

use ricemath_outdoor_sound::*;

const CASES: u32 = 2000;

/// The xorshift64 generator. Each test has its own fixed seed.
struct Random(u64);

impl Random {
    /// A number in `low..high`.
    fn number(&mut self, low: f64, high: f64) -> f64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        let top = u32::try_from(self.0 >> 32).unwrap();
        low + (high - low) * f64::from(top) / 4_294_967_296.0
    }
}

/// Runs a law with `N` random numbers in the given limits.
fn law<const N: usize>(seed: u64, limits: [(f64, f64); N], check: impl Fn([f64; N])) {
    let mut random = Random(seed);
    for _ in 0..CASES {
        check(limits.map(|(low, high)| random.number(low, high)));
    }
}

fn close(what: &str, got: f64, want: f64, tolerance: f64) {
    assert!(
        (got - want).abs() <= tolerance * want.abs().max(1e-300),
        "{what}: {got:e}, not {want:e}"
    );
}

/// Absolute closeness, for levels in decibel that can be near zero. Level sums of about 1e2 carry a few 1e-14.
fn near(what: &str, got: f64, want: f64) {
    assert!((got - want).abs() <= 1e-11, "{what}: {got:e}, not {want:e}");
}

#[test]
fn absorption_water_vapour_is_linear_in_humidity() {
    law(
        11,
        [(5.0, 50.0), (260.0, 310.0), (80_000.0, 105_000.0)],
        |[h, t, p]| {
            let one = molar_concentration_water_vapour(h, t, p).unwrap();
            let two = molar_concentration_water_vapour(2.0 * h, t, p).unwrap();
            close("doubled humidity", two, 2.0 * one, 1e-12);
        },
    );
}

#[test]
fn barrier_fresnel_number_scale_laws_and_attenuation_order() {
    law(12, [(0.01, 5.0), (0.05, 2.0)], |[d, w]| {
        let n = fresnel_number(d, w).unwrap();
        close(
            "path scale",
            fresnel_number(3.0 * d, w).unwrap(),
            3.0 * n,
            1e-13,
        );
        close(
            "wavelength scale",
            fresnel_number(d, 4.0 * w).unwrap(),
            n / 4.0,
            1e-13,
        );
    });
    law(14, [(0.0, 50.0), (0.0, 50.0)], |[a, b]| {
        let (low, high) = if a <= b { (a, b) } else { (b, a) };
        let k_low = kurze_anderson_attenuation(low).unwrap();
        let k_high = kurze_anderson_attenuation(high).unwrap();
        assert!(k_low <= k_high + 1e-12, "order: {low} {high}");
    });
}

#[test]
fn budget_levels_add_and_ignore_order() {
    law(
        15,
        [(60.0, 120.0), (-5.0, 10.0), (0.5, 30.0), (0.5, 30.0)],
        |[l, d, a, b]| {
            let two = receiver_level(l, d, &[a, b]).unwrap();
            let one = receiver_level(l, d, &[a + b]).unwrap();
            near("sum of losses", two, one);
            near("identity", two, l + d - a - b);
        },
    );
    law(
        16,
        [(30.0, 90.0), (30.0, 90.0), (-20.0, 2.0), (-20.0, 2.0)],
        |[x, y, p, q]| {
            let first = a_weighted_level(&[x, y], &[p, q]).unwrap();
            let second = a_weighted_level(&[y, x], &[q, p]).unwrap();
            near("order of bands", first, second);
            let single = a_weighted_level(&[x], &[p]).unwrap();
            near("one band", single, x + p);
        },
    );
}

#[test]
fn ground_geometry_is_symmetric_and_bounded() {
    law(
        17,
        [(0.1, 20.0), (0.1, 20.0), (1.0, 500.0)],
        |[hs, hr, d]| {
            let a = path_length_difference(hs, hr, d).unwrap();
            let b = path_length_difference(hr, hs, d).unwrap();
            close("swap heights", a, b, 1e-12);
            assert!(a >= 0.0);
            let c = specular_cos_angle(hs, hr, d).unwrap();
            assert!((0.0..=1.0).contains(&c), "cosine {c}");
            close(
                "cosine symmetric",
                c,
                specular_cos_angle(hr, hs, d).unwrap(),
                1e-12,
            );
        },
    );
}

#[test]
fn reflection_scales_and_does_not_gain_energy() {
    law(
        18,
        [(50.0, 8000.0), (1.0e4, 5.0e5), (0.5, 20.0)],
        |[f, s, k]| {
            let z = delany_bazley_impedance(f, s).unwrap();
            let scaled = delany_bazley_impedance(k * f, k * s).unwrap();
            close("re of the impedance", scaled.re, z.re, 1e-11);
            close("im of the impedance", scaled.im.abs(), z.im.abs(), 1e-11);
        },
    );
    law(
        19,
        [(0.0, 30.0), (-30.0, 30.0), (0.0, 1.0)],
        |[re, im, c]| {
            let r = plane_wave_reflection_coefficient(Complex::new(re, im), c).unwrap();
            assert!(r.re.hypot(r.im) <= 1.0 + 1e-12, "gain: {r:?}");
        },
    );
}

#[test]
fn refraction_scale_and_straight_ray_laws() {
    law(
        20,
        [(320.0, 360.0), (0.01, 0.5), (-1.2, 1.2), (2.0, 5.0)],
        |[c, g, a, k]| {
            let radius = ray_radius_of_curvature(c, g, a).unwrap();
            close(
                "speed scale",
                ray_radius_of_curvature(k * c, g, a).unwrap(),
                k * radius,
                1e-13,
            );
            close(
                "sign of the gradient",
                ray_radius_of_curvature(c, -g, a).unwrap(),
                radius,
                1e-13,
            );
        },
    );
    law(
        21,
        [(320.0, 360.0), (-1.2, 1.2), (1.0, 500.0)],
        |[c, a, x]| {
            let height = ray_height(c, 0.0, a, x).unwrap();
            close("straight ray", height, x * a.tan(), 1e-11);
        },
    );
}

#[test]
fn spreading_follows_the_distance_laws() {
    let six = 20.0 * core::f64::consts::LOG10_2;
    law(
        22,
        [(80.0, 120.0), (1.0, 4.0), (1.0, 300.0)],
        |[l, q, d]| {
            let near_level = point_source_level(l, q, d).unwrap();
            let far_level = point_source_level(l, q, 2.0 * d).unwrap();
            near("doubling the distance", near_level - far_level, six);
        },
    );
    law(
        23,
        [(1.0, 50.0), (51.0, 200.0), (201.0, 900.0)],
        |[a, b, c]| {
            let sum = divergence_between(a, b).unwrap() + divergence_between(b, c).unwrap();
            near("chain of distances", sum, divergence_between(a, c).unwrap());
        },
    );
    law(24, [(60.0, 110.0), (1.0, 300.0)], |[l, d]| {
        let drop = line_source_level(l, d).unwrap() - line_source_level(l, 2.0 * d).unwrap();
        near("line source", drop, six / 2.0);
    });
}
