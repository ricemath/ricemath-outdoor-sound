//! Scalar lane kernels of the batch functions. Each lane calls the scalar function, so the bits
//! and the error of a lane are the same as for one call.

use crate::{Error, Float};

/// The most lanes that one kernel call works on.
pub(crate) const CHUNK: usize = 64;

/// The name of the kernel in use: always `"scalar"` in this build.
#[must_use]
pub fn batch_kernel() -> &'static str {
    "scalar"
}

/// One kernel call for at most [`CHUNK`] lanes of a function of three inputs.
pub(crate) fn lanes3<T: Float>(
    f: fn(T, T, T) -> Result<T, Error>,
    a: &[T],
    b: &[T],
    c: &[T],
    out: &mut [Result<T, Error>],
) {
    for (((o, &x), &y), &z) in out.iter_mut().zip(a).zip(b).zip(c) {
        *o = f(x, y, z);
    }
}

/// One kernel call for at most [`CHUNK`] lanes of a function of two inputs.
pub(crate) fn lanes2<T: Float>(
    f: fn(T, T) -> Result<T, Error>,
    a: &[T],
    b: &[T],
    out: &mut [Result<T, Error>],
) {
    for ((o, &x), &y) in out.iter_mut().zip(a).zip(b) {
        *o = f(x, y);
    }
}
