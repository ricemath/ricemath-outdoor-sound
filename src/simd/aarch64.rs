//! NEON kernel (2 lanes of f64) for the quotient `2 x / y` of `fresnel_number`.
//!
//! One add (x + x is 2 x) and one divide per lane, like the scalar code. There is no multiply and
//! no fused operation, so each lane has the bits of the scalar function. The rest of a chunk
//! (fewer than 2 lanes) uses the same two operations on scalars. NEON is always present on ARM64,
//! so there is no run-time check.

use core::arch::aarch64::{vaddq_f64, vdivq_f64, vld1q_f64, vst1q_f64};

/// The name of this kernel.
pub(crate) const NAME: &str = "neon";

/// Whether the kernel can run. NEON is part of every ARM64 processor.
pub(crate) fn available() -> bool {
    true
}

/// Writes `2 x / y` to `q` for each lane. The three slices have the same length. Returns `false`
/// and writes nothing when the lengths differ.
pub(crate) fn twice_over(x: &[f64], y: &[f64], q: &mut [f64]) -> bool {
    if x.len() != y.len() || x.len() != q.len() {
        return false;
    }
    let mut xs = x.chunks_exact(2);
    let mut ys = y.chunks_exact(2);
    let mut qs = q.chunks_exact_mut(2);
    for ((cx, cy), cq) in (&mut xs).zip(&mut ys).zip(&mut qs) {
        // SAFETY: each chunk has exactly 2 elements (from `chunks_exact(2)`), so a 128-bit load
        // stays inside the slice. The load has no alignment need.
        let a = unsafe { vld1q_f64(cx.as_ptr()) };
        // SAFETY: as above, for `y`.
        let b = unsafe { vld1q_f64(cy.as_ptr()) };
        // SAFETY: NEON is part of every ARM64 processor; the add has no memory access.
        let twice = unsafe { vaddq_f64(a, a) };
        // SAFETY: NEON is present, as above; the divide has no memory access.
        let r = unsafe { vdivq_f64(twice, b) };
        // SAFETY: `cq` has exactly 2 elements, so the 128-bit store stays inside the slice.
        unsafe { vst1q_f64(cq.as_mut_ptr(), r) };
    }
    let tail = qs
        .into_remainder()
        .iter_mut()
        .zip(xs.remainder())
        .zip(ys.remainder());
    for ((o, &a), &b) in tail {
        *o = (a + a) / b;
    }
    true
}
