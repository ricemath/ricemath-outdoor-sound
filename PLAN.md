# PLAN: ricemath-outdoor-sound

Status: 0.1.0 ready for the owner's publish (2026-12-06). All rows below are done; the owner steps are in
`docs/release-checklist-0.1.md`. History: on 2026-12-01 the repository was seeded (shared API,
`absorption` with tests, oracle and fixtures of every planned function, stubs and specs, lint
standard v1, gate). The rows below were drafted for the SkyBuild
project of this repository; a row key is written here by its tail (the service adds the project prefix
`OUTSOUND-`). Nothing is published. Plan source: the owner's `ricemathplan` directory
(domains/wave-acoustics-optics.md row WAVE-2; 08-owner-decisions.md decision D13; 10-catalog-strategy.md
section 7; 14-citations-and-validation.md; 29-lint-standard-and-refactory.md).

## Why this crate (plan row WAVE-2 has no "check overlap" note)

1. No Rust crate found in the plan survey computes outdoor propagation; the Python package acoustics
   (BSD-3-Clause, archived) has ISO 9613-1 absorption and ground reflection only, not barriers or rays.
2. `no_std`, `f32` and no allocation put the absorption and level equations on noise monitors and
   microcontrollers, where the Python packages cannot run.
3. Each function has generated fixtures (mpmath at 60 digits, two independent routes) and stable forms
   for the cancelling differences (two-ray and barrier path differences, far line segments, nearly
   straight rays) that the textbook forms get wrong.
4. Equations only, every table value of a standard a caller input (owner decision D13, plan file 10
   section 7): the crate carries no standard text and no table, and states its provenance per function.
5. It is the base of later language bindings and calculator pages of the ricemath catalog.

## Relation to the sibling crate ricemath-acoustics

`ricemath-acoustics` (plan row WAVE-1, repository `acoustics`) has decibel arithmetic, bands, frequency
weightings, room acoustics and a dry-air model. Its PLAN.md says that ISO 9613-1 absorption is this
crate. There is no crate dependency in either direction (owner rule: no dependency on another ricemath
crate). A caller combines them: the A corrections of `a_weighted_level` and the sound speed for a
wavenumber or a wavelength come from the caller (for example from `ricemath-acoustics`). The small
energy sum of `a_weighted_level` repeats the method of `ricemath-acoustics::db_sum` on purpose, so that
this crate has no dependency.

## Scope of release 0.1

Outdoor sound propagation for `f32` and `f64`:

- Atmospheric absorption by the equations of ISO 9613-1: the saturation vapour pressure ratio, the molar
  concentration of water vapour, the relaxation frequencies of oxygen and nitrogen, and the pure-tone
  attenuation coefficient in dB/m (seed).
- Geometric spreading: a point source with a directivity factor, the divergence between two distances,
  an incoherent infinite line source and a finite segment.
- Ground: the Delany-Bazley impedance, the plane-wave reflection coefficient, the two-ray path
  difference, the specular angle and the two-ray excess attenuation with a caller reflection coefficient.
- Barriers: the signed path difference over a thin barrier, the Fresnel number, the barrier attenuation
  in the form of the ISO 9613-2 equation with `C2`, `C3`, `Kmet` as caller inputs, and the approximation
  of Kurze and Anderson for `N >= 0`.
- Refraction in a linear sound speed profile: the ray radius, the ray height, the shadow-zone distance.
- The combination equations of ISO 9613-2: the level at the receiver, the meteorological correction
  with a caller `C0`, the A-weighted level with caller band corrections, the alternative ground
  attenuation.

Owner rules: licence `MIT`, copyright holder Kevin J. Rice; all transcendental math through
`libm`; `no_std` with the default feature `std`; no allocation; no unsafe code; `publish = false` until the
owner publishes; no dependency on another ricemath crate; dependency `libm` only, no dev-dependency; lint
standard v1 from the first commit.

Adjustments to the plan row WAVE-2 (2026-12-01):

1. "Simplified ISO 9613-2 method": 0.1 has the combination equations, the meteorological correction,
   the barrier equation and the alternative ground equation, with every table value as a caller input.
   The general ground method of ISO 9613-2 (the functions of its ground table) is not in 0.1: those are
   table equations of a standard that was not read, with no independent route to check them.
2. The ISO 9613-2 equations (`budget`, `barrier_attenuation`) were written from the form that the plan
   names and were not checked against the standard text: decision for the owner (O1 below).
3. Barriers: the Maekawa curve is a chart; 0.1 has the approximation of Kurze and Anderson for `N >= 0`
   only (the branch for a small negative `N` is later, after the paper is read). No upper limit of the
   barrier attenuation is applied (a value of the standard).
4. Ground: the spherical-wave reflection coefficient (the boundary loss factor with the Faddeeva
   function) is not in 0.1: the route X package gave values that this session could not explain, and a
   Faddeeva function for `no_std` is a row of its own. 0.1 has the plane-wave coefficient and a two-ray
   function that takes any reflection coefficient. Other impedance models (Miki, the two-parameter
   models) are later.
