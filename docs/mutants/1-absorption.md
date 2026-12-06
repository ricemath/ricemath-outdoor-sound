Mutants not caught before this row: 1; killed by this row: 1; listed as equivalent: 0.

No equivalent mutant remains. The one mutant is killed by the unit test `debye_does_not_overflow_far_above_the_relaxation_frequency` in `src/absorption.rs`.

| Location | Mutation | Killed by |
|---|---|---|
| `src/absorption.rs` line 69 (`debye`) | `r >= T::ONE` to `r < T::ONE` | With `f = 1e160` and `fr = 500`, the changed code takes the `x f r` branch, which overflows to infinity; the real code returns `x fr`. |
