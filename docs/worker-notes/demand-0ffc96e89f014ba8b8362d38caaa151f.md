Implement the first C library crate and its shared error/export machinery.
Read the plan and repository rules, then write failing boundary tests first.
Verify core-result bits, error details, pointer behavior, and ABI layout.
Run focused no_std checks and the project gate; record any environment blockers.

The tests failed on the absent crate, then passed for both precisions and ABI offsets.
The required no-default-features rlib build passed; fixing clippy portability and safety-comment placement next.
Workspace clippy passed without exceptions; gate progressed through core replay tests. Added shared error, UTF-8 and fixed-query coverage.
The first full gate ended GATE GREEN, including 90 Python regression tests. Finalizing compact test formatting to meet the 400-line limit, then repeating affected checks.
