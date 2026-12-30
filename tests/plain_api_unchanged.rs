//! Pins the plain (no uncertainty) API: each public signature of `src/`, each function of
//! `capi/include/ricemath_outdoorsound.h` and the result bits of each scalar function at normal points.
//!
//! The data is `tests/data/plain_api.txt`. To write it again, run from the repository root:
//! `cargo test --offline --test plain_api_unchanged -- --ignored --nocapture print_data 2>/dev/null | sed -n 's/^DATA //p' > tests/data/plain_api.txt`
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
//!
//! The test never writes the data. A new function is allowed; a changed or missing pinned line fails.

use std::collections::BTreeMap;
use std::io::Write;

use ricemath_outdoor_sound as r;
use ricemath_outdoor_sound::{Complex, Error, Float};

const DATA: &str = include_str!("data/plain_api.txt");
const HEADER: &str = include_str!("../capi/include/ricemath_outdoorsound.h");

const MODULES: [(&str, &str); 8] = [
    ("absorption", include_str!("../src/absorption.rs")),
    ("barrier", include_str!("../src/barrier.rs")),
    ("budget", include_str!("../src/budget.rs")),
    ("ground", include_str!("../src/ground.rs")),
    ("reflection", include_str!("../src/reflection.rs")),
    ("refraction", include_str!("../src/refraction.rs")),
    ("spreading", include_str!("../src/spreading.rs")),
    ("batch", include_str!("../src/batch.rs")),
];

