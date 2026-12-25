//! Given the COBOL `-U` copybook and the note example, when they are built against the C library,
//! then the copybook is current and the example shows values, notes and errors.
mod tool_present;

use std::path::{Path, PathBuf};
use std::process::Command;

fn root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR")).to_path_buf()
}

#[test]
#[cfg(unix)]
fn copybook_is_current_and_covers_every_function() -> Result<(), String> {
    if !tool_present::tool_present("python3", "--version") {
        return Ok(());
    }
    let status = Command::new("python3")
        .args(["-I", "tools/gen_cobol_uncertain.py", "--check"])
        .current_dir(root())
        .status()
        .map_err(|e| e.to_string())?;
    assert!(status.success(), "run tools/gen_cobol_uncertain.py");
    let header =
        std::fs::read_to_string(root().join("capi/include/ricemath_outdoor_sound_uncertain.h"))
            .map_err(|e| e.to_string())?;
    let copy = std::fs::read_to_string(root().join("cobol/copy/rm-uncertain.cpy"))
        .map_err(|e| e.to_string())?;
    let count = header.matches("_propagate(").count();
    assert_eq!(copy.matches("-u VALUE").count(), count * 2);
    assert_eq!(copy.matches("-f32-u VALUE").count(), count);
    Ok(())
}

#[test]
#[cfg(unix)]
fn note_example_reads_values_notes_and_errors() -> Result<(), String> {
    if !tool_present::tool_present("cobc", "--version") {
        return Ok(());
    }
    let root = root();
    let build = Command::new(env!("CARGO"))
        .args(["build", "--offline", "-p", "ricemath-outdoor-sound-capi"])
        .current_dir(&root)
        .status()
        .map_err(|e| e.to_string())?;
    assert!(build.success());
    let dir = root.join("target/cobol-uncertain-test");
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    let exe = dir.join("notes");
    let include = format!(
        "-include {0}/cobol/include/rm_call.h -include {0}/cobol/include/rm_call_u.h",
        root.display()
    );
    let compiled = Command::new("cobc")
        .args([
            "-x",
            "-free",
            "-fstatic-call",
            "-I",
            "cobol/copy",
            "-A",
            &include,
            "-o",
        ])
        .arg(&exe)
        .arg("cobol/example/notes.cob")
        .arg("target/debug/libricemath_outdoor_sound_capi.a")
        .args(["-lm", "-ldl", "-lpthread"])
        .current_dir(&root)
        .output()
        .map_err(|e| e.to_string())?;
    assert!(
        compiled.status.success(),
        "{}",
        String::from_utf8_lossy(&compiled.stderr)
    );
    let run = Command::new(&exe).output().map_err(|e| e.to_string())?;
    let text = String::from_utf8_lossy(&run.stdout);
    assert!(text.contains("std_dev 1.0037"), "{text}");
    assert!(text.contains("note: none"), "{text}");
    assert!(
        text.contains("exact status +0000000000 std_dev 0.0000"),
        "{text}"
    );
    assert!(text.contains("bad std_dev status +0000000262"), "{text}");
    assert!(
        text.contains("reason the standard deviation is negative"),
        "{text}"
    );
    assert!(text.contains("core status +0000000001"), "{text}");
    assert!(
        text.contains("reason must be in the stated closed range"),
        "{text}"
    );
    assert!(text.contains("near status +0000000000"), "{text}");
    assert!(
        text.contains("note kind 0000000001 input 0000000003"),
        "{text}"
    );
    assert!(text.contains("note: near_limit"), "{text}");
    Ok(())
}
