//! Tests of the `_u` and `_propagate` calls of part 2 (ground, reflection, refraction,
//! spreading): the replay of `tests/data/uncertain_reference.tsv` (made by
//! `tools/oracle/uncertain_reference.py`, mpmath at 50 digits), the bits of the value, exact
//! inputs, `near_limit` warnings, unavailable outputs, fixed-seed Monte Carlo runs and errors.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::reflection::*;
use ricemath_outdoor_sound::refraction::*;
use ricemath_outdoor_sound::spreading::*;
use ricemath_outdoor_sound::uncertain::{Measured, UncertainError, WarningKind};
use ricemath_outdoor_sound::{Complex, ground};

fn m(v: f64, s: f64) -> Measured<f64> {
    Measured::new(v, s).unwrap()
}

fn e(v: f64) -> Measured<f64> {
    Measured::exact(v)
}

fn nums(s: &str) -> Vec<f64> {
    s.split(',').map(|x| x.parse().unwrap()).collect()
}

fn close(a: f64, b: f64, tol: f64) -> bool {
    (a - b).abs() <= tol * b.abs().max(1e-300)
}

macro_rules! rep {
    ($f:expr, $n:literal, $v:expr, $s:expr) => {{
        let mut v = [0.0_f64; $n];
        let mut s = [0.0_f64; $n];
        v.copy_from_slice($v);
        s.copy_from_slice($s);
        let p = $f(&v, &s, None).unwrap();
        (p.gradient.to_vec(), p.output.std_dev)
    }};
}

#[test]
fn reference_replay_agrees_with_mpmath() {
    let text = include_str!("data/uncertain_reference.tsv");
    let mut rows = 0;
    for line in text.lines().filter(|l| !l.starts_with('#')) {
        let c: Vec<&str> = line.split('\t').collect();
        let (v, s, g, sd) = (
            nums(c[1]),
            nums(c[2]),
            nums(c[3]),
            c[4].parse::<f64>().unwrap(),
        );
        let part = |name: &str| name.rsplit('.').next() == Some("im");
        let (got, got_sd) = match c[0] {
            "specular_cos_angle" => rep!(ground::specular_cos_angle_propagate, 3, &v, &s),
            "two_ray_excess_attenuation" => {
                rep!(ground::two_ray_excess_attenuation_propagate, 6, &v, &s)
            }
            "delany_bazley_impedance.re" | "delany_bazley_impedance.im" => {
                let p =
                    delany_bazley_impedance_propagate(&[v[0], v[1]], &[s[0], s[1]], None).unwrap();
                let o = if part(c[0]) { p.im } else { p.re };
                (o.gradient.to_vec(), o.output.std_dev)
            }
            "plane_wave_reflection_coefficient.re" | "plane_wave_reflection_coefficient.im" => {
                let p = plane_wave_reflection_coefficient_propagate(
                    &[v[0], v[1], v[2]],
                    &[s[0], s[1], s[2]],
                    None,
                )
                .unwrap();
                let o = if part(c[0]) { p.im } else { p.re };
                (o.gradient.to_vec(), o.output.std_dev)
            }
            "ray_radius_of_curvature" => rep!(ray_radius_of_curvature_propagate, 3, &v, &s),
            "ray_height" => rep!(ray_height_propagate, 4, &v, &s),
            "shadow_zone_distance" => rep!(shadow_zone_distance_propagate, 4, &v, &s),
            "point_source_level" => rep!(point_source_level_propagate, 3, &v, &s),
            "divergence_between" => rep!(divergence_between_propagate, 2, &v, &s),
            "line_source_level" => rep!(line_source_level_propagate, 2, &v, &s),
            "finite_line_source_level" => rep!(finite_line_source_level_propagate, 4, &v, &s),
            _ => continue,
        };
        for (a, b) in got.iter().zip(&g) {
            // A gradient that is 0 in the reference must be tiny in the result.
            assert!(
                close(*a, *b, 1e-9) || (*b == 0.0 && a.abs() < 1e-12),
                "{} gradient {a} vs {b}",
                c[0]
            );
        }
        assert!(close(got_sd, sd, 1e-9), "{} std_dev {got_sd} vs {sd}", c[0]);
        rows += 1;
    }
    assert!(rows >= 30, "{rows} rows replayed");
}

