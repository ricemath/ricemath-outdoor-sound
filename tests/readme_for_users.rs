//! Checks that README.md, the crates.io page of the crate, is written for users of the crate.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound::attenuation_coefficient;

const README: &str = include_str!("../README.md");

/// Text that tells about the work on the repository, not about the library.
const FORBIDDEN: [&str; 9] = [
    "factory-progress",
    "Factory progress",
    "dev-0",
    "Commits main..",
    "owner",
    "Nothing is published",
    "publish = false",
    "path/to/",
    "ready for the",
];

/// The lines of the README example. `readme_example_runs` runs the same code.
const EXAMPLE: [&str; 3] = [
    "use ricemath_outdoor_sound::attenuation_coefficient;",
    "// 1 kHz, 20 degrees C, 50 percent relative humidity, 1 atm.",
    "let alpha = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap(); // 0.00466 dB/m",
];

/// The line index of a heading line that is exactly `heading`.
fn heading_line(heading: &str) -> Option<usize> {
    README.lines().position(|line| line.trim_end() == heading)
}

#[test]
fn first_line_is_the_crate_name() {
    assert_eq!(README.lines().next(), Some("# ricemath-outdoor-sound"));
}

#[test]
fn introduction_comes_before_install() {
    let install = heading_line("## Install").unwrap_or(0);
    let intro: Vec<&str> = README
        .lines()
        .take(install)
        .skip(1)
        .filter(|line| !line.trim().is_empty())
        .collect();
    assert!(
        intro.iter().any(|line| line.contains("calculates")),
        "no introduction before ## Install"
    );
    assert!(
        intro.iter().all(|line| !line.starts_with('#')),
        "a heading before ## Install"
    );
}

#[test]
fn main_headings_are_in_order() {
    let install = heading_line("## Install");
    let example = heading_line("## Example");
    let citations = heading_line("## Citations and licence");
    assert!(install.is_some() && example.is_some() && citations.is_some());
    assert!(install < example && example < citations);
    if let Some(other) = heading_line("## Other languages") {
        assert!(
            example < Some(other),
            "## Other languages comes before ## Example"
        );
    }
}

#[test]
fn install_section_has_cargo_add() {
    let install = README.find("## Install").unwrap_or(usize::MAX);
    let example = README.find("## Example").unwrap_or(0);
    let add = README
        .find("cargo add ricemath-outdoor-sound")
        .unwrap_or(usize::MAX);
    assert!(
        install < add && add < example,
        "cargo add is not in ## Install"
    );
    assert!(README.contains(r#"ricemath-outdoor-sound = "0.1""#));
}

#[test]
fn no_text_about_the_work_on_the_repository() {
    for text in FORBIDDEN {
        assert!(!README.contains(text), "README.md contains {text:?}");
    }
}

#[test]
fn readme_example_is_the_tested_copy() {
    assert_eq!(
        README.matches("```rust").count(),
        1,
        "each README example needs a runnable copy in this file"
    );
    for line in EXAMPLE {
        assert!(README.contains(line), "README example changed: {line:?}");
    }
}

#[test]
fn readme_example_runs() {
    // Runnable copy of the README example.
    let alpha = attenuation_coefficient(1000.0_f64, 293.15, 50.0, 101_325.0).unwrap_or(f64::NAN);
    // The README comment gives 0.00466 dB/m to three significant digits.
    assert!(
        common::within((alpha - 0.004_66).abs(), 0.000_005),
        "alpha = {alpha}"
    );
}
