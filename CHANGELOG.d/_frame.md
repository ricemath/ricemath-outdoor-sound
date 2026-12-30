# Release notes

## Unreleased

<!-- parts -->
- CI: the GitHub check runs with corrected tool versions.
- MATLAB tests: restore the Octave path before and after package cleanup, create the local package list folder when needed, and fail with the file name when a test file runs no tests.

- Pages: Kotlin, PHP, Swift and Visual Basic have a page that says the package is in preparation and names the page to use now. The Languages line links to them, `tools/gate.sh` has a step for each, and `tools/check_pages.py` checks a page in preparation without function texts.

- C library: the shared library names itself (SONAME on Linux, install name `@rpath/` on macOS), so a program that links with it starts on another machine; the release workflow checks the name and runs the library from a folder with no build folder.

- Perl: `perl/LICENSE` holds the full text of the MIT licence and of the Apache License 2.0 (copied from `docs/LICENSE-APACHE`), and `perl/t/21-dist.t` checks both texts. No result changes.

- Release wheels: every step of `wheels.yml` that runs `maturin build` (the Linux image, macOS, Windows and the free-threaded job) first copies LICENSE-MIT and NOTICE into `python/` with `tools/python/stage_licences.sh`, which stops when one is missing in the root. Each wheel job checks its wheels before the upload with `tools/python/check_wheel_licences.py`, which refuses a wheel whose `*.dist-info/licenses/` lacks either file or holds a changed copy (line ends are compared after CRLF to LF). The gate runs both before and after its wheel build. `.github/workflows/gate-prerequisites.mjs` tests the workflow steps and the check.
- Licence: NOTICE ends with the licence texts of the crates that the compiled packages contain (`tools/third_party_notices.py`; the gate fails when it is old). The wheel carries LICENSE-MIT, LICENSE-APACHE and NOTICE. The package licence is MIT only: libm is MIT.
- Perl: the tests of the package pass with no C library. A call without the library dies with one sentence that names the missing file, `RICEMATH_OUTDOOR_SOUND_LIB` and the release page. The tests that call the library skip with the reason "C library not installed". `tools/gate.sh` runs `make test` of the unpacked CPAN tarball twice: with no library, and with the library of `target/release`.

- Gate: the lint check and its self-test, the npm workflow check, and the C compile-then-run steps run on separate lines, so a failing check stops `tools/gate.sh` (before, `a && b` let a failure on the left continue).
- Package test: the crate package no longer holds the tests of the repository itself (the Ada, COBOL, Excel, Java, Perl, documentation, lint, bibliography and `plain_api_unchanged` tests, with their support files). `tools/gate.sh` unpacks the package, runs `cargo test` in it with no python3, node or git, and fails when no test runs. `release-ci.yml` tests the unpacked package on each system; the other crates keep their function tests. No result changes.

- Gate: the Ada gnatcheck step puts `$HOME/.local/opt/gnatcheck/gate-bin` first on PATH when it exists, uses the four rules of `ada/gnatcheck.rules` in the form gnatcheck knows (`Abort_Statements`, `Metrics_Cyclomatic_Complexity:20`), and goes red with the findings on a non-zero exit. No result changes.

- Rust API change (for release 0.2.0; the package version is unchanged): `Measured`, `Uncertain`, `Warning`, `WarningKind`, `Unavailable` and `Field` are now the shared types of `ricemath-core` (`num_core::measured`), re-exported at `uncertain::` with `Fraction`. `Measured::new` gives the shared `num_core::measured::UncertainError`; `From` of it into the local `UncertainError` keeps each input name and text. `WarningKind` has one more variant (`OutsideCalibration`). New `tools/check_core_snapshot.py` in the gate. No result changes.

- CI: the `gate` workflow runs on push only for `main`, `dev-*` and `release/**` branches and for tags, and on pull requests; `task/...` branches are gated locally before merge. Runs for the same ref are grouped, and older runs are cancelled except for tags and release branches.

