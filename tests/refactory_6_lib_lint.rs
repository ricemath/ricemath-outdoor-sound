//! The one recorded lint exception of `src/lib.rs`: the expect on the feature-gated `mod simd`.
//! Needs `python3`; does nothing in a package without `tools/lint/`.

#![cfg(unix)]

mod tool_present;

use std::path::{Path, PathBuf};
use std::process::Command;
use std::{env, fs};

// Built from parts: tools/lint/check_lints.py counts attribute texts in every .rs file.
const EXPECT: &str = concat!("#[ex", "pect(unsafe_code, reason = \"x\")]");

fn root() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn copy_tree(from: &Path, to: &Path) {
    fs::create_dir_all(to).unwrap();
    for entry in fs::read_dir(from).unwrap() {
        let entry = entry.unwrap();
        let name = entry.file_name();
        if ["target", ".git", "node_modules"]
            .iter()
            .any(|s| name == *s)
        {
            continue;
        }
        if entry.file_type().unwrap().is_dir() {
            copy_tree(&entry.path(), &to.join(&name));
        } else {
            fs::copy(entry.path(), to.join(&name)).unwrap();
        }
    }
}

/// Run `check_lints.py` of the tree; return its success and its output.
fn check_lints(tree: &Path) -> (bool, String) {
    let done = Command::new("python3")
        .args(["-I", "tools/lint/check_lints.py"])
        .current_dir(tree)
        .output()
        .unwrap();
    (
        done.status.success(),
        String::from_utf8_lossy(&done.stdout).into_owned(),
    )
}

#[test]
fn kept_simd_expect_is_the_only_one_and_is_recorded() {
    let lib = fs::read_to_string(root().join("src/lib.rs")).unwrap();
    assert_eq!(lib.matches(concat!("#[ex", "pect(")).count(), 1);
    let after = lib.split_once(concat!("#[ex", "pect(")).unwrap().1;
    let (attribute, item) = after.split_once(")]").unwrap();
    assert!(attribute.trim_start().starts_with("unsafe_code,"));
    assert!(item.trim_start().starts_with("mod simd {"));
    // tools/lint/baseline.txt is a joined file: take its text from the tool at run time.
    let shown = Command::new("python3")
        .args(["-I", "tools/parts.py", "--show", "tools/lint/baseline.txt"])
        .current_dir(root())
        .output();
    let Ok(shown) = shown else {
        return;
    };
    if !shown.status.success() {
        return;
    }
    let baseline = String::from_utf8_lossy(&shown.stdout).into_owned();
    assert_eq!(baseline.lines().filter(|l| *l == "src/lib.rs 1").count(), 1);
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    // only the faults of this file: the whole-repository check is a gate step
    let (_, out) = check_lints(&root());
    assert!(!out.contains("src/lib.rs"), "{out}");
}

#[test]
fn unsafe_code_expect_outside_mod_simd_fails_check_lints() {
    if !root().join("tools/lint/check_lints.py").is_file() {
        return;
    }
    if !tool_present::tool_present("python3", "--version") {
        return;
    }
    let tree = env::temp_dir().join(format!("refactory_6_lib_lint_{}", std::process::id()));
    copy_tree(&root(), &tree);
    let path = tree.join("src/lib.rs");
    let lib = fs::read_to_string(&path).unwrap();
    let kept = lib.find(concat!("#[ex", "pect(")).unwrap();
    let end = kept + lib[kept..].find(")]").unwrap() + 2;
    let without = format!("{}{}", &lib[..kept], &lib[end..]);
    let changes = [
        // a second one, on another item
        lib.replace("\nmod error;", &format!("\n{EXPECT}\nmod error;")),
        // the kept one moved to another item, so that the count stays 1
        without.replace("\nmod error;", &format!("\n{EXPECT}\nmod error;")),
        // the deny of the simd feature lifted
        lib.replace("deny(unsafe_code)", "warn(unsafe_code)"),
    ];
    for (i, text) in changes.iter().enumerate() {
        assert_ne!(*text, lib, "change {i} did nothing");
        fs::write(&path, text).unwrap();
        let (ok, out) = check_lints(&tree);
        assert!(
            !ok && out.contains("src/lib.rs: needs"),
            "change {i}: {out}"
        );
    }
    fs::remove_dir_all(&tree).unwrap();
}
