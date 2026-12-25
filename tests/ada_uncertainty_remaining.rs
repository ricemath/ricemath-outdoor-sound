//! Scenario: no Ada uncertainty form is missing without a reason.
//! Given `capi/include/` and `ada/` of this repository, When the inventory tool runs, Then it
//! prints no name (every function with a `_u` or `_propagate` form in C has a Measured overload
//! in Ada).

#![cfg(unix)]

mod tool_present;

use std::process::Command;

#[test]
fn no_form_is_missing_without_a_reason() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let out = Command::new("python3")
        .args([
            "-I",
            "tools/ada_uncertainty_coverage.py",
            "capi/include",
            "ada",
        ])
        .output()
        .expect("python3 runs the inventory tool");
    assert!(out.status.success());
    let text = String::from_utf8_lossy(&out.stdout);
    assert_eq!(text.trim(), "", "missing Ada forms: {text}");
}
