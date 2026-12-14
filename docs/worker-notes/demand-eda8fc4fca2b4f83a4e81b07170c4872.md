Review the existing Go documentation change and the reported 414-line budget overrun.
Trim repetitive test scaffolding while preserving every documented example and assertion.
Run the focused Go tests and the declared repository gate; record results here.
Focused race tests passed: five examples and all document tests; shortened prose without changing checked blocks.
Gate reached Go lint; staticcheck failed because its default cache is read-only. Rerun with writable temporary caches.
Fresh focused race tests passed after the final prose edits; gate retry has passed Rust checks and reached wheel validation.
Complete: gate exited 0 with GATE GREEN using temporary lint caches; focused race tests passed; final change remains below 400 lines.