type Points = [&'static [f64]; 3];

fn squeeze(text: &str) -> String {
    text.split_whitespace().collect::<Vec<_>>().join(" ")
}

/// `key -> text` of each public function at column 0 of a source file (up to the opening brace).
fn signatures() -> BTreeMap<String, String> {
    let mut out = BTreeMap::new();
    for (module, source) in MODULES {
        let mut lines = source.lines();
        while let Some(line) = lines.next() {
            if !(line.starts_with("pub fn ") || line.starts_with("pub const fn ")) {
                continue;
            }
            let mut text = line.to_string();
            while !text.trim_end().ends_with('{') && !text.trim_end().ends_with(';') {
                match lines.next() {
                    Some(next) => {
                        text.push(' ');
                        text.push_str(next);
                    }
                    None => break,
                }
            }
            let text = squeeze(text.trim_end().trim_end_matches('{'));
            let name = text
                .split(['<', '('])
                .next()
                .and_then(|head| head.rsplit(' ').next())
                .unwrap_or_default()
                .to_string();
            out.insert(format!("{module}::{name}"), text);
        }
    }
    out
}

/// `name -> prototype` of each function of the C header.
fn prototypes() -> BTreeMap<String, String> {
    let mut out = BTreeMap::new();
    for line in HEADER.lines() {
        if !(line.starts_with("int32_t rm_") || line.starts_with("const char * rm_")) {
            continue;
        }
        let head = line.split('(').next().unwrap_or_default();
        let name = head.rsplit(' ').next().unwrap_or_default();
        out.insert(name.to_string(), squeeze(line));
    }
    out
}

/// Normal points of each function with a plain result: name and 3 argument lists.
const POINTS: [(&str, Points); 20] = [
    (
        "molar_concentration_water_vapour",
        [
            &[50.0, 293.15, 101_325.0],
            &[20.0, 283.0, 95000.0],
            &[80.0, 303.0, 101_325.0],
        ],
    ),
    (
        "barrier_path_difference",
        [
            &[0.0, 2.0, 10.0, 4.0, 30.0, 1.5],
            &[0.0, 1.5, 8.0, 3.0, 25.0, 1.0],
            &[0.0, 3.0, 20.0, 5.0, 60.0, 2.0],
        ],
    ),
    (
        "fresnel_number",
        [&[0.3, 0.343], &[1.2, 0.17], &[0.05, 0.686]],
    ),
    (
        "barrier_attenuation",
        [
            &[0.3, 0.343, 20.0, 40.0, 1.0],
            &[1.2, 0.17, 20.0, 40.0, 0.9],
            &[0.05, 0.686, 20.0, 40.0, 1.0],
        ],
    ),
    ("kurze_anderson_attenuation", [&[0.5], &[2.0], &[10.0]]),
    (
        "receiver_level",
        [
            &[100.0, 3.0, 40.0, 2.0, 1.0],
            &[90.0, 0.0, 30.0, 5.0, 0.5],
            &[110.0, 1.5, 50.0, 3.0, 2.0],
        ],
    ),
    (
        "a_weighted_level",
        [
            &[70.0, 65.0, -16.1, -8.6],
            &[80.0, 75.0, -26.2, -3.2],
            &[60.0, 62.0, 0.0, 1.2],
        ],
    ),
    (
        "ground_attenuation_alternative",
        [&[1.5, 100.0], &[3.0, 250.0], &[0.5, 60.0]],
    ),
    (
        "path_length_difference",
        [&[2.0, 1.5, 50.0], &[5.0, 1.5, 200.0], &[1.0, 1.0, 20.0]],
    ),
    (
        "specular_cos_angle",
        [&[2.0, 1.5, 50.0], &[5.0, 1.5, 200.0], &[1.0, 1.0, 20.0]],
    ),
    (
        "two_ray_excess_attenuation",
        [
            &[2.0, 1.5, 50.0, 2.5, 0.6, -0.2],
            &[5.0, 1.5, 200.0, 5.0, 0.8, -0.1],
            &[1.0, 1.0, 20.0, 1.0, 0.5, -0.4],
        ],
    ),
    (
        "delany_bazley_impedance",
        [
            &[1000.0, 200_000.0],
            &[250.0, 50_000.0],
            &[4000.0, 300_000.0],
        ],
    ),
    (
        "plane_wave_reflection_coefficient",
        [&[8.0, -6.0, 0.2], &[3.0, -2.0, 0.5], &[12.0, -9.0, 0.1]],
    ),
    (
        "ray_radius_of_curvature",
        [
            &[340.0, 0.1, 0.05],
            &[343.0, -0.05, 0.1],
            &[330.0, 0.2, 0.02],
        ],
    ),
    (
        "ray_height",
        [
            &[340.0, 0.1, 0.05, 100.0],
            &[343.0, -0.05, 0.1, 200.0],
            &[330.0, 0.2, 0.02, 50.0],
        ],
    ),
    (
        "shadow_zone_distance",
        [
            &[2.0, 1.5, 340.0, -0.1],
            &[5.0, 2.0, 343.0, -0.05],
            &[1.0, 1.0, 330.0, -0.2],
        ],
    ),
    (
        "point_source_level",
        [
            &[100.0, 1.0, 50.0],
            &[90.0, 2.0, 200.0],
            &[110.0, 4.0, 20.0],
        ],
    ),
    (
        "divergence_between",
        [&[10.0, 100.0], &[1.0, 50.0], &[20.0, 400.0]],
    ),
    (
        "line_source_level",
        [&[80.0, 50.0], &[70.0, 200.0], &[90.0, 20.0]],
    ),
    (
        "finite_line_source_level",
        [
            &[80.0, 50.0, -20.0, 30.0],
            &[70.0, 200.0, -50.0, 80.0],
            &[90.0, 20.0, -5.0, 10.0],
        ],
    ),
];

fn eval<T: Float>(name: &str, a: &[f64]) -> Result<Vec<T>, Error> {
    let g = |i: usize| T::from_f64(a.get(i).copied().unwrap_or(0.0));
    let one = |v: Result<T, Error>| v.map(|x| vec![x]);
    let cx = |v: Result<Complex<T>, Error>| v.map(|c| vec![c.re, c.im]);
    match name {
        "molar_concentration_water_vapour" => {
            one(r::molar_concentration_water_vapour(g(0), g(1), g(2)))
        }
        "barrier_path_difference" => one(r::barrier_path_difference(
            [g(0), g(1)],
            [g(2), g(3)],
            [g(4), g(5)],
        )),
        "fresnel_number" => one(r::fresnel_number(g(0), g(1))),
        "barrier_attenuation" => one(r::barrier_attenuation(g(0), g(1), g(2), g(3), g(4))),
        "kurze_anderson_attenuation" => one(r::kurze_anderson_attenuation(g(0))),
        "receiver_level" => one(r::receiver_level(g(0), g(1), &[g(2), g(3), g(4)])),
        "a_weighted_level" => one(r::a_weighted_level(&[g(0), g(1)], &[g(2), g(3)])),
        "ground_attenuation_alternative" => one(r::ground_attenuation_alternative(g(0), g(1))),
        "path_length_difference" => one(r::path_length_difference(g(0), g(1), g(2))),
        "specular_cos_angle" => one(r::specular_cos_angle(g(0), g(1), g(2))),
        "two_ray_excess_attenuation" => one(r::two_ray_excess_attenuation(
            g(0),
            g(1),
            g(2),
            g(3),
            Complex::new(g(4), g(5)),
        )),
        "delany_bazley_impedance" => cx(r::delany_bazley_impedance(g(0), g(1))),
        "plane_wave_reflection_coefficient" => cx(r::plane_wave_reflection_coefficient(
            Complex::new(g(0), g(1)),
            g(2),
        )),
        "ray_radius_of_curvature" => one(r::ray_radius_of_curvature(g(0), g(1), g(2))),
        "ray_height" => one(r::ray_height(g(0), g(1), g(2), g(3))),
        "shadow_zone_distance" => one(r::shadow_zone_distance(g(0), g(1), g(2), g(3))),
        "point_source_level" => one(r::point_source_level(g(0), g(1), g(2))),
        "divergence_between" => one(r::divergence_between(g(0), g(1))),
        "line_source_level" => one(r::line_source_level(g(0), g(1))),
        "finite_line_source_level" => one(r::finite_line_source_level(g(0), g(1), g(2), g(3))),
        _ => Err(Error::NoValue {
            reason: "unknown name",
        }),
    }
}

/// The result text: bits of each number in hex (an f32 is widened to f64 first, which keeps its bits), or `err`.
fn render<T: Float>(name: &str, a: &[f64]) -> String {
    match eval::<T>(name, a) {
        Ok(v) => v
            .iter()
            .map(|x| format!("{:016x}", x.to_f64().to_bits()))
            .collect::<Vec<_>>()
            .join(" "),
        Err(_) => "err".to_string(),
    }
}

fn lines() -> Vec<(String, String)> {
    let mut all: Vec<(String, String)> = Vec::new();
    all.extend(
        signatures()
            .into_iter()
            .map(|(k, v)| (format!("sig {k}"), v)),
    );
    all.extend(
        prototypes()
            .into_iter()
            .map(|(k, v)| (format!("hdr {k}"), v)),
    );
    for (name, points) in POINTS {
        for (i, a) in points.iter().enumerate() {
            all.push((format!("res f64 {name} {i}"), render::<f64>(name, a)));
            all.push((format!("res f32 {name} {i}"), render::<f32>(name, a)));
        }
    }
    all
}

#[test]
#[ignore = "writes the data to stdout for tests/data/plain_api.txt"]
fn print_data() {
    let mut out = std::io::stdout().lock();
    for (key, value) in lines() {
        writeln!(out, "DATA {key} = {value}").unwrap_or_default();
    }
}

#[test]
fn plain_api_is_unchanged() {
    let now: BTreeMap<String, String> = lines().into_iter().collect();
    let mut bad = Vec::new();
    let mut pinned = 0_usize;
    for line in DATA.lines().filter(|l| !l.trim().is_empty()) {
        let Some((key, value)) = line.split_once(" = ") else {
            bad.push(format!("malformed data line: {line}"));
            continue;
        };
        pinned += 1;
        match now.get(key) {
            None => bad.push(format!("{key}: missing now (pinned: {value})")),
            Some(v) if v != value => {
                bad.push(format!("{key}: changed\n  pinned: {value}\n  now:    {v}"));
            }
            Some(_) => {}
        }
    }
    assert!(pinned >= 150, "the data holds only {pinned} lines");
    assert!(bad.is_empty(), "plain API changed:\n{}", bad.join("\n"));
}

#[test]
fn every_pinned_function_has_three_points_and_a_value() {
    for (name, points) in POINTS {
        assert_eq!(points.len(), 3, "{name}");
        for a in points {
            assert_ne!(render::<f64>(name, a), "err", "{name} {a:?}");
        }
    }
}

/// The version of `libm` is exact in each manifest, so that all ricemath libraries use the same one.
#[test]
fn libm_version_is_exact() {
    for (name, text) in [
        ("Cargo.toml", include_str!("../Cargo.toml")),
        (
            "go/testdata/Cargo.toml",
            include_str!("../go/testdata/Cargo.toml"),
        ),
    ] {
        let line = text
            .lines()
            .find(|l| l.trim_start().starts_with("libm"))
            .unwrap_or_default();
        assert!(line.contains("\"=0.2.16\""), "{name}: {line}");
        assert!(!text.contains("force-soft-floats"), "{name}");
    }
}
