# Release checklist 0.1.0 (owner steps)

The repository is at version 0.1.0 with `publish = false`. The release row did not publish, tag or push.
Run the steps below in order, from the repository root, on a clean checkout of the release commit.

## Owner steps

1. **Licence check.** The last commit on the base branch set the licence to MIT only and dropped
   `LICENSE-APACHE`. Cargo.toml, CITATION.cff, .zenodo.json, README.md, PLAN.md and `NOTICE` say `MIT`.
   - Command: `grep -rn "Apache" Cargo.toml CITATION.cff README.md PLAN.md NOTICE`
   - Expected: no line for the crate's own licence (a line for the dependency `libm` in `NOTICE`, and
     `deny.toml`, may stay).
2. **Gate.** Command: `tools/gate.sh`. Expected: last line `GATE GREEN`.
3. **Package review.** Command: `cargo package --list --allow-dirty --offline` (without
   `--allow-dirty` on a clean tree). Expected: `Cargo.toml`, `Cargo.lock`, `README.md`, `LICENSE-MIT`,
   `NOTICE`, `src/*.rs`, `tests/*.rs`, `tests/common/mod.rs`, `tests/fixtures/values.tsv`,
   `tests/fixtures/values_f32.tsv`, `tests/fixtures/MANIFEST`, `examples/validation_report.rs`; read the
   whole list for any file that must not ship.
4. **Remove the guard.** Delete the line `publish = false` (and its comment) in `Cargo.toml`.
   Command: `grep -n publish Cargo.toml`. Expected: no output.
5. **Dry run.** Command: `cargo publish --dry-run`. Expected: `Packaged ... files`, `Verifying`,
   `Compiling`, `Uploading ricemath-outdoor-sound v0.1.0` and `warning: aborting upload due to dry run`.
6. **Tag.** Command: `git tag -a v0.1.0 -m "ricemath-outdoor-sound 0.1.0"`. Expected: no output;
   `git tag -l v0.1.0` prints `v0.1.0`.
7. **Push and publish.** Commands: `git push origin <branch> v0.1.0`, then `cargo publish`. Expected:
   `Published ricemath-outdoor-sound v0.1.0`.

## Open decisions (PLAN.md)

- O1: the ISO 9613-2 equations of `budget` and `barrier_attenuation` (the alternative ground constants
  4.8, 17, 300; the meteorological correction; the barrier form) were written from memory of the plan
  row and were not checked against the standard text. Check them, or name a source to read.
- O2: legal check R4-7 (plan file 07) is open for WAVE-2; the crate holds equations only and names the
  standards without locators.
- O3: the constants of the Delany-Bazley model and of the Kurze-Anderson approximation are checked only
  by route X (the package acoustics, for Delany-Bazley) and by the large-N limit (Kurze-Anderson).

## Later, not in 0.1

The ISO 9613-2 ground table method; spherical-wave reflection and the Faddeeva function; the negative
Fresnel branch; multiple diffraction; lateral diffraction; other impedance models; non-linear profiles
and wind; band averaging of the absorption; unit types; the Python package, calculator pages, a C ABI
and other languages; the platform matrix of the owner decision of 2026-11-28; a CI workflow file.

## Commands run in the release row

- `tools/gate.sh`: ran, exit 0. Last line: `GATE GREEN`.
- `cargo package --list --allow-dirty --offline`: **not run.** The tool permission layer of the
  session refused the command, and it was not retried in another form. Step 3 above is therefore open
  for the owner. What was checked without it: `Cargo.toml` has no `include` or `exclude` key and no
  ignore file matches `tests/fixtures/`, so the default rule packages `tests/fixtures/values.tsv`,
  `tests/fixtures/values_f32.tsv` and `tests/fixtures/MANIFEST`, which the tests read. The owner must
  confirm this in the real list.

## crates.io package

- Gate step `crates.io package: file list and size`, output line on this repository:
  `crates.io package: 35 files, archive 96942 bytes`.
- Extra paths in the `include` list of `Cargo.toml` (tuple `EXTRA` of the gate step): none. The tests
  read only `tests/fixtures/` (through `tests/common/mod.rs`), which is under `/tests/**`; no
  `include_str!` or `include_bytes!` in `src/` reads a file.
- `LICENSE-APACHE` is in the `include` list and in the allowed paths, but the gate step does not
  require it: the file is not in the repository (owner decision 2026-12-06, licence MIT only). When
  the owner adds it back, add it to `REQUIRED` of the gate step.
- `.github/workflows/release.yml` on a pushed `v*` tag runs a light check job (`cargo fetch`, `cargo test`,
  tag-version match, `cargo package --locked`; it does not run `tools/gate.sh`), then the job
  `publish-crate` in environment `crates-io` publishes by trusted publishing (OpenID Connect, no stored
  token). It publishes nothing for a version already on crates.io. The owner removes the
  `publish = false` guard in `Cargo.toml` for the first publish.
- Owner steps for trusted publishing, after the first publish by hand:
  1. crates.io, the crate settings of `ricemath-outdoor-sound`, Trusted Publishing: add repository
     `ricemath/ricemath-outdoor-sound-rust`, workflow `release.yml`, environment `crates-io`.
  2. GitHub, repository settings, Environments: make the environment `crates-io` with required
     reviewers.
- Proof, run once (not a gate step):
  - `cargo package --allow-dirty --offline`, last line:
    ``Finished `dev` profile [unoptimized + debuginfo] target(s) in 2.81s``.
  - `cargo test --offline` in a copy of `package/ricemath-outdoor-sound-0.1.0/` of the cargo target
    folder, in a new temporary folder outside the repository (119 passed, 0 failed), last line:
    `all doctests ran in 0.57s; merged doctests compilation took 0.54s`.
  - The temporary folder is in the temporary folder of the run session; the session rules forbid
    `rm`, so the run launcher removes it.
