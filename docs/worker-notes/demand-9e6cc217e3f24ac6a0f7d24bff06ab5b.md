# Worker notes
- Gate red: package test step, unpacked crate lacks tests/fixtures/values.tsv (tests/common/mod.rs:51).
- Packaged .crate on disk DOES contain tests/fixtures; suspect stale or gate state. Reproduce gate first.
- Task intent (SONAME build.rs, c-release.yml checks) is in packet; do after gate green if turns allow.
- Cause: tests/common/mod.rs baked CARGO_MANIFEST_DIR at compile time; cached test binary kept an old deleted temp path. Fix: read CARGO_MANIFEST_DIR at run time (fallback compile-time). Re-running gate.
- Real cause: tar mtimes (2006) make cargo reuse a stale target/package-test binary. Reverted my common/mod.rs edit; cleared that cache with cargo clean --target-dir. Rerunning gate.
- 2026-12-27T18:25:40Z launcher: no commit for 60 s; 212 s elapsed. Files changed so far: .github/workflows/c-release.yml, CHANGELOG.md, capi/build.rs, capi/tests/soname.rs, docs/c-api.md, docs/worker-notes/demand-9e6cc217e3f24ac6a0f7d24bff06ab5b.md.
- 2026-12-27T18:26:41Z launcher: no commit for 60 s; 274 s elapsed. Files changed so far: .github/workflows/c-release.yml, CHANGELOG.md, capi/build.rs, capi/tests/soname.rs, docs/c-api.md, docs/worker-notes/demand-9e6cc217e3f24ac6a0f7d24bff06ab5b.md.
- 2026-12-27T18:27:42Z launcher: no commit for 60 s; 334 s elapsed. Files changed so far: .github/workflows/c-release.yml, CHANGELOG.md, capi/build.rs, capi/tests/soname.rs, docs/c-api.md, docs/worker-notes/demand-9e6cc217e3f24ac6a0f7d24bff06ab5b.md.
- 2026-12-27T18:28:43Z launcher: no commit for 60 s; 395 s elapsed. Files changed so far: .github/workflows/c-release.yml, CHANGELOG.md, capi/build.rs, capi/tests/soname.rs, docs/c-api.md, docs/worker-notes/demand-9e6cc217e3f24ac6a0f7d24bff06ab5b.md.