- Withdrawn functions: `attenuation_coefficient`, `relaxation_frequency_oxygen`, `relaxation_frequency_nitrogen`, `saturation_pressure_ratio`, `meteorological_correction` and their `_propagate` and `_u` forms are marked closed by the owner's decision of 2026-12-25. See [docs/WITHDRAWN.md](docs/WITHDRAWN.md). `tools/check_withdrawn.py` runs in the gate. No result changes in this row.
- Ada: the gate runs `tests/ada_uncertainty_gate.rs`: each C function with a `_u` or `_propagate` form must have a Measured overload in `ada/` or be in a reasoned list (empty now). `docs/ada.md` lists all Measured overloads, and its example program shows a plain call and a call with an uncertainty. `tools/ada_uncertainty_coverage.py` has a new `--all` option. No function changes.
- Excel XLL: `tests/excel_xll_uncertain_coverage.rs` (run by `cargo test` in the gate) reads the C header at run time and fails with the name of each function that has a `_u` or `_propagate` form and no `_U` worksheet function in `excel-xll/`. A short list in the test holds functions with a technical reason (empty today). No function changes.
- Ada: Measured overloads for the other functions with a C uncertainty form: `Absorption.Attenuation_Coefficient`, `Barrier.Path_Difference` (six coordinates), `Budget.Meteorological_Correction`, `Budget.Ground_Attenuation_Alternative`, `Ground.Two_Ray_Excess_Attenuation` (the reflection coefficient as two `Measured` parts), `Refraction.Ray_Radius_Of_Curvature`, `Refraction.Ray_Height`, `Refraction.Shadow_Zone_Distance`, `Reflection.Delany_Bazley_Impedance` and `Reflection.Plane_Wave_Reflection_Coefficient` (a `Complex_Measured_Result` with `Re` and `Im` parts). The seam rule, near_limit note and unavailable output follow the Rust core. `tools/ada_uncertainty_coverage.py` now also matches the C name `<package>_<function>`. Plain calls do not change.
- Ada: `tools/ada_uncertainty_coverage.py` lists the functions with a C uncertainty form and no Measured overload in `ada/`. New Measured overloads: `Barrier.Fresnel_Number` and `Spreading.Finite_Line_Source_Level`. Plain calls do not change.
- Python: `wheels.yml` builds a source package (installed with no built C library) and wheels for free-threaded Python 3.14t (feature `free-threaded`); the artifacts are named `extra-` and are not published. No function changes.
- C release: archives for Windows on ARM64 and for x86-64-v3 and x86-64-v4 (Linux and Windows, built with `-fma` off); the baseline archives stay the normal download.
- COBOL: `tools/gate.sh` compiles every test of `cobol/tests/` with `cobc -x -Wall` and runs it against the C library. A missing `cobc` is an error. The replay test now calls the exported `rm_outdoorsound_` names, and `cobol/include/rm_call.h` works with GCC 14 or later. No function changes.
- MATLAB and Octave: `tools/gate.sh` builds the gateway with `mkoctfile --mex` and runs every test of `matlab/tests/` in Octave. A missing `octave` or `mkoctfile` is an error. No function changes.
- C#: `Measured`, `UncertainValue`, `UncertainResult`, the error kinds BadStdDev, BadCorrelation and Unavailable, a `...Propagate` method (spans and a correlation matrix) and a same-name overload with `Measured` inputs for each scoped function. `csharp/README.md` shows the plain and the uncertain call. Plain calls do not change.

- COBOL: `cobol/copy/rm-uncertain.cpy` (generated by `tools/gen_cobol_uncertain.py`) has a `-U` and an `-F32-U` name for every scoped function; they name the C `_propagate` routines, which take arrays `BY REFERENCE`. `cobol/example/notes.cob` reads the note field and the note text. The plain calls are unchanged.
- Python: every in-scope function accepts objects with `nominal` and `std_dev` (and an optional `covariance` method) under its current name; `NearLimitWarning` and `UncertainInputError` are new; the stub has a plain overload first. The plain call is unchanged.
- Java: `Measured` (with `Measured.exact`), `UncertainResult`, `ComplexUncertainResult`, the exception kinds BAD_STD_DEV, BAD_CORRELATION and UNAVAILABLE, and a `...Propagate` method for each scoped function (double and float arrays, optional row-major correlation). The plain methods are unchanged.
- Java: every scoped method has a same-name overload that takes `Measured` inputs. `java/README.md` shows plain and measured calls side by side and the checked program `MeasuredExample.java`. Plain calls do not change.

