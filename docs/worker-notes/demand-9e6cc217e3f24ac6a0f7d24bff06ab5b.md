# Worker notes
- Gate red: package test step, unpacked crate lacks tests/fixtures/values.tsv (tests/common/mod.rs:51).
- Packaged .crate on disk DOES contain tests/fixtures; suspect stale or gate state. Reproduce gate first.
- Task intent (SONAME build.rs, c-release.yml checks) is in packet; do after gate green if turns allow.
- Cause: tests/common/mod.rs baked CARGO_MANIFEST_DIR at compile time; cached test binary kept an old deleted temp path. Fix: read CARGO_MANIFEST_DIR at run time (fallback compile-time). Re-running gate.
- Real cause: tar mtimes (2006) make cargo reuse a stale target/package-test binary. Reverted my common/mod.rs edit; cleared that cache with cargo clean --target-dir. Rerunning gate.
