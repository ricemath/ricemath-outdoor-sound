//! Reads the release workflows: each `$LIB_` name is defined, each tool is
//! installed before use, and each Java job has the setup-java step.
use std::collections::BTreeSet;
use std::path::PathBuf;

fn workflows_dir() -> Option<PathBuf> {
    let dir = PathBuf::from(std::env::var_os("CARGO_MANIFEST_DIR")?).join(".github/workflows");
    if dir.is_dir() {
        Some(dir)
    } else {
        println!("no .github/workflows folder here; skipped");
        None
    }
}

fn files(dir: &PathBuf) -> Vec<(String, String)> {
    let mut out = Vec::new();
    for entry in std::fs::read_dir(dir).expect("read workflows") {
        let path = entry.expect("entry").path();
        if path.extension().is_some_and(|e| e == "yml") {
            let name = path.file_name().unwrap().to_string_lossy().into_owned();
            out.push((name, std::fs::read_to_string(&path).expect("read workflow")));
        }
    }
    out.sort();
    out
}

/// Split a workflow into (job name, text) at lines with two spaces of indent.
fn jobs(text: &str) -> Vec<(String, String)> {
    let mut out: Vec<(String, String)> = Vec::new();
    let mut in_jobs = false;
    for line in text.lines() {
        if line.starts_with("jobs:") {
            in_jobs = true;
        } else if in_jobs {
            let is_key = line.starts_with("  ")
                && !line.starts_with("   ")
                && line.trim_end().ends_with(':');
            if is_key {
                out.push((line.trim().trim_end_matches(':').to_string(), String::new()));
            } else if let Some(last) = out.last_mut() {
                last.1.push_str(line);
                last.1.push('\n');
            }
        }
    }
    out
}

fn lib_names(text: &str) -> BTreeSet<String> {
    let mut set = BTreeSet::new();
    let bytes: Vec<char> = text.chars().collect();
    let mut i = 0;
    while i + 4 < bytes.len() {
        let word_start = i == 0 || !(bytes[i - 1].is_ascii_alphanumeric() || bytes[i - 1] == '_');
        if word_start && bytes[i..i + 4].iter().collect::<String>() == "LIB_" {
            let mut j = i;
            while j < bytes.len()
                && (bytes[j].is_ascii_uppercase() || bytes[j].is_ascii_digit() || bytes[j] == '_')
            {
                j += 1;
            }
            set.insert(bytes[i..j].iter().collect());
            i = j;
        } else {
            i += 1;
        }
    }
    set
}

fn defined(text: &str, name: &str) -> bool {
    text.lines()
        .any(|l| l.trim_start().starts_with(&format!("{name}:")))
}

fn missing_lib(text: &str) -> Vec<String> {
    lib_names(text)
        .into_iter()
        .filter(|n| !defined(text, n))
        .collect()
}

#[test]
fn undefined_lib_name_is_found_and_named() {
    let bad = "env:\n  LIB_A: x\njobs:\n  j:\n    steps:\n      - run: echo \"$LIB_A $LIB_B\"\n";
    assert_eq!(missing_lib(bad), vec!["LIB_B".to_string()]);
}

#[test]
fn every_lib_name_is_defined() {
    let Some(dir) = workflows_dir() else { return };
    for (name, text) in files(&dir) {
        let missing = missing_lib(&text);
        assert!(missing.is_empty(), "{name}: undefined {missing:?}");
    }
}

fn first_use(job: &str, tool: &str) -> Option<usize> {
    job.find(&format!("{tool} ")).filter(|_| {
        job.lines().any(|l| {
            let t = l.trim_start();
            !t.starts_with('#')
                && (t.starts_with(&format!("{tool} "))
                    || t.contains(&format!("&& {tool} "))
                    || t.contains(&format!("-m {tool} ")))
        })
    })
}

#[test]
fn cpanm_jobs_install_it_with_perl5lib() {
    let Some(dir) = workflows_dir() else { return };
    for (name, text) in files(&dir) {
        for (job, body) in jobs(&text) {
            if let Some(pos) = first_use(&body, "cpanm") {
                let before = &body[..pos];
                assert!(
                    before.contains("install -y cpanminus"),
                    "{name}:{job}: cpanm not installed"
                );
                assert!(
                    before.contains("PERL5LIB=$HOME/perl5/lib/perl5\" >> \"$GITHUB_ENV\""),
                    "{name}:{job}: no PERL5LIB"
                );
                assert!(
                    before.contains("$HOME/perl5/bin\" >> \"$GITHUB_PATH\""),
                    "{name}:{job}: no PATH"
                );
            }
        }
    }
}

#[test]
fn pytest_jobs_install_it() {
    let Some(dir) = workflows_dir() else { return };
    for (name, text) in files(&dir) {
        for (job, body) in jobs(&text) {
            if let Some(pos) = body.find("-m pytest") {
                let before = &body[..pos];
                assert!(
                    before.contains("pip install") && before.contains("pytest"),
                    "{name}:{job}: pytest not installed"
                );
            }
        }
    }
}

#[test]
fn java_jobs_have_setup_java() {
    let Some(dir) = workflows_dir() else { return };
    for (name, text) in files(&dir) {
        for (job, body) in jobs(&text) {
            let uses_java = ["javac", "java", "mvn"]
                .iter()
                .filter_map(|t| first_use(&body, t))
                .min();
            if let Some(pos) = uses_java {
                let setup = body
                    .find("actions/setup-java@")
                    .unwrap_or_else(|| panic!("{name}:{job}: no setup-java"));
                assert!(setup < pos, "{name}:{job}: setup-java after first use");
            }
        }
    }
    let maven = std::fs::read_to_string(dir.join("maven.yml")).expect("maven.yml");
    assert!(
        !maven.contains("JAVA_HOME_"),
        "maven.yml must not search JAVA_HOME names"
    );
}
