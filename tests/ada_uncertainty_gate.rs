//! Coverage test of the gate for the Ada uncertainty forms, and the checks of the user page.
//!
//! Scenario "Each C uncertainty form has an Ada form": Given the C header and `ada/`, When the
//! inventory tool runs, Then each function with a `_u` or `_propagate` form has a `Measured`
//! overload or is in the reasoned list `REASONED` below.
//! Scenario "A removed form fails the check": Given a temporary copy of `ada/` without one
//! Measured overload, When the check runs on the copy, Then it fails and names the function.
//! Scenario "A bad exception entry fails the check": Given a list entry with an empty reason, the
//! reason "Not written yet", a function that has an Ada form or a name not in the C header, When
//! the check runs, Then it fails and names the entry.
//! Scenario "The user page shows the functions and working examples": Given docs/ada.md, When the
//! test reads it, Then each function is on the page and the example program of the page, with
//! one plain call and one call with an uncertainty, builds and prints the output of the page.

mod tool_present;

use std::fs;
use std::path::PathBuf;
use std::process::Command;

/// Functions that cannot have an Ada form, each with its reason (docs/uncertainty-scope.md).
/// Empty: `receiver_level` and `a_weighted_level` take arrays and have no uncertainty form in C,
/// so they are not in the header inventory; every function of the inventory has an Ada form.
#[cfg(unix)]
const REASONED: &[(&str, &str)] = &[];

#[cfg(unix)]
fn tool(extra: &[&str]) -> Vec<String> {
    let out = Command::new("python3")
        .arg("-I")
        .arg("tools/ada_uncertainty_coverage.py")
        .args(extra)
        .output()
        .expect("python3 runs the inventory tool");
    assert!(out.status.success(), "the inventory tool failed");
    String::from_utf8_lossy(&out.stdout)
        .lines()
        .map(str::to_owned)
        .collect()
}

/// The check of the gate. `missing` is the tool output, `all` the names in the C header.
#[cfg(unix)]
fn verdict(missing: &[String], all: &[String], list: &[(&str, &str)]) -> Result<(), String> {
    let mut errors = Vec::new();
    for (name, reason) in list {
        let r = reason.trim().to_lowercase();
        if r.is_empty() || r.trim_end_matches('.') == "not written yet" {
            errors.push(format!(
                "{name}: the reason is empty or \"Not written yet\""
            ));
        }
        if !all.iter().any(|n| n == name) {
            errors.push(format!("{name}: not in the C header"));
        } else if !missing.iter().any(|n| n == name) {
            errors.push(format!("{name}: has an Ada form, remove it from the list"));
        }
    }
    for name in missing {
        if !list.iter().any(|(n, _)| n == name) {
            errors.push(format!("{name}: no Ada form and not in the reasoned list"));
        }
    }
    if errors.is_empty() {
        Ok(())
    } else {
        Err(errors.join("\n"))
    }
}

fn temp_dir(name: &str) -> PathBuf {
    let dir = std::env::temp_dir().join(format!("{name}-{}", std::process::id()));
    let _ = fs::remove_dir_all(&dir);
    fs::create_dir_all(&dir).unwrap();
    dir
}

#[test]
#[cfg(unix)]
fn each_c_uncertainty_form_has_an_ada_form() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let missing = tool(&["capi/include", "ada"]);
    let all = tool(&["--all", "capi/include", "ada"]);
    assert!(all.len() >= 23, "the inventory is too short: {all:?}");
    verdict(&missing, &all, REASONED).unwrap_or_else(|e| panic!("{e}"));
    for (name, reason) in REASONED {
        assert!(!reason.trim().is_empty(), "{name} has no reason");
    }
}