#[test]
fn value_has_the_bits_of_the_plain_result() {
    let r = ground::specular_cos_angle_u(m(1.0, 0.1), m(2.0, 0.1), m(4.0, 0.5)).unwrap();
    let p = ground::specular_cos_angle(1.0_f64, 2.0, 4.0).unwrap();
    assert_eq!(r.value.to_bits(), p.to_bits());
    let q = Complex::new(m(0.5, 0.05), m(-0.2, 0.05));
    let r = ground::two_ray_excess_attenuation_u(m(2.0, 0.1), m(1.0, 0.1), m(50.0, 0.5), e(3.0), q)
        .unwrap();
    let p = ground::two_ray_excess_attenuation(2.0_f64, 1.0, 50.0, 3.0, Complex::new(0.5, -0.2))
        .unwrap();
    assert_eq!(r.value.to_bits(), p.to_bits());
    let z = delany_bazley_impedance_u(m(1000.0, 10.0), m(1.0e6, 1.0e4)).unwrap();
    let p = delany_bazley_impedance(1000.0_f64, 1.0e6).unwrap();
    assert_eq!(z.re.value.to_bits(), p.re.to_bits());
    assert_eq!(z.im.value.to_bits(), p.im.to_bits());
    let r = plane_wave_reflection_coefficient_u(
        Complex::new(m(10.0, 0.5), m(-12.0, 0.5)),
        m(0.6, 0.01),
    )
    .unwrap();
    let p = plane_wave_reflection_coefficient(Complex::new(10.0_f64, -12.0), 0.6).unwrap();
    assert_eq!(r.re.value.to_bits(), p.re.to_bits());
    assert_eq!(r.im.value.to_bits(), p.im.to_bits());
    let r = ray_radius_of_curvature_u(m(340.0, 2.0), m(0.1, 0.01), m(0.2, 0.01)).unwrap();
    assert_eq!(
        r.value.to_bits(),
        ray_radius_of_curvature(340.0_f64, 0.1, 0.2)
            .unwrap()
            .to_bits()
    );
    let r = ray_height_u(m(340.0, 2.0), m(-0.05, 0.005), m(0.1, 0.01), m(500.0, 1.0)).unwrap();
    assert_eq!(
        r.value.to_bits(),
        ray_height(340.0_f64, -0.05, 0.1, 500.0).unwrap().to_bits()
    );
    let r = shadow_zone_distance_u(m(2.0, 0.1), m(1.5, 0.1), m(340.0, 2.0), m(-0.1, 0.01)).unwrap();
    assert_eq!(
        r.value.to_bits(),
        shadow_zone_distance(2.0_f64, 1.5, 340.0, -0.1)
            .unwrap()
            .to_bits()
    );
    let r = point_source_level_u(m(100.0, 1.0), m(2.0, 0.1), m(50.0, 0.5)).unwrap();
    assert_eq!(
        r.value.to_bits(),
        point_source_level(100.0_f64, 2.0, 50.0).unwrap().to_bits()
    );
    let r = divergence_between_u(m(10.0, 0.1), m(100.0, 1.0)).unwrap();
    assert_eq!(
        r.value.to_bits(),
        divergence_between(10.0_f64, 100.0).unwrap().to_bits()
    );
    let r = line_source_level_u(m(100.0, 1.0), m(50.0, 0.5)).unwrap();
    assert_eq!(
        r.value.to_bits(),
        line_source_level(100.0_f64, 50.0).unwrap().to_bits()
    );
    let r = finite_line_source_level_u(m(100.0, 1.0), m(50.0, 0.5), m(-20.0, 0.1), m(30.0, 0.1))
        .unwrap();
    assert_eq!(
        r.value.to_bits(),
        finite_line_source_level(100.0_f64, 50.0, -20.0, 30.0)
            .unwrap()
            .to_bits()
    );
    // f32: the value has the bits of the plain f32 result.
    let r = line_source_level_u(
        Measured::new(100.0_f32, 1.0).unwrap(),
        Measured::new(50.0_f32, 0.5).unwrap(),
    )
    .unwrap();
    assert_eq!(
        r.value.to_bits(),
        line_source_level(100.0_f32, 50.0).unwrap().to_bits()
    );
}

#[test]
fn exact_inputs_give_std_dev_zero() {
    let r = ground::specular_cos_angle_u(e(1.0), e(2.0), e(4.0)).unwrap();
    assert_eq!(r.std_dev.to_bits(), 0.0_f64.to_bits());
    let r = ray_height_u(e(340.0), e(-0.05), e(0.1), e(500.0)).unwrap();
    assert_eq!(r.std_dev.to_bits(), 0.0_f64.to_bits());
    let z = delany_bazley_impedance_u(e(1000.0), e(1.0e6)).unwrap();
    assert_eq!(z.re.std_dev.to_bits(), 0.0_f64.to_bits());
    assert_eq!(z.im.std_dev.to_bits(), 0.0_f64.to_bits());
    let r = finite_line_source_level_u(e(100.0), e(50.0), e(-20.0), e(30.0)).unwrap();
    assert_eq!(r.std_dev.to_bits(), 0.0_f64.to_bits());
}

