I will extend the existing Perl binding table for ground, reflection, refraction, and spreading.
I will first inspect the plan and binding conventions, then write tests that fail on the base.
Expected values will come from a local run of the Rust core, with both float widths covered.
I will keep edits within the authorized Perl files and run focused checks and the project gate.
All C exports exist; the new test replays the gate's native Rust-core results and checks error details, malformed complex inputs, and POD. Building the native producer for the failing-test run.
The new tests failed on the base for all 24 missing names. Added the table rows, complex FFI result handling, POD, MANIFEST entry, and adjusted the part-2 test to require its exports without forbidding later additions; running the full Perl suite next.
The new bit replay and error tests pass. The full suite exposed an older distribution check fixed at 26 exports; updated it to 50. Split replay into a helper to meet Perl complexity lint without an exception; checking lint and the full suite before the gate.
Focused verification is green: 3,212 assertions across all three Perl tests in two seconds, plus perlcritic and POD checks. The project gate has passed prerequisite, provenance, formatting, and lint stages and is running the Rust tests.
Standard, no_std, SIMD, ARM64 batch, documentation, and microcontroller checks passed. The full gate is building and checking the remaining language bindings; no further source changes are needed so far.
