# OUTSOUND-REFACTORY-7-VALIDATION-REPORT-BATCH

Clear 5 lint-standard v1 findings in examples/validation_report.rs (indexing_slicing, panic, print_stderr, dead_code) and benches/batch.rs (cast_precision_loss in row). Behaviour, arithmetic order, and public signatures stay the same. Matching #[expect] lines come out and tools/lint/baseline.txt shrinks by those sites only.

Next: read both files, the baseline, and the lint tables, then fix the sites in place.
- The four expects sit on `mod common` (panic, indexing, stderr, dead `close`). The cast expect is in `time`, not `row`, and is absent from the baseline. Removing it and converting via `u32` (exact at or below 2_000_000). The example will stop including `tests/common` and use a get-based reader so the replay bits stay the same.
- 2026-12-17T04:21:02Z launcher: no commit for 60 s; 91 s elapsed. Files changed so far: docs/worker-notes/demand-f1eee8ccd66b4c8bae219f5c4ae0eee8.md.
- 2026-12-17T04:22:03Z launcher: no commit for 60 s; 152 s elapsed. Files changed so far: docs/worker-notes/demand-f1eee8ccd66b4c8bae219f5c4ae0eee8.md.
- 2026-12-17T04:23:08Z launcher: no commit for 60 s; 217 s elapsed. Files changed so far: docs/worker-notes/demand-f1eee8ccd66b4c8bae219f5c4ae0eee8.md.
- 2026-12-17T04:24:09Z launcher: no commit for 61 s; 279 s elapsed. Files changed so far: docs/worker-notes/demand-f1eee8ccd66b4c8bae219f5c4ae0eee8.md.
- 2026-12-17T04:25:13Z launcher: no commit for 60 s; 343 s elapsed. Files changed so far: docs/worker-notes/demand-f1eee8ccd66b4c8bae219f5c4ae0eee8.md.
- 2026-12-17T04:26:16Z launcher: no commit for 60 s; 405 s elapsed. Files changed so far: docs/worker-notes/demand-f1eee8ccd66b4c8bae219f5c4ae0eee8.md.
- 2026-12-17T04:27:19Z launcher: no commit for 61 s; 469 s elapsed. Files changed so far: docs/worker-notes/demand-f1eee8ccd66b4c8bae219f5c4ae0eee8.md.
- 2026-12-17T04:28:58Z launcher: no commit for 61 s; 567 s elapsed. Files changed so far: benches/batch.rs, docs/worker-notes/demand-f1eee8ccd66b4c8bae219f5c4ae0eee8.md, tools/lint/baseline.txt.
