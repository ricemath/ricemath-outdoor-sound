//! Given the release files, verify packaging and reject unsafe release mutations.
#![cfg(test)]

use std::{fs, path::PathBuf};

const RELEASE_IF: &str = "    if: github.event_name == 'push' && (startsWith(github.ref, 'refs/tags/v') || startsWith(github.ref, 'refs/tags/c-v'))";
const TARGETS: [&str; 5] = [
    "x86_64-unknown-linux-gnu",
    "aarch64-unknown-linux-gnu",
    "x86_64-apple-darwin",
    "aarch64-apple-darwin",
    "x86_64-pc-windows-msvc",
];

fn read(relative: &str) -> Result<String, std::io::Error> {
    fs::read_to_string(
        PathBuf::from(env!("CARGO_MANIFEST_DIR"))
            .join("..")
            .join(relative),
    )
}

fn valid(text: &str) -> bool {
    let Some((build, release)) = text.split_once("\n  release:\n") else {
        return false;
    };
    let pins = text
        .lines()
        .filter_map(|line| line.trim().strip_prefix("- uses: "));
    let mut count = 0;
    for action in pins {
        count += 1;
        let Some((_, revision)) = action.split_once('@') else {
            return false;
        };
        let Some(sha) = revision.split_whitespace().next() else {
            return false;
        };
        if sha.len() != 40 || !sha.bytes().all(|byte| byte.is_ascii_hexdigit()) {
            return false;
        }
    }
    count == 5
        && text.contains("tags: ['v*', 'c-v*']")
        && text.contains("\n  workflow_dispatch:\n")
        && text.contains("\npermissions:\n  contents: read\n")
        && TARGETS.iter().all(|target| build.contains(target))
        && build.contains("fail-fast: false")
        && !build.contains("gh release")
        && !build.contains("contents: write")
        && release.lines().any(|line| line == RELEASE_IF)
        && release.contains("    needs: build\n")
        && release.contains("      contents: write\n")
        && release.contains("sha256sum *.tar.gz *.zip > SHA256SUMS.txt")
        && release.contains("sha256sum -c SHA256SUMS.txt")
        && release.contains("gh release upload")
        && release.contains("gh release view")
        && release.contains("gh release create")
        && release.contains("GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}")
        && release.contains("Cargo.toml")
}

#[test]
fn given_workflow_when_checked_then_all_targets_and_tag_only_release()
-> Result<(), Box<dyn core::error::Error>> {
    assert!(valid(&read(".github/workflows/c-release.yml")?));
    Ok(())
}

#[test]
fn given_workflow_when_read_then_ten_entries_levels_flags_and_count()
-> Result<(), Box<dyn core::error::Error>> {
    let workflow = read(".github/workflows/c-release.yml")?;
    let (build, release) = workflow
        .split_once("\n  release:\n")
        .ok_or("no release job")?;
    assert_eq!(build.matches("\n          - target: ").count(), 10);
    assert_eq!(build.matches("level: baseline").count(), 6);
    for level in ["x86-64-v3", "x86-64-v4"] {
        assert_eq!(build.matches(&format!("level: {level}")).count(), 2);
    }
    assert!(build.contains("aarch64-pc-windows-msvc\n            os: windows-11-arm"));
    assert!(build.contains("RUSTFLAGS=-C target-cpu=$LEVEL -C target-feature=-fma"));
    assert!(!build.contains("target-cpu=native"));
    assert!(build.contains("-arch=$arch -host_arch=$arch"));
    assert!(build.contains("built and not run"));
    assert!(release.contains("-eq 10"));
    Ok(())
}

#[test]
fn given_manual_release_or_unpinned_action_when_checked_then_rejected()
-> Result<(), Box<dyn core::error::Error>> {
    let workflow = read(".github/workflows/c-release.yml")?;
    for replacement in [
        "    if: ${{ startsWith(github.ref, 'refs/tags/v') }}",
        "    if: ${{ github.event_name == 'workflow_dispatch' }}",
        "    if: ${{ github.event_name == 'push' || github.event_name == 'workflow_dispatch' }}",
        "",
    ] {
        assert!(!valid(&workflow.replace(RELEASE_IF, replacement)));
    }
    assert!(!valid(
        &workflow.replace("3d3c42e5aac5ba805825da76410c181273ba90b1", "v7.0.1")
    ));
    assert!(!valid(
        &workflow.replace("@3d3c42e5aac5ba805825da76410c181273ba90b1", "")
    ));
    for target in TARGETS {
        assert!(!valid(&workflow.replace(target, "missing-target")));
    }
    Ok(())
}

#[test]
fn given_document_when_read_then_archives_and_verification_are_documented()
-> Result<(), Box<dyn core::error::Error>> {
    let doc = read("docs/c-api.md")?;
    for required in [
        "## Prebuilt archives",
        "https://github.com/ricemath/ricemath-outdoor-sound/releases",
        "ricemath-outdoor-sound-capi-<version>-<target>",
        "sha256sum -c SHA256SUMS.txt",
        ".tar.gz",
        ".zip",
    ]
    .into_iter()
    .chain(TARGETS)
    {
        assert!(doc.contains(required), "missing documentation: {required}");
    }
    Ok(())
}
