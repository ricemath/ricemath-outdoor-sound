//! Builds the C library and runs the C99 tests of the `_propagate` exports and the C99 and C++11
//! layout checks of the two headers.
use std::path::{Path, PathBuf};
use std::process::Command;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).join("..")
}

fn run(program: &str, args: &[&str], dir: &Path) {
    let status = Command::new(program)
        .args(args)
        .current_dir(dir)
        .status()
        .unwrap_or_else(|e| panic!("cannot start {program}: {e}"));
    assert!(status.success(), "{program} {args:?} failed");
}

fn out_dir() -> PathBuf {
    let dir = root().join("target").join("capi-uncertain-test");
    std::fs::create_dir_all(&dir).expect("create the output folder");
    dir
}

#[test]
fn propagate_exports_match_the_references() {
    let root = root();
    run(
        env!("CARGO"),
        &["build", "--offline", "-p", "ricemath-outdoor-sound-capi"],
        &root,
    );
    let lib = root.join("target/debug/libricemath_outdoor_sound_capi.a");
    let exe = out_dir().join("uncertain_propagate");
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
            "capi/tests/uncertain_propagate.c",
            lib.to_str().expect("utf8"),
            "-ldl",
            "-lpthread",
            "-lm",
            "-o",
            exe.to_str().expect("utf8"),
        ],
        &root,
    );
    run(exe.to_str().expect("utf8"), &[], &root);
}

#[test]
fn shared_types_compile_in_c99_and_cpp11_in_either_order() {
    let root = root();
    let exe = out_dir().join("uncertain_layout");
    let exe = exe.to_str().expect("utf8");
    for order in ["-DORDER_FIRST_PLAIN", "-DORDER_SECOND_FIRST"] {
        for (program, lang) in [("cc", "-std=c99"), ("c++", "-std=c++11")] {
            let mut args = vec![lang, "-Wall", "-Wextra", "-Werror", "-pedantic", order];
            if program == "c++" {
                args.extend(["-x", "c++"]);
            }
            args.extend([
                "-I",
                "capi/include",
                "capi/tests/uncertain_layout.c",
                "-o",
                exe,
            ]);
            run(program, &args, &root);
        }
    }
}
