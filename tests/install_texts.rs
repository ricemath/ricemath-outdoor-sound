//! Checks that the install text of each user page stays true after a release: no page says that a
//! package is absent from a registry, and each page gives the install command before the build steps.

use std::path::Path;

/// The user pages that name a registry package, with the install command that must come first.
const PAGES: [(&str, &str); 6] = [
    ("README.md", "cpanm Math::RiceMath::OutdoorSound@0.1.2"),
    ("docs/perl.md", "cpanm Math::RiceMath::OutdoorSound@0.1.2"),
    ("perl/README.md", "cpanm Math::RiceMath::OutdoorSound@0.1.2"),
    (
        "docs/excel.md",
        "npm install ricemath-outdoor-sound-excel@0.1.0",
    ),
    (
        "java/README.md",
        "<artifactId>ricemath-outdoor-sound</artifactId>",
    ),
    (
        "kotlin/README.md",
        "implementation(\"com.ricemath:ricemath-outdoor-sound:0.1.2\")",
    ),
];

/// The sentence that must follow the install command and come before the build steps.
const FALLBACK: &str = "If the registry does not have this version, build it from the source";

/// Words that say a package is absent from a registry (matched without case).
const ABSENT: [&str; 12] = [
    "not on nuget",
    "not yet on nuget",
    "not in nuget",
    "not on maven central",
    "not yet on maven central",
    "not on npm",
    "not yet on npm",
    "not on cpan",
    "not yet on cpan",
    "not on pypi",
    "not yet on pypi",
    "not on crates.io",
];

fn page_text(path: &str) -> Option<String> {
    let full = Path::new(env!("CARGO_MANIFEST_DIR")).join(path);
    std::fs::read_to_string(full).ok()
}

#[test]
fn no_user_page_says_a_package_is_absent_from_a_registry() {
    let mut checked = 0;
    for (path, _) in PAGES {
        let Some(text) = page_text(path) else {
            eprintln!("install texts: {path} absent, skipped");
            continue;
        };
        checked += 1;
        let lower = text.to_lowercase();
        for word in ABSENT {
            assert!(
                !lower.contains(word),
                "{path} says the package is absent: {word}"
            );
        }
    }
    eprintln!("install texts: {checked} pages checked");
}

#[test]
fn each_page_gives_the_install_command_before_the_build_steps() {
    for (path, command) in PAGES {
        let Some(text) = page_text(path) else {
            eprintln!("install texts: {path} absent, skipped");
            continue;
        };
        let Some(install) = text.find(command) else {
            panic!("{path} has no install command: {command}");
        };
        let Some(fallback) = text.find(FALLBACK) else {
            panic!("{path} has no fallback sentence: {FALLBACK}");
        };
        assert!(
            install < fallback,
            "{path}: the install command must come before the build steps"
        );
    }
}

#[test]
fn a_registry_absence_sentence_is_detected() {
    let sample = "The package is not on NuGet yet";
    assert!(
        ABSENT
            .iter()
            .any(|word| sample.to_lowercase().contains(word))
    );
}
