//! Tests of the `_u` and `_propagate` calls of part 1: the reference replay, the bits of the
//! value, exact inputs, `near_limit` warnings, corners with a fixed-seed Monte Carlo run, and the
//! errors. The reference file is made by `tools/oracle/uncertain_reference.py` (mpmath).

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::absorption::*;
use ricemath_outdoor_sound::barrier::*;
use ricemath_outdoor_sound::budget::*;
use ricemath_outdoor_sound::ground::path_length_difference_u;
use ricemath_outdoor_sound::uncertain::{
    Measured, Unavailable, Uncertain, UncertainError, Warning, WarningKind,
};
use ricemath_outdoor_sound::{Error, ground};

macro_rules! rep {
    ($f:path, $n:literal, $v:expr, $s:expr) => {{
        let mut v = [0.0_f64; $n];
        let mut s = [0.0_f64; $n];
        v.copy_from_slice($v);
        s.copy_from_slice($s);
        let p = $f(&v, &s, None).unwrap();
        (p.gradient.to_vec(), p.output.std_dev)
    }};
}

const PART2: [&str; 13] = [
    "specular_cos_angle",
    "two_ray_excess_attenuation",
    "delany_bazley_impedance",
    "plane_wave_reflection_coefficient",
    "ray_radius_of_curvature",
    "ray_height",
    "shadow_zone_distance",
    "point_source_level",
    "divergence_between",
    "line_source_level",
    "finite_line_source_level",
    "",
    "",
];

fn nums(s: &str) -> Vec<f64> {
    s.split(',').map(|x| x.parse().unwrap()).collect()
}

fn close(a: f64, b: f64, tol: f64) -> bool {
    (a - b).abs() <= tol * b.abs().max(1e-300)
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
        let (got, got_sd) = match c[0] {
            "saturation_pressure_ratio" => rep!(saturation_pressure_ratio_propagate, 1, &v, &s),
            "molar_concentration_water_vapour" => {
                rep!(molar_concentration_water_vapour_propagate, 3, &v, &s)
            }
            "relaxation_frequency_oxygen" => rep!(relaxation_frequency_oxygen_propagate, 2, &v, &s),
            "relaxation_frequency_nitrogen" => {
                rep!(relaxation_frequency_nitrogen_propagate, 3, &v, &s)
            }
            "attenuation_coefficient" => rep!(attenuation_coefficient_propagate, 4, &v, &s),
            "fresnel_number" => rep!(fresnel_number_propagate, 2, &v, &s),
            "barrier_attenuation" => rep!(barrier_attenuation_propagate, 5, &v, &s),
            "barrier_path_difference" => rep!(barrier_path_difference_propagate, 6, &v, &s),
            "kurze_anderson_attenuation" => rep!(kurze_anderson_attenuation_propagate, 1, &v, &s),
            "meteorological_correction" => rep!(meteorological_correction_propagate, 4, &v, &s),
            "ground_attenuation_alternative" => {
                rep!(ground_attenuation_alternative_propagate, 2, &v, &s)
            }
            "path_length_difference" => rep!(ground::path_length_difference_propagate, 3, &v, &s),
            // The rows of part 2 are replayed by tests/uncertain.rs.
            other if PART2.contains(&other.split('.').next().unwrap_or(other)) => continue,
            other => panic!("unknown function {other}"),
        };
        for (a, b) in got.iter().zip(&g) {
            assert!(close(*a, *b, 1e-9), "{} gradient {a} vs {b}", c[0]);
        }
        assert!(close(got_sd, sd, 1e-9), "{} std_dev {got_sd} vs {sd}", c[0]);
        rows += 1;
    }
    assert!(rows >= 30);
}

fn m(v: f64, s: f64) -> Measured<f64> {
    Measured::new(v, s).unwrap()
}

