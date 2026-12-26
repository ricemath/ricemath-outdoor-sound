//! Scalar lane kernels of the batch functions. Each lane calls the scalar function, so the bits
//! and the error of a lane are the same as for one call.

use crate::{Error, Float};

/// The most lanes that one kernel call works on.
pub(crate) const CHUNK: usize = 64;

#[cfg(all(
    feature = "simd",
    feature = "std",
    any(target_arch = "x86_64", target_arch = "aarch64")
))]
mod avx2 {
    use core::sync::atomic::{AtomicBool, Ordering};

    use super::CHUNK;
    #[cfg(target_arch = "aarch64")]
    use crate::simd::aarch64 as arch;
    #[cfg(target_arch = "x86_64")]
    use crate::simd::x86_64 as arch;
    use crate::{Error, Float};

    pub(super) const NAME: &str = arch::NAME;

    static FORCE_SCALAR: AtomicBool = AtomicBool::new(false);

    pub(super) fn active() -> bool {
        !FORCE_SCALAR.load(Ordering::Relaxed) && arch::available()
    }

    pub(super) fn force(on: bool) {
        FORCE_SCALAR.store(on, Ordering::Relaxed);
    }

    /// The lanes of `fresnel_number` with the AVX2 quotient. A lane with a bad input or a result
    /// that is not finite in `T` calls the scalar function, so it has the scalar error.
    pub(super) fn fresnel<T: Float>(
        f: fn(T, T) -> Result<T, Error>,
        a: &[T],
        b: &[T],
        out: &mut [Result<T, Error>],
    ) -> bool {
        let mut x = [0.0_f64; CHUNK];
        let mut y = [1.0_f64; CHUNK];
        for ((u, v), (&p, &w)) in x.iter_mut().zip(y.iter_mut()).zip(a.iter().zip(b)) {
            *u = p.to_f64();
            *v = w.to_f64();
        }
        let mut q = [0.0_f64; CHUNK];
        if !arch::twice_over(&x, &y, &mut q) {
            return false;
        }
        for (((o, &p), &w), &r) in out.iter_mut().zip(a).zip(b).zip(&q) {
            let v = T::from_f64(r);
            *o = if p.is_finite() && w.is_finite() && w > T::ZERO && v.is_finite() {
                Ok(v)
            } else {
                f(p, w)
            };
        }
        true
    }
}

/// Selects scalar processing or allows automatic kernel selection. Use it to compare batch execution paths in tests.
/// Forces the scalar kernel (`true`) or lets the run-time check choose (`false`). A test hook: it
/// changes no result, only the kernel. Without the feature `simd` it does nothing.
/// # How it fits
/// Inspect the selected path with [`crate::batch::batch_kernel`].
/// Read about [Single instruction, multiple data](https://en.wikipedia.org/wiki/Single_instruction,_multiple_data).
///
/// # References
/// <!-- bibliography:begin -->
/// - Definition: see `docs/methods/batch-kernel.md#force_scalar_kernel`.
/// <!-- bibliography:end -->
pub fn force_scalar_kernel(force: bool) {
    #[cfg(all(
        feature = "simd",
        feature = "std",
        any(target_arch = "x86_64", target_arch = "aarch64")
    ))]
    avx2::force(force);
    #[cfg(not(all(
        feature = "simd",
        feature = "std",
        any(target_arch = "x86_64", target_arch = "aarch64")
    )))]
    let _ = force;
}

/// Reports the name of the batch kernel currently selected. Use it to inspect which execution path a batch call will use.
/// The name of the kernel in use: `"avx2"` with the feature `simd` on a processor with AVX2
/// (std build, `x86_64`), else `"scalar"`.
/// # How it fits
/// The test hook [`crate::batch::force_scalar_kernel`] controls automatic selection.
/// Read about [Single instruction, multiple data](https://en.wikipedia.org/wiki/Single_instruction,_multiple_data).
///
/// # References
/// <!-- bibliography:begin -->
/// - Definition: see `docs/methods/batch-kernel.md#batch_kernel`.
/// <!-- bibliography:end -->
#[must_use]
pub fn batch_kernel() -> &'static str {
    #[cfg(all(
        feature = "simd",
        feature = "std",
        any(target_arch = "x86_64", target_arch = "aarch64")
    ))]
    if avx2::active() {
        return avx2::NAME;
    }
    "scalar"
}

/// One kernel call for at most [`CHUNK`] lanes of `fresnel_number`.
pub(crate) fn fresnel_lanes<T: Float>(
    f: fn(T, T) -> Result<T, Error>,
    a: &[T],
    b: &[T],
    out: &mut [Result<T, Error>],
) {
    #[cfg(all(
        feature = "simd",
        feature = "std",
        any(target_arch = "x86_64", target_arch = "aarch64")
    ))]
    if avx2::active() && avx2::fresnel(f, a, b, out) {
        return;
    }
    lanes2(f, a, b, out);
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
