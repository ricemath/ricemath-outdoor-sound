//! Builds the C library and runs the generated C99 examples and boundary edge tests.
mod tool_present;

use std::path::{Path, PathBuf};
use std::process::Command;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

#[cfg(all(unix, not(target_env = "musl")))]
fn run(program: &str, args: &[&str], dir: &Path) -> Result<(), String> {
    let status = Command::new(program)
        .args(args)
        .current_dir(dir)
        .status()
        .map_err(|e| format!("cannot start {program}: {e}"))?;
    if status.success() {
        Ok(())
    } else {
        Err(format!("{program} {args:?} failed"))
    }
}

#[test]
#[cfg(all(unix, not(target_env = "musl")))]
fn number_forms_examples_and_edges() -> Result<(), String> {
    if !tool_present::tool_present("cc", "--version") {
        return Ok(());
    }
    let root = root();
    run(
        env!("CARGO"),
        &[
            "build",
            "--offline",
            "--locked",
            "-j",
            "2",
            "-p",
            "ricemath-outdoor-sound-capi",
        ],
        &root,
    )?;
    let lib = root.join("target/debug/libricemath_outdoor_sound_capi.a");
    let dir = root.join("target").join("capi-number_forms-test");
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let exe = dir.join("number_forms");
    run(
        "cc",
        &[
            "-std=c99",
            "-Wall",
            "-Wextra",
            "-Werror",
            "-pedantic",
            "-I",
            "capi/include",
            "capi/tests/number_forms.c",
            lib.to_str().expect("utf8"),
            "-ldl",
            "-lpthread",
            "-lm",
            "-o",
            exe.to_str().expect("utf8"),
        ],
        &root,
    )?;
    run(exe.to_str().expect("utf8"), &[], &root)
}