#[test]
fn near_limit_names_the_input() {
    let w = |r: Option<ricemath_outdoor_sound::uncertain::Warning>| {
        let w = r.expect("a warning");
        assert_eq!(w.kind, WarningKind::NearLimit);
        w.input
    };
    let r = ground::specular_cos_angle_u(m(0.1, 0.1), m(2.0, 0.0), m(4.0, 0.0)).unwrap();
    assert_eq!(w(r.warning), "source_height");
    let r = ground::specular_cos_angle_u(m(1.0, 0.1), m(2.0, 0.0), m(4.0, 0.0)).unwrap();
    assert!(r.warning.is_none());
    let r = ray_radius_of_curvature_u(m(340.0, 1.0), m(0.1, 0.0), m(1.56, 0.01)).unwrap();
    assert_eq!(w(r.warning), "launch_angle");
    let r = ray_radius_of_curvature_u(m(340.0, 1.0), m(0.01, 0.01), m(0.1, 0.0)).unwrap();
    assert_eq!(w(r.warning), "gradient");
    let r = plane_wave_reflection_coefficient_u(Complex::new(m(0.1, 0.1), e(1.0)), m(0.5, 0.0))
        .unwrap();
    assert_eq!(w(r.re.warning), "impedance_re");
    let r = finite_line_source_level_u(e(100.0), e(50.0), m(10.0, 0.2), m(10.1, 0.2)).unwrap();
    assert!(matches!(w(r.warning), "start" | "end"));
    let r = shadow_zone_distance_u(m(0.05, 0.1), e(1.5), e(340.0), e(-0.1)).unwrap();
    assert_eq!(w(r.warning), "source_height");
    // The ray that nearly turns vertical: the discriminant is within 2 standard deviations of 0.
    let r = ray_height_u(e(340.0), m(-0.05, 0.001), e(0.1), e(6000.0)).unwrap();
    assert!(r.warning.is_some());
}

#[test]
fn infinite_slope_at_height_zero_is_unavailable_only_for_an_uncertain_input() {
    // sqrt(h) has an infinite slope at h = 0: no correct +/-, so the output is unavailable.
    let err = shadow_zone_distance_u(m(0.0, 0.1), e(1.5), e(340.0), e(-0.1)).unwrap_err();
    match err {
        UncertainError::Unavailable(u) => assert!(u.reason.contains("source_height")),
        other => panic!("{other}"),
    }
    // An exact input at 0 is not used: the plain value with the std_dev of the others.
    let r = shadow_zone_distance_u(e(0.0), m(1.5, 0.1), e(340.0), e(-0.1)).unwrap();
    let p = shadow_zone_distance(0.0_f64, 1.5, 340.0, -0.1).unwrap();
    assert_eq!(r.value.to_bits(), p.to_bits());
    assert!(r.std_dev > 0.0);
    let r = shadow_zone_distance_u(e(0.0), e(0.0), e(340.0), m(-0.1, 0.01)).unwrap();
    assert_eq!(r.value.to_bits(), 0.0_f64.to_bits());
    // `_propagate` promises the full gradient: unavailable also for exact inputs.
    let err =
        shadow_zone_distance_propagate(&[0.0, 1.5, 340.0, -0.1], &[0.0; 4], None).unwrap_err();
    assert!(matches!(err, UncertainError::Unavailable(_)));
}

struct Rng(u64);
impl Rng {
    fn unit(&mut self) -> f64 {
        self.0 ^= self.0 << 13;
        self.0 ^= self.0 >> 7;
        self.0 ^= self.0 << 17;
        let bits = self.0 >> 11;
        let high = u32::try_from(bits >> 32).unwrap();
        let low = u32::try_from(bits & 0xffff_ffff).unwrap();
        (f64::from(high) * 4_294_967_296.0 + f64::from(low) + 0.5) / 9_007_199_254_740_992.0
    }
    fn normal(&mut self) -> f64 {
        let (a, b) = (self.unit(), self.unit());
        (-2.0 * a.ln()).sqrt() * (2.0 * core::f64::consts::PI * b).cos()
    }
}

fn mc_std<const N: usize>(
    n: u32,
    v: [f64; N],
    s: [f64; N],
    rho01: f64,
    f: impl Fn(&[f64; N]) -> f64,
) -> f64 {
    let mut rng = Rng(0x9E37_79B9_7F4A_7C15);
    let (mut sum, mut sum2) = (0.0, 0.0);
    for _ in 0..n {
        let z: [f64; N] = core::array::from_fn(|_| rng.normal());
        let mut x: [f64; N] = core::array::from_fn(|i| v[i] + s[i] * z[i]);
        if N > 1 {
            // Inputs 0 and 1 are linked with the correlation rho01.
            x[1] = v[1] + s[1] * (rho01 * z[0] + (1.0 - rho01 * rho01).sqrt() * z[1]);
        }
        let y = f(&x);
        sum += y;
        sum2 += y * y;
    }
    let mean = sum / f64::from(n);
    (sum2 / f64::from(n) - mean * mean).sqrt()
}

