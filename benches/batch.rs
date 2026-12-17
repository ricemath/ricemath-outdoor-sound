//! Benchmark of the batch functions, without a benchmark crate.
//!
//! Run: `cargo bench --features simd --bench batch`. It prints a Markdown table: for each batch
//! function and size, the time per element in ns for a loop over the scalar function, the batch
//! with the scalar kernel and the batch with the kernel that the run-time check chooses.

use core::hint::black_box;
use std::io::Write;
use std::time::Instant;

use ricemath_outdoor_sound::batch::{
    batch_kernel, force_scalar_kernel, fresnel_number_batch, path_length_difference_batch,
    specular_cos_angle_batch,
};
use ricemath_outdoor_sound::{Error, fresnel_number, path_length_difference, specular_cos_angle};

const SIZES: [usize; 3] = [64, 1_000, 100_000];

fn input(n: usize, scale: f64) -> Vec<f64> {
    (0..n)
        .map(|i| 1.0 + scale * f64::from(u32::try_from(i % 97).unwrap_or(0) + 1))
        .collect()
}

/// Nanoseconds per element of the best of several runs of `f`.
fn time(n: usize, mut f: impl FnMut()) -> f64 {
    let reps = (2_000_000 / n).max(3);
    let mut best = f64::MAX;
    for _ in 0..5 {
        let start = Instant::now();
        for _ in 0..reps {
            f();
        }
        let ns = start.elapsed().as_secs_f64() * 1e9 / product_f64(reps, n);
        best = best.min(ns);
    }
    best
}

/// `(reps * n)` as `f64`. Every product this bench forms is at most 2_000_000, which is exact.
const fn product_f64(reps: usize, n: usize) -> f64 {
    let Some(product) = reps.checked_mul(n) else {
        return f64::from(u32::MAX);
    };
    let Ok(exact) = u32::try_from(product) else {
        return f64::from(u32::MAX);
    };
    f64::from(exact)
}

fn row(out: &mut impl Write, name: &str, n: usize, times: [f64; 3]) {
    let [scalar_loop, batch_scalar, batch_simd] = times;
    let _ = writeln!(
        out,
        "| {name} | {n} | {scalar_loop:.2} | {batch_scalar:.2} | {batch_simd:.2} |"
    );
}

type BatchFn = fn(
    &[f64],
    &[f64],
    &[f64],
    &mut [Result<f64, Error>],
) -> Result<(), ricemath_outdoor_sound::batch::BatchError>;
type Res = Vec<Result<f64, Error>>;

/// Times the three variants of one function with three inputs.
fn three(
    n: usize,
    scalar: fn(f64, f64, f64) -> Result<f64, Error>,
    batch: BatchFn,
    inp: [&[f64]; 3],
    res: &mut Res,
) -> [f64; 3] {
    let [a, b, c] = inp;
    let loop_t = time(n, || {
        for (((o, &x), &y), &z) in res.iter_mut().zip(a).zip(b).zip(c) {
            *o = scalar(black_box(x), black_box(y), black_box(z));
        }
    });
    force_scalar_kernel(true);
    let s = time(n, || {
        let _ = batch(black_box(a), b, c, res);
    });
    force_scalar_kernel(false);
    let v = time(n, || {
        let _ = batch(black_box(a), b, c, res);
    });
    [loop_t, s, v]
}

fn main() {
    let stdout = std::io::stdout();
    let mut out = stdout.lock();
    let _ = writeln!(out, "kernel: {}", batch_kernel());
    let _ = writeln!(
        out,
        "| function | n | scalar loop ns | batch scalar ns | batch simd ns |"
    );
    let _ = writeln!(out, "|---|---|---|---|---|");
    for n in SIZES {
        let a = input(n, 0.01);
        let b = input(n, 0.02);
        let c = input(n, 0.5);
        let mut res: Res = vec![Ok(0.0); n];
        let t = three(
            n,
            path_length_difference,
            path_length_difference_batch,
            [&a, &b, &c],
            &mut res,
        );
        row(&mut out, "path_length_difference", n, t);
        let t = three(
            n,
            specular_cos_angle,
            specular_cos_angle_batch,
            [&a, &b, &c],
            &mut res,
        );
        row(&mut out, "specular_cos_angle", n, t);

        let loop_t = time(n, || {
            for ((o, &x), &y) in res.iter_mut().zip(&a).zip(&c) {
                *o = fresnel_number(black_box(x), black_box(y));
            }
        });
        force_scalar_kernel(true);
        let s = time(n, || {
            let _ = fresnel_number_batch(black_box(&a), &c, &mut res);
        });
        force_scalar_kernel(false);
        let v = time(n, || {
            let _ = fresnel_number_batch(black_box(&a), &c, &mut res);
        });
        row(&mut out, "fresnel_number", n, [loop_t, s, v]);
    }
}
