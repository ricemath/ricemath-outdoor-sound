//! Given a Linux build of the C library, when it is read and linked by full path, then its SONAME is the short name.
#![cfg(all(target_os = "linux", not(target_env = "musl")))]

use std::path::{Path, PathBuf};
use std::process::Command;

const SHORT: &str = "libricemath_outdoor_sound_capi.so";

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn run(program: &str, args: &[&str]) -> Result<String, String> {
    let output = Command::new(program)
        .args(args)
        .output()
        .map_err(|e| format!("cannot start {program}: {e}"))?;
    if !output.status.success() {
        return Err(format!(
            "{program} {args:?} failed: {}",
            String::from_utf8_lossy(&output.stderr)
        ));
    }
    Ok(String::from_utf8_lossy(&output.stdout).into_owned())
}

fn soname(dynamic: &str) -> Option<String> {
    dynamic
        .lines()
        .find(|line| line.contains("(SONAME)"))
        .and_then(|line| line.split_once("Library soname: ["))
        .and_then(|(_, rest)| rest.strip_suffix(']'))
        .map(str::to_owned)
}

fn needed(dynamic: &str) -> Vec<String> {
    dynamic
        .lines()
        .filter(|line| line.contains("(NEEDED)"))
        .filter_map(|line| line.split_once("Shared library: ["))
        .filter_map(|(_, rest)| rest.strip_suffix(']'))
        .map(str::to_owned)
        .collect()
}

#[test]
fn given_linux_build_when_read_then_soname_is_short_name() -> Result<(), String> {
    let root = root();
    run(
        env!("CARGO"),
        &["build", "--offline", "-p", "ricemath-outdoor-sound-capi"],
    )
    .or_else(|_| {
        run(
            "cargo",
            &["build", "--offline", "-p", "ricemath-outdoor-sound-capi"],
        )
    })
    .map(|_| ())?;
    let shared = root.join("target/debug").join(SHORT);
    let shared_text = shared.to_str().ok_or("path is not utf8")?;
    let dynamic = run("readelf", &["-d", shared_text])?;
    assert_eq!(soname(&dynamic).as_deref(), Some(SHORT));
    Ok(())
}

#[test]
fn given_program_linked_by_full_path_when_read_then_needed_has_short_name() -> Result<(), String> {
    if run("cc", &["--version"]).is_err() {
        return Ok(());
    }
    let root = root();
    let stage = root.join("target").join("soname-test");
    std::fs::create_dir_all(&stage).map_err(|e| e.to_string())?;
    let shared = root.join("target/debug").join(SHORT);
    let shared_text = shared.to_str().ok_or("path is not utf8")?;
    let source = root.join("capi/tests/smoke.c");
    let include = root.join("capi/include");
    let program = stage.join("smoke-full-path");
    let program_text = program.to_str().ok_or("path is not utf8")?;
    let include_text = include.to_str().ok_or("path is not utf8")?;
    let source_text = source.to_str().ok_or("path is not utf8")?;
    run(
        "cc",
        &[
            "-std=c99",
            "-I",
            include_text,
            source_text,
            shared_text,
            "-lm",
            "-o",
            program_text,
        ],
    )?;
    let dynamic = run("readelf", &["-d", program_text])?;
    let names = needed(&dynamic);
    assert!(names.iter().any(|name| name == SHORT), "NEEDED: {names:?}");
    assert!(
        names.iter().all(|name| !name.contains('/')),
        "NEEDED has a path: {names:?}"
    );
    Ok(())
}
