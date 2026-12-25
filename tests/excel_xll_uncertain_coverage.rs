//! Coverage of the Excel XLL `_U` worksheet functions (scenarios of the task, in Rust).
//! The header gives the names at run time; `excel-xll/src/udf_u_list.h` gives the forms.
//! The paths are arguments of `check`, so a scenario can use a temporary copy.

mod tool_present;

use std::collections::BTreeSet;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

/// Functions that cannot have a `_U` form: (base name, technical reason). Empty today.
const EXCEPTIONS: &[(&str, &str)] = &[];

fn header_names(dir: &Path) -> BTreeSet<String> {
    let mut names = BTreeSet::new();
    for entry in fs::read_dir(dir).unwrap() {
        let p = entry.unwrap().path();
        if p.extension().is_some_and(|e| e == "h") {
            let text = fs::read_to_string(&p).unwrap();
            for tok in text.split(|c: char| !(c.is_ascii_alphanumeric() || c == '_')) {
                let Some(rest) = tok
                    .strip_prefix("rm_outdoorsound_")
                    .or_else(|| tok.strip_prefix("rm_outdoor_sound_"))
                else {
                    continue;
                };
                let rest = rest.strip_suffix("_f32").unwrap_or(rest);
                for suffix in ["_u", "_propagate"] {
                    if let Some(base) = rest.strip_suffix(suffix) {
                        let base = base.strip_suffix("_f32").unwrap_or(base);
                        names.insert(base.to_string());
                    }
                }
            }
        }
    }
    names
}

fn xll_names(dir: &Path) -> BTreeSet<String> {
    let mut names = BTreeSet::new();
    let src = dir.join("src");
    for entry in fs::read_dir(&src).unwrap() {
        let p = entry.unwrap().path();
        if p.extension().is_some_and(|e| e == "h") {
            for line in fs::read_to_string(&p).unwrap().lines() {
                if let Some(args) = line.strip_prefix("UDF_U(") {
                    if let Some(name) = args.split(',').nth(1) {
                        names.insert(name.trim().to_string());
                    }
                }
            }
        }
    }
    names
}

/// Return one message per problem; empty when the coverage is complete.
fn check(header_dir: &Path, xll_dir: &Path, exceptions: &[(&str, &str)]) -> Vec<String> {
    let header = header_names(header_dir);
    let xll = xll_names(xll_dir);
    let mut out = Vec::new();
    for (name, reason) in exceptions {
        let r = reason.trim();
        if r.is_empty() || r.eq_ignore_ascii_case("not written yet") {
            out.push(format!("exception {name}: bad reason"));
        }
        if !header.contains(*name) {
            out.push(format!("exception {name}: not in the header"));
        }
        if xll.contains(*name) {
            out.push(format!("exception {name}: has a form in excel-xll"));
        }
    }
    for name in &header {
        if !xll.contains(name) && !exceptions.iter().any(|(n, _)| n == name) {
            out.push(format!("missing _U form: {name}"));
        }
    }
    out
}

fn temp_dir(tag: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("xll_cov_{}_{}", tag, std::process::id()));
    let _ = fs::remove_dir_all(&d);
    fs::create_dir_all(&d).unwrap();
    d
}

fn repo() -> (PathBuf, PathBuf) {
    (PathBuf::from("capi/include"), PathBuf::from("excel-xll"))
}

/// Scenario: Every uncertainty form is covered.
#[test]
fn every_uncertainty_form_is_covered() {
    let (h, x) = repo();
    assert!(header_names(&h).len() >= 23);
    assert_eq!(check(&h, &x, EXCEPTIONS), Vec::<String>::new());
    for (name, reason) in EXCEPTIONS {
        assert!(!reason.trim().is_empty(), "{name}");
    }
}

/// Scenario: A removed form fails the check (a temporary copy; the repo is not changed).
#[test]
fn removed_form_fails_the_check() {
    let (h, x) = repo();
    let d = temp_dir("rm");
    fs::create_dir_all(d.join("src")).unwrap();
    let list = fs::read_to_string(x.join("src/udf_u_list.h")).unwrap();
    let kept: Vec<&str> = list
        .lines()
        .filter(|l| !l.starts_with("UDF_U(") || !l.contains(", ray_height,"))
        .collect();
    assert!(kept.len() < list.lines().count());
    fs::write(d.join("src/udf_u_list.h"), kept.join("\n")).unwrap();
    let msgs = check(&h, &d, EXCEPTIONS);
    assert_eq!(msgs, vec!["missing _U form: ray_height".to_string()]);
    let _ = fs::remove_dir_all(&d);
}

/// Scenario: The f32 form counts with its f64 form.
#[test]
fn f32_form_counts_with_f64_form() {
    let d = temp_dir("f32");
    fs::write(
        d.join("x.h"),
        "int rm_outdoorsound_alpha_propagate(const double *v);\n\
         int rm_outdoorsound_alpha_propagate_f32(const float *v);\n\
         int rm_outdoor_sound_alpha_u(double a);\n\
         int rm_outdoor_sound_alpha_f32_u(float a);\n\
         int rm_outdoor_sound_beta_f32_u(float a);\n",
    )
    .unwrap();
    let names: Vec<String> = header_names(&d).into_iter().collect();
    assert_eq!(names, vec!["alpha".to_string(), "beta".to_string()]);
    let _ = fs::remove_dir_all(&d);
}

/// Scenario: A bad exception entry fails the check.
#[test]
fn bad_exception_entry_fails_the_check() {
    let (h, x) = repo();
    for (name, reason) in [
        ("ray_height", ""),
        ("ray_height", "Not written yet"),
        ("no_such_function", "needs an array"),
    ] {
        let msgs = check(&h, &x, &[(name, reason)]);
        assert!(msgs.iter().any(|m| m.contains(name)), "{name}: {msgs:?}");
    }
    // A function with a form in excel-xll, listed with a good reason, still fails.
    let msgs = check(&h, &x, &[("ray_height", "technical reason")]);
    assert!(msgs.iter().any(|m| m.contains("ray_height")));
}

/// Scenario: The gate runs the coverage test (cargo test of the workspace runs every file of tests/).
#[test]
fn gate_runs_cargo_test_for_the_workspace() {
    let gate = fs::read_to_string("tools/gate.sh").unwrap();
    assert!(gate.contains("cargo test --offline --locked $J --workspace"));
    assert!(gate.contains("set -e"));
}

/// Scenario: The user page shows the uncertain functions.
#[test]
fn user_page_shows_the_uncertain_functions() {
    let (_, x) = repo();
    let page = fs::read_to_string("docs/excel-xll.md").unwrap();
    for name in xll_names(&x) {
        let excel = format!("OUTDOORSOUND.{}_U", name.to_uppercase());
        assert!(page.contains(&excel), "{excel}");
    }
    assert!(page.contains("=OUTDOORSOUND.POINT_SOURCE_LEVEL(100, 1, 10)"));
    assert!(page.contains("=OUTDOORSOUND.POINT_SOURCE_LEVEL_U(100, 1, 10, 1, 0, 0.5)"));
}

/// Scenario: Generated files are current.
#[test]
#[cfg(unix)]
fn generated_files_are_current() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let out = Command::new("python3")
        .args(["-I", "tools/gen_xll_uncertain.py", "--check"])
        .output()
        .unwrap();
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
}
