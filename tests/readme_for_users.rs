//! Checks that README.md, the crates.io page of the crate, is written for users of the crate.

const README: &str = include_str!("../README.md");

/// Text that tells about the work on the repository, not about the library.
/// The sound functions of the crate root. Each one needs a README section.
const FUNCTIONS: [&str; 25] = [
    "saturation_pressure_ratio",
    "molar_concentration_water_vapour",
    "relaxation_frequency_oxygen",
    "relaxation_frequency_nitrogen",
    "attenuation_coefficient",
    "point_source_level",
    "divergence_between",
    "line_source_level",
    "finite_line_source_level",
    "delany_bazley_impedance",
    "plane_wave_reflection_coefficient",
    "path_length_difference",
    "specular_cos_angle",
    "two_ray_excess_attenuation",
    "barrier_path_difference",
    "fresnel_number",
    "barrier_attenuation",
    "kurze_anderson_attenuation",
    "ray_radius_of_curvature",
    "ray_height",
    "shadow_zone_distance",
    "receiver_level",
    "meteorological_correction",
    "a_weighted_level",
    "ground_attenuation_alternative",
];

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
fn languages_line_and_description_come_before_install() {
    let install = heading_line("## Install").unwrap_or(0);
    let languages = README
        .lines()
        .position(|line| line.starts_with("**Languages:**"))
        .unwrap_or(usize::MAX);
    assert!(languages < install, "no Languages line before ## Install");
}

#[test]
fn main_headings_are_in_order() {
    let order = [
        "## Install",
        "## Quick start",
        "## Functions",
        "## Errors",
        "## Number types",
        "## Accuracy",
        "## Sources",
        "## Release notes",
        "## Help",
    ];
    let lines: Vec<Option<usize>> = order.iter().map(|h| heading_line(h)).collect();
    assert!(
        lines.iter().all(Option::is_some),
        "a main heading is missing"
    );
    assert!(
        lines.windows(2).all(|w| w[0] < w[1]),
        "main headings are out of order"
    );
    assert!(heading_line("## Other languages").is_none());
}

#[test]
fn install_section_has_cargo_add() {
    let install = README.find("## Install").unwrap_or(usize::MAX);
    let quick = README.find("## Quick start").unwrap_or(0);
    let add = README
        .find("cargo add ricemath-outdoor-sound")
        .unwrap_or(usize::MAX);
    assert!(
        install < add && add < quick,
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
fn each_function_has_a_section_with_all_parts() {
    for name in FUNCTIONS {
        let heading = format!("### `{name}`\n");
        let start = README
            .find(&heading)
            .unwrap_or_else(|| panic!("no section for {name}"));
        let rest = &README[start + heading.len()..];
        let body = rest.split("\n### `").next().unwrap_or(rest);
        for label in [
            "In plain words:",
            "Call:",
            "Inputs:",
            "Result:",
            "Errors:",
            "Example:",
            "Method:",
        ] {
            assert!(
                body.contains(&format!("**{label}**")),
                "{name} lacks {label}"
            );
        }
    }
}

#[test]
fn release_notes_have_dates() {
    assert!(README.contains("Rust 0.1.2 \u{2014} 2026-12-14"));
    assert!(README.contains("Rust 0.1.1 \u{2014} 2026-12-08"));
    assert!(README.contains("Rust 0.1.0 \u{2014} 2026-12-08"));
    assert!(!README.contains("not yet published"));
}

#[test]
fn footer_has_home_page_copyright_and_licence() {
    assert!(README.contains("justanyone.com"));
    assert!(README.contains("Copyright (c) 2026"));
    assert!(README.contains("MIT licence"));
}