fn within(a: f64, b: f64) -> bool {
    (a / b - 1.0).abs() < 0.05
}

#[test]
fn monte_carlo_agrees_for_five_functions_one_with_linked_inputs() {
    let n = 20_000;
    // two_ray_excess_attenuation with the heights linked (r = 0.8).
    let (v, s) = (
        [2.0, 1.0, 50.0, 3.0, 0.5, -0.2],
        [0.1, 0.1, 0.5, 0.0, 0.05, 0.05],
    );
    let mut corr = [[0.0_f64; 6]; 6];
    for (i, row) in corr.iter_mut().enumerate() {
        row[i] = 1.0;
    }
    corr[0][1] = 0.8;
    corr[1][0] = 0.8;
    let p = ground::two_ray_excess_attenuation_propagate(&v, &s, Some(&corr)).unwrap();
    let mc = mc_std(n, v, s, 0.8, |x| {
        ground::two_ray_excess_attenuation(x[0], x[1], x[2], x[3], Complex::new(x[4], x[5]))
            .unwrap()
    });
    assert!(within(p.output.std_dev, mc), "{} {mc}", p.output.std_dev);
    // The same without the link differs from the linked result.
    let q = ground::two_ray_excess_attenuation_propagate(&v, &s, None).unwrap();
    assert!((q.output.std_dev - p.output.std_dev).abs() > 1e-6);

    let (v, s) = ([340.0, -0.05, 0.1, 500.0], [2.0, 0.005, 0.01, 1.0]);
    let p = ray_height_propagate(&v, &s, None).unwrap();
    let mc = mc_std(n, v, s, 0.0, |x| {
        ray_height(x[0], x[1], x[2], x[3]).unwrap()
    });
    assert!(within(p.output.std_dev, mc), "{} {mc}", p.output.std_dev);

    let (v, s) = ([2.0, 1.5, 340.0, -0.1], [0.1, 0.1, 2.0, 0.005]);
    let p = shadow_zone_distance_propagate(&v, &s, None).unwrap();
    let mc = mc_std(n, v, s, 0.0, |x| {
        shadow_zone_distance(x[0], x[1], x[2], x[3]).unwrap()
    });
    assert!(within(p.output.std_dev, mc), "{} {mc}", p.output.std_dev);

    let (v, s) = ([100.0, 50.0, -20.0, 30.0], [1.0, 0.5, 0.1, 0.1]);
    let p = finite_line_source_level_propagate(&v, &s, None).unwrap();
    let mc = mc_std(n, v, s, 0.0, |x| {
        finite_line_source_level(x[0], x[1], x[2], x[3]).unwrap()
    });
    assert!(within(p.output.std_dev, mc), "{} {mc}", p.output.std_dev);

    let (v, s) = ([100.0, 2.0, 50.0], [1.0, 0.1, 0.5]);
    let p = point_source_level_propagate(&v, &s, None).unwrap();
    let mc = mc_std(n, v, s, 0.0, |x| {
        point_source_level(x[0], x[1], x[2]).unwrap()
    });
    assert!(within(p.output.std_dev, mc), "{} {mc}", p.output.std_dev);
}

#[test]
fn errors() {
    assert!(matches!(
        line_source_level_u(m(100.0, 1.0), m(0.0, 0.1)),
        Err(UncertainError::Plain(_))
    ));
    let converted: Result<Measured<f64>, UncertainError> =
        Measured::new(1.0_f64, -1.0).map_err(UncertainError::from);
    assert!(matches!(converted, Err(UncertainError::BadStdDev { .. })));
    let bad = line_source_level_propagate(&[100.0, 50.0], &[f64::NAN, 0.5], None);
    assert!(matches!(
        bad,
        Err(UncertainError::BadStdDev {
            input: "sound_power_level"
        })
    ));
    let asym = [[1.0, 0.5], [0.4, 1.0]];
    assert!(matches!(
        line_source_level_propagate(&[100.0, 50.0], &[1.0, 0.5], Some(&asym)),
        Err(UncertainError::BadCorrelation { .. })
    ));
    let diag = [[2.0, 0.0], [0.0, 1.0]];
    assert!(matches!(
        divergence_between_propagate(&[10.0, 100.0], &[0.1, 1.0], Some(&diag)),
        Err(UncertainError::BadCorrelation { .. })
    ));
    let indef = [[1.0, 2.0], [2.0, 1.0]];
    assert!(divergence_between_propagate(&[10.0, 100.0], &[0.1, 1.0], Some(&indef)).is_err());
    // A gradient of an exact input is still in the result.
    let p = divergence_between_propagate(&[10.0, 100.0], &[0.0, 1.0], None).unwrap();
    assert!(p.gradient[0] != 0.0);
}
