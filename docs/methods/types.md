# Methods: types (src/types.rs)

## Complex

`Complex::new(re, im)` builds the value `re + i im`. The two public fields `re` and `im` are plain data. The
type does no arithmetic. Time convention of the crate: a harmonic quantity is the real part of `A exp(+i omega t)`.
Definition only; no equation.
