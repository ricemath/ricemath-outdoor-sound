I will extend the existing Perl binding table for ground, reflection, refraction, and spreading.
I will first inspect the plan and binding conventions, then write tests that fail on the base.
Expected values will come from a local run of the Rust core, with both float widths covered.
I will keep edits within the authorized Perl files and run focused checks and the project gate.
All C exports exist; the new test replays the gate's native Rust-core results and checks error details, malformed complex inputs, and POD. Building the native producer for the failing-test run.
The new tests failed on the base for all 24 missing names. Added the table rows, complex FFI result handling, POD, MANIFEST entry, and adjusted the part-2 test to require its exports without forbidding later additions; running the full Perl suite next.
The new bit replay and error tests pass. The full suite exposed an older distribution check fixed at 26 exports; updated it to 50. Split replay into a helper to meet Perl complexity lint without an exception; checking lint and the full suite before the gate.
Focused verification is green: 3,212 assertions across all three Perl tests in two seconds, plus perlcritic and POD checks. The project gate has passed prerequisite, provenance, formatting, and lint stages and is running the Rust tests.
Standard, no_std, SIMD, ARM64 batch, documentation, and microcontroller checks passed. The full gate is building and checking the remaining language bindings; no further source changes are needed so far.
The Python wheel built and all 90 Python tests passed. The gate is now running Go validation; the Perl implementation and its focused tests remain complete.
The full gate stopped because staticcheck tried to write its default cache outside the writable checkout. Rerunning with XDG_CACHE_HOME and GOLANGCI_LINT_CACHE under target; no gate script or unrelated source changes.
The cache-only environment adjustment resolved staticcheck; Go lint reports zero issues. The repeated gate has passed its earlier stages and is running Go tests and the remaining bindings.
- 2026-12-15T01:22:05Z launcher: no commit for 60 s; 423 s elapsed. Files changed so far: docs/worker-notes/demand-db3e0fb1c80a4c91816db5c60b86c1a1.md, perl/MANIFEST, perl/lib/Math/RiceMath/OutdoorSound.pm, perl/lib/Math/RiceMath/OutdoorSound/FFI.pm, perl/t/00-dist.t, perl/t/02-part2.t, perl/t/03-part3.t.
Finished: the full gate exited 0 with last line GATE GREEN using checkout-local lint caches. All 3,212 Perl assertions passed in two seconds, including Rust bit replay for every added function and precision, complete per-module error details, malformed complex inputs, and export POD coverage. No C changes were required; only Perl files and this required worker note were changed.
