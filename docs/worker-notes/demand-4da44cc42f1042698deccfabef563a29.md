Implement the native fixture producer, JavaScript type check, and WebAssembly replay using existing fixture definitions.
Read PLAN.md and repository rules first; preserve generated fixtures and the authorized scope.
Run failure probes, focused checks, and the full gate; record row counts and timings for the launcher commit.
Missing gate tools must fail under the later owner requirement.
- 2026-12-14T23:10:56Z launcher: no commit for 60 s; 90 s elapsed. Files changed so far: docs/worker-notes/demand-4da44cc42f1042698deccfabef563a29.md.
Read dispatcher, declarations, fixture reader and gate; implemented the three new files and gate/document changes. Initial missing-script check failed as expected; now running native lint and focused replay.
Focused checks passed: 3 value exports, 26 Functions members, and all 1915 rows (958 f64 + 957 f32) have equal bits. Native clippy passed. Ran and restored the removed-member and wasm-only exchanged-arguments probes; both scripts failed as required.
