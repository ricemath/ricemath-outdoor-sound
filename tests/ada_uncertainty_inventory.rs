//! Scenario: the Ada uncertainty inventory tool lists each missing base name once.
//! Given a temporary C header with plain, `_u`, `_propagate` and `_f32` forms and an ada directory
//! with one of them, When the tool runs, Then it prints only the missing base names, sorted.

#![cfg(unix)]

mod tool_present;

use std::fs;
use std::path::PathBuf;
use std::process::Command;

fn temp_dir(tag: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("ada_inv_{}_{}", tag, std::process::id()));
    let _ = fs::remove_dir_all(&d);
    fs::create_dir_all(&d).unwrap();
    d
}

#[test]
fn missing_forms_are_listed_once() {
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let root = temp_dir("a");
    let inc = root.join("include");
    let ada = root.join("ada/src");
    fs::create_dir_all(&inc).unwrap();
    fs::create_dir_all(&ada).unwrap();
    fs::write(
        inc.join("x.h"),
        "double rm_outdoor_sound_beta_gain(double a);\n\
         int rm_outdoor_sound_beta_gain_u(double a);\n\
         int rm_outdoorsound_beta_gain_propagate(const double *a);\n\
         int rm_outdoor_sound_beta_gain_f32_u(float a);\n\
         int rm_outdoorsound_beta_gain_propagate_f32(const float *a);\n\
         int rm_outdoor_sound_alpha_term_u(double a);\n\
         int rm_outdoor_sound_done_one_f32_u(float a);\n\
         int rm_outdoor_sound_done_one_u(double a);\n",
    )
    .unwrap();
    fs::write(
        ada.join("p.ads"),
        "package P is\n   function Done_One (A : U.Measured) return U.Measured_Result;\n   function Beta_Gain (A : Real) return Real;\nend P;\n",
    )
    .unwrap();
    let out = Command::new("python3")
        .args(["-I", "tools/ada_uncertainty_coverage.py"])
        .arg(&inc)
        .arg(root.join("ada"))
        .output()
        .unwrap();
    assert!(out.status.success());
    assert_eq!(
        String::from_utf8(out.stdout).unwrap(),
        "alpha_term\nbeta_gain\n"
    );
    let _ = fs::remove_dir_all(&root);
}
