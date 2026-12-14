//! AVX2 kernel (4 lanes of f64) for the quotient `2 x / y` of `fresnel_number`.
//!
//! One add (x + x is 2 x) and one divide per lane, like the scalar code, with no fused
//! operation, so each lane has the bits of the scalar function. The rest of a chunk (fewer than 4
//! lanes) uses the same two operations on scalars. The caller widens an `f32` value to `f64`: the
//! quotient of two `f32` values in `f64`, rounded once to `f32`, is the `f32` quotient.

use core::arch::x86_64::{__m256d, _mm256_add_pd, _mm256_div_pd, _mm256_loadu_pd, _mm256_storeu_pd};

/// Whether the processor has AVX2.
pub(crate) fn available() -> bool {
    is_x86_feature_detected!("avx2")
}

/// Writes `2 x / y` to `q` for each lane. The three slices have the same length. Returns `false`
/// and writes nothing when the processor has no AVX2.
pub(crate) fn twice_over(x: &[f64], y: &[f64], q: &mut [f64]) -> bool {
    if !available() || x.len() != y.len() || x.len() != q.len() {
        return false;
    }
    // SAFETY: AVX2 was detected on this processor just above; the function reads and writes only
    // inside the three slices, which have the same length.
    unsafe { twice_over_avx2(x, y, q) };
    true
}

/// One 4-lane step: loads four lanes of each slice, divides, stores.
#[target_feature(enable = "avx2")]
unsafe fn step(x: &[f64], y: &[f64], q: &mut [f64]) {
    // SAFETY: each slice has exactly 4 elements (from `chunks_exact(4)`), and the load is
    // unaligned, so a 256-bit read stays inside the slice.
    let a: __m256d = unsafe { _mm256_loadu_pd(x.as_ptr()) };
    // SAFETY: as above, for `y`.
    let b: __m256d = unsafe { _mm256_loadu_pd(y.as_ptr()) };
    // SAFETY: AVX2 is enabled for this function; the add is exact: x + x is 2 x.
    let twice = unsafe { _mm256_add_pd(a, a) };
    // SAFETY: AVX2 is enabled for this function; a lane divide is one IEEE division.
    let r = unsafe { _mm256_div_pd(twice, b) };
    // SAFETY: `q` has exactly 4 elements and the store is unaligned.
    unsafe { _mm256_storeu_pd(q.as_mut_ptr(), r) };
}

/// The AVX2 loop over the chunks of 4, then the scalar rest.
#[target_feature(enable = "avx2")]
unsafe fn twice_over_avx2(x: &[f64], y: &[f64], q: &mut [f64]) {
    let mut xs = x.chunks_exact(4);
    let mut ys = y.chunks_exact(4);
    let mut qs = q.chunks_exact_mut(4);
    for ((cx, cy), cq) in (&mut xs).zip(&mut ys).zip(&mut qs) {
        // SAFETY: AVX2 is enabled for this function and each chunk has 4 elements.
        unsafe { step(cx, cy, cq) };
    }
    let tail = qs
        .into_remainder()
        .iter_mut()
        .zip(xs.remainder())
        .zip(ys.remainder());
    for ((o, &a), &b) in tail {
        *o = (a + a) / b;
    }
}