#[test]
#[cfg(unix)]
fn a_removed_form_fails_the_check() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let dir = temp_dir("ada-removed-form");
    let copy = dir.join("ada");
    fs::create_dir_all(&copy).unwrap();
    for entry in fs::read_dir("ada/src").unwrap() {
        let path = entry.unwrap().path();
        let mut text = fs::read_to_string(&path).unwrap();
        if path.extension().is_some_and(|e| e == "ads") {
            // Remove the Measured overloads of Fresnel_Number: the argument type changes name.
            let mut from = 0;
            while let Some(i) = text[from..].find("function Fresnel_Number") {
                let start = from + i;
                let end = start + text[start..].find(';').unwrap();
                let block = text[start..end].replace("Measured", "Gone");
                text.replace_range(start..end, &block);
                from = start + block.len();
            }
        }
        fs::write(copy.join(path.file_name().unwrap()), text).unwrap();
    }
    let missing = tool(&["capi/include", copy.to_str().unwrap()]);
    let all = tool(&["--all", "capi/include", copy.to_str().unwrap()]);
    let _ = fs::remove_dir_all(&dir);
    let err = verdict(&missing, &all, REASONED).expect_err("a removed form must fail");
    assert!(err.contains("fresnel_number"), "message: {err}");
}

#[test]
#[cfg(unix)]
fn a_bad_exception_entry_fails_the_check() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let all = tool(&["--all", "capi/include", "ada"]);
    let first = all[0].as_str();
    let cases: [(&[(&str, &str)], &str); 4] = [
        (&[("fresnel_number", "")], "fresnel_number"),
        (&[("fresnel_number", "Not written yet")], "fresnel_number"),
        (&[(first, "Takes arrays.")], first),
        (&[("no_such_function", "Takes arrays.")], "no_such_function"),
    ];
    for (list, name) in cases {
        let err = verdict(&[], &all, list).expect_err("a bad entry must fail");
        assert!(err.contains(name), "message: {err}");
    }
}

/// The CamelCase Ada names that a C base name can have.
#[cfg(unix)]
fn ada_candidates(name: &str) -> Vec<String> {
    let camel = |s: &str| {
        s.split('_')
            .map(|w| w[..1].to_uppercase() + &w[1..])
            .collect::<Vec<_>>()
            .join("_")
    };
    let mut v = vec![camel(name)];
    if let Some(rest) = name.strip_prefix("barrier_") {
        v.push(camel(rest));
    }
    v
}

fn page() -> String {
    fs::read_to_string("docs/ada.md").unwrap()
}

#[test]
#[cfg(unix)]
fn the_user_page_shows_the_functions() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let text = page();
    let start = text.find("## Uncertain numbers").expect("section");
    let end = start + text[start..].find("## Functions").unwrap();
    let section = &text[start..end];
    for name in tool(&["--all", "capi/include", "ada"]) {
        let found = ada_candidates(&name)
            .iter()
            .any(|c| section.contains(&format!("`{c}`")) || section.contains(&format!(".{c}`")));
        assert!(found, "docs/ada.md does not name {name}");
    }
}

#[test]
fn the_page_example_equals_the_program_and_runs() {
    let text = page();
    let code = fs::read_to_string("ada/examples/example.adb").unwrap();
    assert!(
        text.contains(&code),
        "the example code of the page differs from the program"
    );
    assert!(code.contains("Std_Dev") && code.contains("Point_Source_Level (100.0, 2.0, 50.0)"));
    let marker = "<!-- expected output of ada/examples/example_main.adb -->\n\n```text\n";
    let from = text.find(marker).expect("expected output") + marker.len();
    let expected = &text[from..from + text[from..].find("```").unwrap()];
    if !tool_present::tool_present("gprbuild", "--version") {
        eprintln!("gprbuild is missing: the example is not built here");
        return;
    }
    let root = temp_dir("ada-doc-example");
    let status = Command::new("gprbuild")
        .args(["-q", "-p", "-P", "ada/tests.gpr", "example_main.adb"])
        .env("ADA_BUILD_ROOT", &root)
        .status()
        .expect("gprbuild runs");
    assert!(status.success());
    let out = Command::new(root.join("bin/example_main"))
        .output()
        .unwrap();
    let _ = fs::remove_dir_all(&root);
    assert!(out.status.success());
    assert_eq!(
        String::from_utf8_lossy(&out.stdout).trim_end(),
        expected.trim_end()
    );
}
