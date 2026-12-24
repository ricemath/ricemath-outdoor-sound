//! Runs each Rust example of the uncertainty guide and compares its output with the block after it.
//! Also checks the order of the README and the guide: the plain call comes first.

use ricemath_outdoor_sound::absorption::{attenuation_coefficient, attenuation_coefficient_u};
use ricemath_outdoor_sound::uncertain::Measured;

const GUIDE: &str = include_str!("../docs/guide/numbers-with-an-uncertainty.md");
const INDEX: &str = include_str!("../docs/guide/index.md");
const README: &str = include_str!("../README.md");

const PLAIN_CODE: &str = "use ricemath_outdoor_sound::absorption::attenuation_coefficient;\n\nfn main() {\n    let alpha = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap();\n    println!(\"{alpha:.5} dB/m\");\n}";
const UNCERTAIN_CODE: &str = "use ricemath_outdoor_sound::absorption::attenuation_coefficient_u;\nuse ricemath_outdoor_sound::uncertain::Measured;\n\nfn main() {\n    let m = |value, std_dev| Measured::new(value, std_dev).unwrap();\n    let alpha = attenuation_coefficient_u(\n        m(1000.0_f64, 0.0),\n        m(293.15, 0.5),\n        m(50.0, 2.0),\n        m(101_325.0, 0.0),\n    )\n    .unwrap();\n    println!(\"{:.5} +/- {:.5} dB/m\", alpha.value, alpha.std_dev);\n}";
const WARNING_CODE: &str = "use ricemath_outdoor_sound::absorption::attenuation_coefficient_u;\nuse ricemath_outdoor_sound::uncertain::Measured;\n\nfn main() {\n    let m = |value, std_dev| Measured::new(value, std_dev).unwrap();\n    let alpha = attenuation_coefficient_u(\n        m(1000.0_f64, 0.0),\n        m(293.15, 0.0),\n        m(99.0, 2.0),\n        m(101_325.0, 0.0),\n    )\n    .unwrap();\n    println!(\"{:?}\", alpha.warning.map(|w| w.to_string()));\n}";

fn run_plain() -> String {
    let alpha = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap();
    format!("{alpha:.5} dB/m")
}

fn run_uncertain() -> String {
    let m = |value, std_dev| Measured::new(value, std_dev).unwrap();
    let alpha = attenuation_coefficient_u(
        m(1000.0_f64, 0.0),
        m(293.15, 0.5),
        m(50.0, 2.0),
        m(101_325.0, 0.0),
    )
    .unwrap();
    format!("{:.5} +/- {:.5} dB/m", alpha.value, alpha.std_dev)
}

fn run_warning() -> String {
    let m = |value, std_dev| Measured::new(value, std_dev).unwrap();
    let alpha = attenuation_coefficient_u(
        m(1000.0_f64, 0.0),
        m(293.15, 0.0),
        m(99.0, 2.0),
        m(101_325.0, 0.0),
    )
    .unwrap();
    format!("{:?}", alpha.warning.map(|w| w.to_string()))
}

/// A code block of the guide and the function that runs a copy of it.
type Known = (&'static str, fn() -> String);

/// Every rust block of the guide with the text block that directly follows it.
fn guide_blocks() -> Vec<(String, String)> {
    let mut fences: Vec<(String, String)> = Vec::new();
    let mut lines = GUIDE.lines();
    while let Some(line) = lines.next() {
        if let Some(lang) = line.trim_end().strip_prefix("```") {
            let body: Vec<&str> = lines
                .by_ref()
                .take_while(|l| l.trim_end() != "```")
                .collect();
            fences.push((lang.to_string(), body.join("\n")));
        }
    }
    fences
        .windows(2)
        .filter(|p| p[0].0 == "rust" && p[1].0 == "text")
        .map(|p| (p[0].1.clone(), p[1].1.clone()))
        .collect()
}

#[test]
fn each_guide_example_gives_the_printed_result() {
    let blocks = guide_blocks();
    let known: [Known; 3] = [
        (PLAIN_CODE, run_plain),
        (UNCERTAIN_CODE, run_uncertain),
        (WARNING_CODE, run_warning),
    ];
    assert_eq!(
        blocks.len(),
        known.len(),
        "guide examples and tested copies differ"
    );
    for (code, run) in known {
        let hit = blocks
            .iter()
            .find(|(c, _)| c == code)
            .expect("guide lacks an example");
        assert_eq!(run(), hit.1);
    }
}

#[test]
fn the_uncertain_value_has_the_bits_of_the_plain_result() {
    let m = |value, std_dev| Measured::new(value, std_dev).unwrap();
    let u = attenuation_coefficient_u(
        m(1000.0_f64, 0.0),
        m(293.15, 0.5),
        m(50.0, 2.0),
        m(101_325.0, 0.0),
    )
    .unwrap();
    let plain = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap();
    assert_eq!(u.value.to_bits(), plain.to_bits());
}

#[test]
fn the_second_section_says_nothing_changes() {
    let headings: Vec<&str> = GUIDE.lines().filter(|l| l.starts_with("## ")).collect();
    assert_eq!(
        headings.get(1),
        Some(&"## Without uncertainty nothing changes")
    );
}

#[test]
fn the_guide_is_linked_and_the_plain_call_comes_first() {
    assert!(INDEX.contains("numbers-with-an-uncertainty.md"));
    let plain = README.find("## Quick start").expect("quick start");
    let later = README
        .find("## Numbers with an uncertainty")
        .expect("readme section");
    assert!(plain < later);
    assert!(!README[..later].to_lowercase().contains("uncertain"));
    assert!(README[later..].contains("docs/guide/numbers-with-an-uncertainty.md"));
    let g_plain = GUIDE.find("### Rust").expect("rust example");
    assert!(GUIDE[g_plain..].find(PLAIN_CODE) < GUIDE[g_plain..].find(UNCERTAIN_CODE));
}
