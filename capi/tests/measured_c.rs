//! Builds the C library and runs the C99 test of the measured `_u` and `_f32_u` exports.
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
fn measured_exports_match_plain_propagate_and_reference() -> Result<(), String> {
    if !tool_present::tool_present("cc", "--version") {
        return Ok(());
    }
    let root = root();
    run(
        env!("CARGO"),
        &["build", "--offline", "-p", "ricemath-outdoor-sound-capi"],
        &root,
    )?;
    let lib = root.join("target/debug/libricemath_outdoor_sound_capi.a");
    let dir = root.join("target").join("capi-measured-test");
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let exe = dir.join("measured");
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
            "capi/tests/measured.c",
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