5. Refraction: the linear sound speed profile only (exact circular rays). Logarithmic profiles, wind
   and temperature profiles from meteorological data, and turbulence are later.
6. Units: SI. The level functions assume `rho c = 400 rayl` so that `Lw` re 1 pW and `Lp` re 20 uPa
   differ by the spreading term only (stated in the module doc).

Later, not in 0.1: the ISO 9613-2 ground table method; spherical-wave reflection and the Faddeeva
function; the negative Fresnel branch; multiple diffraction (`C3` from the equation of the standard is a
caller input today); lateral diffraction; other impedance models; non-linear profiles and wind; band
averaging of the absorption; unit types; the Python package (its own repository), calculator pages, a C
ABI and other languages, the platform matrix of the owner decision of 2026-11-28 (a row of its own after
0.1).

## Design points

| # | Point |
|---|---|
| C1 | A sealed trait `Float`, implemented for `f32` and `f64` only, with the constants (`ZERO`, `ONE`, `TWO`, `HALF`, `TEN`, `PI`, `LN_10`, `NAN`, `INFINITY`, `NEG_INFINITY`, `EPSILON`, `MAX`, `MIN_POSITIVE`, `MANTISSA_DIGITS`) and the operations (`abs`, `min`, `max`, `sqrt`, `exp`, `exp_m1`, `ln`, `ln_1p`, `log10`, `exp10`, `powf`, `sin`, `cos`, `tanh`, `atan2`, `hypot`, `from_f64`, `to_f64`). All except `abs`, `min`, `max` and the conversions go through `libm`. |
| C2 | Units: SI (Hz, K, Pa, m, m/s, rad); relative humidity and molar concentration in percent; levels and attenuations in dB; the absorption coefficient in dB/m. Geometry functions accept any one length unit. |
| C3 | `Error` (one `#[non_exhaustive]` enum, `Display`, `core::error::Error`): `InvalidInput { name, reason }`, `NoValue { reason }`. Inputs are checked first, in the order of the arguments; the name is the name of the argument. Helpers: `crate::error::{invalid, no_value, check_finite, check_non_negative, check_positive, check_closed, value}`. A slice check is written in the module that needs it. |
| C4 | The functions are free functions with names that are unique in the crate, so the crate root can re-export all of them. |
| C5 | Shared type in `src/types.rs`: `Complex<T> { re, im }` (data only, `Complex::new`). Time convention `exp(+i omega t)`: a travelling wave has `exp(-i k r)`, a passive impedance a negative imaginary part. Each function does its complex arithmetic by the steps of its module doc (Smith's division). |
| C6 | No allocation: slices in, scalars out. Points are `[T; 2]`. |
| C7 | Stable forms, each stated in the stub doc: `f (f K)` and the two branches of the Debye term (absorption); `20 log10 r` apart from the quotient (point source); `atan2` of the angle difference (line segment); `4 hs hr / (r1 + r2)` (two-ray path difference); `ln_1p` and a direct form near full cancellation (two-ray level); the cross-product form of `a + b - d` (barrier); the ray height without the circle centre (refraction); the largest band level out first (A-weighted level); Smith's division (reflection). |
| C8 | Accuracy. Each fixture row holds its bound: `|y - o| <= k eps scale` (`eps = 2^-52` or `2^-23`). `scale` is `|o| + sum of |a do/da|` over the numeric arguments (for a complex result `|z| + sum |a| |dz/da|`, the same for both parts). `k` is the smallest power of two at least 4 times the largest error of a float mirror of the stated method (`tools/oracle/mirror.py`, numpy, same type), at least 16, per function. The textbook forms fail the bounds in the hard cases (`tests/replay_guard.rs`). |
| C9 | Fixtures: one file pair `tests/fixtures/values.tsv` and `values_f32.tsv` for all 25 functions, columns `function variant args error o o_dec scale k x`; `args` holds the numeric arguments in the order of the signature (`;` between them; a complex argument `re;im`, a point `x;y`, a slice spread out); the variant is `re` or `im` for a complex result, else `-`. |
| C10 | One public module per row (`spreading`, `reflection`, `ground`, `barrier`, `refraction`, `budget`), declared in the seed. A stub holds only its doc (row, signatures, spec name, method). Only the seed functions are re-exported at the crate root now; the report row adds the other re-exports, so no function row edits `src/lib.rs`. No dev-dependency; `tests/common/mod.rs` has one test that names every helper. |
| C11 | The crate gives equations only (owner decision D13). Every value of a table of a standard (`C0`, `C2`, `C3`, `Kmet`, band corrections, limits) is a caller input, and the README says that the crate is not a substitute for the standards or for a qualified engineer. |

## Sources and validation routes

No source text was read in the seed session, and nothing was downloaded: the formulas are written from
the relations of acoustics and from the equations that the plan row names (`PROVENANCE.md`). Each spec
cites the standard or the paper with `read: none` and no locator. No code of another acoustics library
was read or copied.

| Route | What | Where |
|---|---|---|
| O | The closed form of each relation in mpmath at 60 digits (150 digits where a difference cancels) | `tools/oracle/formulas.py`, the `o` column |
| S | An independent mpmath calculation: another algebraic route (natural logarithms, Debye sums, common denominators), the quadrature of the line integral, the sum of two complex spherical waves, the quotient and cross-product forms, the circle construction of a ray. The generator stops when O and S differ by more than 1e-35 relative (largest difference: about 1e-60) | the generator only |
| X | The package acoustics 0.2.6 (ISO 9613-1 absorption, Delany-Bazley impedance, plane-wave reflection) or numpy float64 of the textbook form: a coarse check (an `x` farther than 1e-6 max(scale, 1) from `o` is dropped: 14 rows of the f64 file, all hard cases where the textbook form cancels or overflows) | the `x` column |
| P | Properties: monotone attenuation and its classical limit, pressure scaling, 6 dB per doubling, the line limit of a segment, reflection limits, sign changes of the barrier path difference, the straight-ray limit, continuity of the meteorological correction | `tests/common/`, the test files |

Hard cases in the fixtures: a frequency of 1e20 Hz (`f^2` overflows in `f32`); a distance of 1e30 m
(`r^2` overflows in `f32`); a segment from 1e6 m to 1e6 + 10 m at 1 m from the line; two-ray paths at
1e4 m and 1e8 m (the path difference cancels) and with `Q = -1` (a deep interference minimum); a barrier
edge 1e-6 m from the line of sight and 1e4 m away; a gradient of 1e-9 1/s (a nearly straight ray); band
levels of 3500 dB (the energy sum overflows).

## Fixture rule for the rows

The rows of 0.1 may NOT change a fixture, the generator or `tests/common/`. The tolerances of the stub
functions are set from a float mirror of the stated method, not from the code of the row. If a row cannot
meet a tolerance with a correct method, the author does not change the fixture and writes in the commit
message: the function, the fixture rows (variant, arguments), the largest measured error in units of the
fixture bound, and the method used. The owner then decides on a new generator run.

## Rows

| Row (key tail) | Content | Depends on | Status |
|---|---|---|---|
| seed | Shared API, `absorption`, oracle, fixtures, stubs, specs, lint standard v1, gate | - | done |
| GEOMETRIC-SPREADING | `spreading`: 4 functions | - | done |
| GROUND-IMPEDANCE-AND-PLANE-WAVE-REFLECTION | `reflection`: 2 functions | - | done |
| TWO-RAY-GROUND-EFFECT | `ground`: 3 functions | - | done |
| BARRIER-PATH-DIFFERENCE-AND-ATTENUATION | `barrier`: 4 functions | - | done |
| LINEAR-PROFILE-REFRACTION | `refraction`: 3 functions | - | done |
| ISO-9613-2-COMBINATION-EQUATIONS | `budget`: 4 functions | - | done |
| ROOT-RE-EXPORTS-AND-VALIDATION-REPORT | Root re-exports, `examples/validation_report.rs`, `docs/validation-report.json`, gate step | all rows above | done |
| C-LIBRARY-1 to -7 | C library: 50 numeric functions, three queries, tests and document | core functions | done |
| OUTSOUND-WASM-1 to -4 | WebAssembly module, JavaScript wrapper, gate checks, document and example | C library | done |
| RELEASE-0-1-DRY-RUN | README table, CHANGELOG, PLAN status, version 0.1.0, `docs/release-checklist-0.1.md` (the owner publishes) | report row | done |

Each function row edits only its own module file and spec file and creates its own test file, so the
six rows without a dependency run in parallel without conflicts.

## Open decisions for the owner

- O1: the ISO 9613-2 equations of `budget` and `barrier_attenuation` (the alternative ground constants
  4.8, 17, 300; the meteorological correction; the barrier form) were written from memory of the plan
  row and were not checked against the standard text. Check them, or name a source to read.
- O2: legal check R4-7 (plan file 07) is open for WAVE-2; the crate holds equations only and names the
  standards without locators.
- O3: the constants of the Delany-Bazley model and of the Kurze-Anderson approximation are checked only
  by route X (the package acoustics, for Delany-Bazley) and by the large-N limit (Kurze-Anderson).

## Not measured or not done in the seed

- The tolerances of the stub functions are not yet met by crate code (no code exists); the seed tests
  prove that the oracle values meet them and that the textbook forms fail (`tests/replay_guard.rs`).
  The float mirror uses the C library of the host, the crate uses `libm`; the factor 4 covers the
  difference.
- No comparison with the tables of ISO 9613-1 or with worked examples of ISO 9613-2 (not read, nothing
  downloaded); route X of the absorption is the package acoustics.
- The no_std build for `thumbv7em-none-eabihf` is a gate step; `cargo test --no-default-features` runs
  the no_std mode on the host.
- The MSRV (1.85) is declared and kept by clippy's `incompatible_msrv` lint; no 1.85 toolchain build.
- No CI workflow file: adding one is an owner step.
- Speed is not measured.
