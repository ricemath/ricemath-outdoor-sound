Implement the C archive release workflow within the authorized file set.
Read the plan, gate, C API contract, and existing workflow patterns first.
Add failing Rust checks before the workflow and documentation changes.
Run focused checks and the project gate without publishing or using network builds.
The header uses the existing outdoorsound spelling; archives will retain it and include the requested alias. Added regression checks first; corrected a test delimiter before confirming the missing-workflow failure.
The three focused Rust checks pass, including mutations that remove action pins or allow manual release. Added all five archive builds, fixed archive metadata, native C link checks, version checks, and checksum verification. The C test follows the existing C test setup; core fixture helpers assume the root crate and fail from capi.
Actionlint accepts the workflow. The first gate run reached clippy and flagged std::error instead of core::error in the new tests; corrected those imports and will rerun the gate.
The second gate run passed the new tests through clippy and is still running. Actionlint passed. A local execution of the Linux workflow scripts now checks both C link forms and archive metadata without network access.
Local runners expose python3, so the workflow now selects python3 on Unix and python on Windows. Actionlint remains green. The Linux packaging verification is running; the full gate remains active in workspace tests.
Linux workflow build and static/shared C examples passed. Archive contents matched the required six files; repeated tar generation was byte-identical, and zip metadata was fixed. Temporary outputs are under target/. The gate has passed workspace and no_std tests and is checking SIMD.
The gate passed SIMD tests, documentation builds, and the microcontroller no_std build. It is building the Python binding next. Final review found no whitespace errors or unintended tracked file changes.
Python binding fmt and clippy passed. The offline wheel build is active; the release workflow and documentation are complete. No tag, remote push, or release action was performed.
The wheel built offline and all 90 Python tests passed. The gate stopped at Go staticcheck because its default cache is read-only. Rerun with XDG_CACHE_HOME under target/; no source change is needed for this environment failure.
The writable-cache rerun passed Go staticcheck and golangci-lint with zero issues. Go race tests and cross builds remain before the final C checks.
Go race tests and benchmarks passed. Cross builds are in progress. The task files are complete; waiting for the gate to finish before handoff.
DONE: The full project gate exited 0 with last line GATE GREEN using XDG_CACHE_HOME="$PWD/target/gate-cache". Actionlint, mutation checks, and local Linux packaging checks passed. macOS and Windows execution remains for GitHub runners; nothing was published.
