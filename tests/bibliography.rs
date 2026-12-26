//! Runs the self test of tools/bibliography.py and the check on this repository.
//! Given the register, when the check runs, then it passes; given bad samples, each failure is named.

use std::path::Path;
use std::process::Command;

fn python(args: &[&str]) -> std::process::Output {
    Command::new("python3")
        .arg("-I")
        .args(args)
        .current_dir(Path::new(env!("CARGO_MANIFEST_DIR")))
        .output()
        .expect("python3 runs")
}

#[test]
fn each_failure_of_the_check_is_proved_on_a_small_sample() {
    let out = python(&["tests/bibliography/self_test.py"]);
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
}

#[test]
fn the_register_of_this_repository_passes_the_check() {
    let out = python(&["tools/bibliography.py", "--check"]);
    assert!(
        out.status.success(),
        "{}",
        String::from_utf8_lossy(&out.stderr)
    );
}
