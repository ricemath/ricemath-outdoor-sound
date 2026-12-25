//! Given a staged release directory with both headers, plain and measured callers compile and link.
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
fn staged_archive_supports_plain_and_measured_callers() -> Result<(), String> {
    if !tool_present::tool_present("cc", "--version") {
        return Ok(());
    }
    let root = root();
    run(
        env!("CARGO"),
        &["build", "--offline", "-p", "ricemath-outdoor-sound-capi"],
        &root,
    )?;
    let stage = root.join("target").join("capi-release-test");
    let include = stage.join("include");
    let lib = stage.join("lib");
    std::fs::create_dir_all(&include).map_err(|e| e.to_string())?;
    std::fs::create_dir_all(&lib).map_err(|e| e.to_string())?;
    for name in [
        "ricemath_outdoorsound.h",
        "ricemath_outdoor_sound_uncertain.h",
    ] {
        std::fs::copy(root.join("capi/include").join(name), include.join(name))
            .map_err(|e| e.to_string())?;
    }
    let archive = lib.join("libricemath_outdoor_sound_capi.a");
    std::fs::copy(
        root.join("target/debug/libricemath_outdoor_sound_capi.a"),
        &archive,
    )
    .map_err(|e| e.to_string())?;
    let workflow = std::fs::read_to_string(root.join(".github/workflows/c-release.yml"))
        .map_err(|e| e.to_string())?;
    assert!(workflow.contains("capi/include/\"$LIB_HEADER_UNCERTAIN\""));
    let inc = include.to_str().expect("utf8");
    let lib_path = archive.to_str().expect("utf8");
    for (source, output) in [
        ("capi/tests/smoke.c", "plain"),
        ("capi/examples/measured.c", "measured"),
    ] {
        let exe = stage.join(output);
        let exe = exe.to_str().expect("utf8");
        run(
            "cc",
            &[
                "-std=c99",
                "-Wall",
                "-Wextra",
                "-Werror",
                "-pedantic",
                "-I",
                inc,
                source,
                lib_path,
                "-ldl",
                "-lpthread",
                "-lm",
                "-o",
                exe,
            ],
            &root,
        )?;
    }
    run(stage.join("measured").to_str().expect("utf8"), &[], &root)
}
