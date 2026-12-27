# Worker notes
- Gate red: package test step, unpacked crate lacks tests/fixtures/values.tsv (tests/common/mod.rs:51).
- Packaged .crate on disk DOES contain tests/fixtures; suspect stale or gate state. Reproduce gate first.
- Task intent (SONAME build.rs, c-release.yml checks) is in packet; do after gate green if turns allow.
