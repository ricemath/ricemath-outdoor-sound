# Release notes

## Unreleased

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