#[test]
fn value_has_the_bits_of_the_plain_result_and_exact_gives_zero() {
    let e = Measured::<f64>::exact;
    let r = attenuation_coefficient_u(e(4000.0), e(283.15), e(70.0), e(101_325.0)).unwrap();
    let p = attenuation_coefficient(4000.0_f64, 283.15, 70.0, 101_325.0).unwrap();
    assert_eq!(r.value.to_bits(), p.to_bits());
    assert_eq!(r.std_dev, 0.0);
    let r = barrier_attenuation_u(m(1.0, 0.1), m(0.5, 0.0), e(20.0), e(1.0), e(0.9)).unwrap();
    let p = barrier_attenuation(1.0_f64, 0.5, 20.0, 1.0, 0.9).unwrap();
    assert_eq!(r.value.to_bits(), p.to_bits());
    assert!(r.std_dev > 0.0);
    let r = path_length_difference_u(
        Measured::exact(2.0_f32),
        Measured::exact(2.0),
        Measured::exact(50.0),
    )
    .unwrap();
    assert_eq!(
        r.value.to_bits(),
        path_length_difference(2.0_f32, 2.0, 50.0)
            .unwrap()
            .to_bits()
    );
    assert_eq!(r.std_dev, 0.0);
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

fn mc_std(n: u32, mut f: impl FnMut(&mut Rng) -> f64) -> f64 {
    let mut rng = Rng(0x9E37_79B9_7F4A_7C15);
    let (mut s, mut s2) = (0.0, 0.0);
    for _ in 0..n {
        let y = f(&mut rng);
        s += y;
        s2 += y * y;
    }
    let mean = s / f64::from(n);
    (s2 / f64::from(n) - mean * mean).sqrt()
}

#[test]
fn corner_meteorological_correction_with_linked_heights() {
    // distance = 10 (hs + hr) = 35: the seam; heights linked with r = 0.8.
    let corr = [
        [1.0, 0.0, 0.0, 0.0],
        [0.0, 1.0, 0.8, 0.0],
        [0.0, 0.8, 1.0, 0.0],
        [0.0, 0.0, 0.0, 1.0],
    ];
    let p = meteorological_correction_propagate(
        &[2.0, 2.0, 1.5, 35.0],
        &[0.0, 0.1, 0.1, 1.0],
        Some(&corr),
    )
    .unwrap();
    assert_eq!(
        p.output.warning.map(|w| w.kind),
        Some(WarningKind::NearLimit)
    );
    let mc = mc_std(200_000, |r| {
        let (z1, z2) = (r.normal(), r.normal());
        let hs = 2.0 + 0.1 * z1;
        let hr = 1.5 + 0.1 * (0.8 * z1 + 0.6 * z2);
        let d = 35.0 + r.normal();
        meteorological_correction(2.0, hs, hr, d).unwrap()
    });
    assert!(
        p.output.std_dev >= 0.99 * mc,
        "{} vs {mc}",
        p.output.std_dev
    );
}

#[test]
fn corner_ground_attenuation_alternative() {
    let p = ground_attenuation_alternative_propagate(&[1.5, 20.0], &[0.05, 0.5], None).unwrap();
    assert!(p.output.warning.is_some());
    let mc = mc_std(200_000, |r| {
        ground_attenuation_alternative(1.5 + 0.05 * r.normal(), 20.0 + 0.5 * r.normal()).unwrap()
    });
    assert!(
        p.output.std_dev >= 0.99 * mc,
        "{} vs {mc}",
        p.output.std_dev
    );
    let far = ground_attenuation_alternative_u(m(1.5, 0.05), m(100.0, 0.5)).unwrap();
    assert!(far.warning.is_none());
}

#[test]
fn corner_kurze_anderson_at_zero() {
    let r = kurze_anderson_attenuation_u(m(0.03, 0.02)).unwrap();
    assert_eq!(r.warning.map(|w| w.input), Some("fresnel_number"));
    let mc = mc_std(200_000, |g| {
        kurze_anderson_attenuation((0.03 + 0.02 * g.normal()).max(0.0)).unwrap()
    });
    assert!(r.std_dev >= 0.99 * mc, "{} vs {mc}", r.std_dev);
    let p = kurze_anderson_attenuation_propagate(&[0.0], &[0.0], None).unwrap();
    assert!(
        (p.gradient[0] - 18.19_f64).abs() < 0.01,
        "{}",
        p.gradient[0]
    );
    assert_eq!(p.output.std_dev, 0.0);
}

#[test]
fn monte_carlo_without_a_corner() {
    let r = attenuation_coefficient_u(
        m(4000.0, 0.0),
        m(283.15, 0.5),
        m(70.0, 2.0),
        m(101_325.0, 0.0),
    )
    .unwrap();
    assert!(r.warning.is_none());
    let mc = mc_std(100_000, |g| {
        attenuation_coefficient(
            4000.0,
            283.15 + 0.5 * g.normal(),
            70.0 + 2.0 * g.normal(),
            101_325.0,
        )
        .unwrap()
    });
    assert!((r.std_dev / mc - 1.0).abs() < 0.03, "{} vs {mc}", r.std_dev);
    let r = path_length_difference_u(m(2.0, 0.1), m(2.0, 0.1), m(50.0, 0.5)).unwrap();
    let mc = mc_std(100_000, |g| {
        path_length_difference(
            2.0 + 0.1 * g.normal(),
            2.0 + 0.1 * g.normal(),
            50.0 + 0.5 * g.normal(),
        )
        .unwrap()
    });
    assert!((r.std_dev / mc - 1.0).abs() < 0.03, "{} vs {mc}", r.std_dev);
}

use ricemath_outdoor_sound::path_length_difference;

#[test]
fn near_limit_names_the_input() {
    let w = |r: Result<Uncertain<f64>, UncertainError>| r.unwrap().warning.map(|w| w.input);
    assert_eq!(
        w(saturation_pressure_ratio_u(m(1.0, 0.6))),
        Some("temperature")
    );
    assert_eq!(w(saturation_pressure_ratio_u(m(293.0, 0.6))), None);
    assert_eq!(
        w(molar_concentration_water_vapour_u(
            m(99.0, 0.6),
            m(293.0, 0.1),
            m(101_325.0, 1.0)
        )),
        Some("relative_humidity")
    );
    assert_eq!(
        w(barrier_attenuation_u(
            m(1.0, 0.0),
            m(0.5, 0.0),
            m(20.0, 0.0),
            m(1.0, 0.0),
            m(0.99, 0.01)
        )),
        Some("meteorological_factor")
    );
    assert_eq!(
        w(fresnel_number_u(m(1.0, 0.1), m(0.05, 0.03))),
        Some("wavelength")
    );
}

#[test]
fn errors() {
    assert_eq!(
        fresnel_number_propagate(&[1.0, 0.5], &[-1.0, 0.0], None),
        Err(UncertainError::BadStdDev {
            input: "path_difference"
        })
    );
    assert!(matches!(
        fresnel_number_u(m(1.0, 0.0), m(-0.5, 0.0)),
        Err(UncertainError::Plain(Error::InvalidInput {
            name: "wavelength",
            ..
        }))
    ));
    let bad = |c: [[f64; 2]; 2]| fresnel_number_propagate(&[1.0, 0.5], &[0.1, 0.1], Some(&c));
    assert!(matches!(
        bad([[1.0, 0.5], [0.4, 1.0]]),
        Err(UncertainError::BadCorrelation { .. })
    ));
    assert!(matches!(
        bad([[2.0, 0.0], [0.0, 1.0]]),
        Err(UncertainError::BadCorrelation { .. })
    ));
    assert!(matches!(
        bad([[1.0, 1.5], [1.5, 1.0]]),
        Err(UncertainError::BadCorrelation { .. })
    ));
    assert!(bad([[1.0, 1.0], [1.0, 1.0]]).is_ok());
    let three = [[1.0, 0.9, -0.9], [0.9, 1.0, 0.9], [-0.9, 0.9, 1.0]];
    let r = path_length_difference_propagate_three(&three);
    assert!(matches!(r, Err(UncertainError::BadCorrelation { .. })));
}

fn path_length_difference_propagate_three(c: &[[f64; 3]; 3]) -> Result<(), UncertainError> {
    ground::path_length_difference_propagate(&[2.0, 2.0, 50.0], &[0.1, 0.1, 0.5], Some(c))
        .map(|_| ())
}

#[test]
fn display_forms() {
    let u = Uncertain {
        value: 1.5_f64,
        std_dev: 0.25,
        warning: Some(Warning {
            kind: WarningKind::NearLimit,
            input: "distance",
        }),
    };
    assert_eq!(
        format!("{u}"),
        "1.5 +/- 0.25 (warning: near_limit: distance)"
    );
    assert_eq!(
        format!(
            "{}",
            UncertainError::Unavailable(Unavailable { reason: "x" })
        ),
        "unavailable: x"
    );
    assert_eq!(
        format!("{}", UncertainError::BadStdDev { input: "t" }),
        "std_dev of input `t` is negative, infinite or NaN"
    );
}
