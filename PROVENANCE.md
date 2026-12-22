# Provenance

Sources an agent may read for this repository. Add a row here first, after a licence check.

| Source | Version | Licence | May read | Use |
|---|---|---|---|---|
| mpmath | 1.4.1 | BSD-3-Clause | documentation | the oracle (routes O and S), imported by `tools/oracle/formulas.py` |
| numpy | 2.5.5 | BSD-3-Clause | documentation | route X values (float64 of the textbook forms) and the float64 and float32 mirror of the methods in the generator (tolerance factors) |
| acoustics (python-acoustics) | 0.2.6 | BSD-3-Clause, archived | documentation | route X values only: `acoustics.standards.iso_9613_1_1993`, `acoustics.reflection.impedance_delany_and_bazley`, `acoustics.reflection.reflection_factor_plane_wave`; called, source not read |
| scipy | 1.18.1 | BSD-3-Clause | documentation | imported by acoustics; not called by the generator |
| ISO 9613-1 (absorption of sound by the atmosphere) | as published | standard (cite, no text or table copied) | text | the absorption equations; not read for the seed (`read: none`) |
| ISO 9613-2 (general method of calculation) | as published | standard (cite, no text or table copied) | text | the combination, barrier, meteorological and alternative ground equations; not read for the seed (`read: none`) |
| Delany and Bazley (1970), Kurze and Anderson (1971), Maekawa (1968) | as published | papers (cite) | text | the impedance model and the barrier approximation; not read for the seed (`read: none`) |
| Microsoft Excel C API reference (public documentation on Microsoft Learn) | public documentation | documentation (interface facts only) | documentation | Microsoft Excel C API reference (public documentation on Microsoft Learn): used for interoperability facts only (XLOPER12 type layout, xltype* and xlf*/xlc* constants, Excel12/Excel12v and xlAutoOpen/xlAutoClose/xlAutoFree12 signatures, calling convention). No documentation text, SDK header (xlcall.h) or sample code is copied; the Excel XLL SDK files are not used. Owner-approved 2026-12-04. |

The Rust code is written new from the mathematical relations. The stable forms of the methods (the two
branches of the Debye term, the quotient form `4 hs hr / (r1 + r2)` of the two-ray path difference, the
cross-product form of the barrier path difference, the `atan2` form of the angle of a line segment, the
ray height without the circle centre, Smith's division of the reflection coefficient, the energy sum
with the largest level out first) were derived in the seed session and checked against the oracle.
The constants of the equations were checked against route X where the package acoustics has the
function (ISO 9613-1, Delany-Bazley); the ISO 9613-2 constants are open for the owner (`PLAN.md`, O1).

The Python package `acoustics` (BSD-3-Clause) was called for values in the oracle environment
(`ricemath-oracles`), with a one-line shim that sets the name `sph_harm` in `scipy.special` (scipy 1.18
removed it; acoustics imports it at load time). Only the names and the call signatures of its functions
were listed; no `acoustics` code was read or copied, and a row does not write `acoustics` code from
memory. The code of the sibling crate `ricemath-acoustics` was used as the model of the repository
layout (the same owner and licence).

Do not read (owner rule, see `AGENTS.md`): Numerical Recipes (any edition, also its code), GSL and any other
GPL or LGPL code. Their existence may be named; their text and code may not be read or copied.

Statement: the authors did not read, translate or run the source or tests of any LGPL or GPL library, of
Numerical Recipes or of `acoustics` while writing this repository. Nothing was downloaded.

## Citations

The citations of the equations. The Read column says whether the authors read the source text: `direct` (read), `via` (taken from another source) or `none` (no source text was read).

| Source | Used for | Read |
|---|---|---|
| ISO 9613-1 | air absorption equations | none |
| ISO 9613-2 | combination, barrier, meteorological and alternative ground equations | none |
| Delany and Bazley (1970) | porous ground impedance | none |
| Kurze and Anderson (1971) | barrier attenuation approximation | none |
| Maekawa (1968) | barrier attenuation curve | none |
| https://raw.githubusercontent.com/ricemath/ricemath-roots/15fc77b485c44db343662499f8178473234f911f/docs/ci-template.md | 2026-12-22 | fd27fba2d1f377fa133f9e04ce338f3efc3375f7e29fa2ee2d6e354e838ae625 | docs/sources/ci-template/ci-template.md |