- C: measured calls `rm_outdoor_sound_<name>_u` and `rm_outdoor_sound_<name>_f32_u` for every scoped function, in the optional header `ricemath_outdoor_sound_uncertain.h`. Each real input is a measured pair; a result carries a note that the caller must check. The plain header and the plain calls are unchanged.
- `barrier_path_difference_u` and `barrier_path_difference_propagate` (Rust) and the C export `rm_outdoorsound_barrier_path_difference_propagate` (with its `_f32` form): uncertainty and exact gradient for the path difference over a barrier edge; corner at `cr = 0`.
- Ada: `Measured` overloads of `Point_Source_Level`, `Divergence_Between` and `Line_Source_Level` with value, `Std_Dev`, gradient, a note and an `Image`; the plain calls are unchanged.
- JavaScript: every in-scope function also accepts `{ value, stdDev }` records and returns `value`, `stdDev`, `gradient`, `warnings` and `unavailable`. The module has the new exports `rm_outdoorsound_wasm_propagate` and `rm_outdoorsound_wasm_propagate_f32`. Plain calls are unchanged. See `wasm/js/README.md` and `docs/wasm.md`.
- Tests pin the plain signatures and results (`tests/plain_api_unchanged.rs`). `docs/uncertainty-scope.md` lists the functions, limits and seams for uncertain numbers. `docs/benchmarks.md` has the time per plain call.
- `capi/`: C library with 50 numeric functions, three queries, tests and a checked example in `docs/c-api.md`.
- `wasm/`: WebAssembly module and JavaScript wrapper for all 25 functions, with a guide and a checked example in `docs/wasm.md`.
- `csharp/`: NuGet package `RiceMath.OutdoorSound` with the C library for linux-x64, linux-arm64, osx-x64, osx-arm64 and win-x64, and the workflow `.github/workflows/nuget.yml`. The gate packs it for this platform and runs the replay against it.

- npm workflow: `.github/workflows/npm.yml` sets the top-level `RUSTUP_TOOLCHAIN: 1.100.1`, so the build uses the Rust version that the workflow installs (with the wasm32 target) and not `rust-toolchain.toml`. `tools/check_npm_workflow.py` fails when a `rustup toolchain install` version and `RUSTUP_TOOLCHAIN` differ.

## Rust 0.1.2 and Python 0.1.2 — 2026-12-14

- New pages. Each function has a section in plain words with its inputs, its result, its errors and an example.
- No change to the functions or their results.
- JavaScript and TypeScript (npm) 0.1.2: 2026-12-24
- Go 0.1.2: 2026-12-24
- C library archives 0.1.2: 2026-12-24

## Python 0.1.1 — 2026-12-13

- The `pyrmathoutdoorsound` package brings all 25 outdoor sound functions to Python.
- Use double precision by default, or choose single precision for each function.
- The package uses the Rust core through a compiled module.
  It supports CPython 3.11 and later.

## Rust 0.1.1 — 2026-12-08

- This update keeps the 25-function API of Rust 0.1.0.
  The function groups and use limits below also apply to this release.

## Rust 0.1.0 — 2026-12-08

The first release gives 25 functions for outdoor sound calculations.
Each function accepts single precision (`f32`) or double precision (`f64`).
You can call each function directly from the crate root.

- Air absorption: calculate water vapour concentration, gas relaxation frequencies,
  and sound loss per metre with the ISO 9613-1 equations.
- Spreading: estimate sound levels from a small source, a long line, or a line with two ends.
- Ground reflection: estimate porous ground impedance and the reflected wave.
- Ground paths: compare direct and reflected paths and calculate their combined sound loss.
- Barriers: calculate the extra path over an edge and estimate the sound reduction.
- Bent paths: calculate sound paths when sound speed changes steadily with height.
- Combined levels: combine losses at a receiver, apply weather corrections,
  combine frequency bands with A weighting, and estimate ground loss.

The library works without the Rust standard library when you turn off the default `std` feature.
It allocates no memory and uses no unsafe code.
Math functions use `libm` for consistent results across platforms.
The shared `Float` trait supports both number types.
`Complex` holds wave size and timing data.
`Error` reports an invalid input or a result with no finite value.

The licence is MIT.
The library supplies equations, without text or tables from standards.
You supply table coefficients, band corrections, and application limits.
The ISO 9613-1 and ISO 9613-2 equations have not been checked against the standard text.
Use engineering judgement to check that a model suits your case.
