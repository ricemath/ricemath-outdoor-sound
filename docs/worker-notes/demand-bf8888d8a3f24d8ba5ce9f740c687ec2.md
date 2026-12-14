Implement the Go barrier and budget APIs from the repository Rust mathematics and tests.
Write failing Go tests first, reusing fixture replay helpers and preserving validation order.
Limit implementation changes to the four requested Go files; this note is required by the launcher.
Run focused race tests and the configured project gate; leave commits to the launcher.
- 2026-12-14T19:44:10Z launcher: no commit for 60 s; 90 s elapsed. Files changed so far: docs/worker-notes/demand-bf8888d8a3f24d8ba5ce9f740c687ec2.md.
Read the Rust formulas, validation order, and all property tests; wrote fixture and property tests for the eight Go functions before implementation.
Implemented the eight functions using existing float/error helpers and explicit rounding where products feed sums; now checking the focused race suite.
Confirmed tests fail on the base with undefined function errors; implementation and tests total 354 Go lines after formatting.
Focused race tests are building; full gate has passed prerequisites and fixture checks and reached Rust checks. Applied repository Go formatting.
Preserved the Rust branch evaluation for the stable path difference. Formatting is clean; waiting for race compilation and running Go lint with two workers.
