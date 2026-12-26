# The bibliography register

Every public function shows where its method comes from and how it works inside. The statement must be true, so a gap stays
visible until it is closed. `python3 -I tools/bibliography.py --check` tests the register (the gate runs it);
`--write` makes the files that come from it.

Files:

- `works.toml`: one table for each work, `[brent1973]` (first author and year). Keys: `kind` (paper, book, standard, report,
  dataset, web, code), `authors` (list), `title`, `year`; when they exist `container`, `volume`, `issue`, `pages`,
  `publisher`, `edition`, `doi`, `url`; `checked` (where the data were checked and the date, or "no").
- `functions.toml`: one table for each public function, `["name"]` or `["Type::method"]`; `["Type::*"]` covers the plain
  accessors of a type. Keys: `kind`, `method` (`docs/methods/<module>.md#<heading>`), `refs` (list of
  `{work, locator, read, via, role}`), `note`, and `of` for `same-as`.
  - `read` is `direct`, `via` (then `via` is the key of the work that was read) or `none`.
  - `role` is formula, algorithm, constants, range or see-also.
  - `kind` is published, textbook, derived, definition, algorithm, constants or same-as (a `_propagate`, `_u`, `_into` or typed form of the plain function `of`; no refs).
- `docs/methods/<module>.md`: one section for each function that is not same-as: what it calculates, the equation, the steps that the code does, the valid range and errors, and the derivation or the source.
- `docs/missing-citations.txt`: `name<TAB>reason`, one line for each function that is not complete. `first-gaps.txt` holds the names at the start; it only gets shorter.
- `docs/withdrawn.txt` lists closed functions. Their entry has kind `definition`, note `withdrawn`, no refs and no gap line.

A function is complete when it is `definition` or `derived` with its section (the definition or a full derivation from stated
starting equations); or has one ref with a locator and `read` direct or via (role not see-also); or is same-as a complete function.
Fitted coefficients cannot be derived. A work that nobody read has `read: none` and `locator: "missing"`.
A spec citation of a publication gets `work: <key>`, and its `read` may not say more than the register.
Owner decision of 2026-12-25: only free sources are read; see `AGENTS.md`, section 1.
