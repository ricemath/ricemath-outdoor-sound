//! Time per call of the 3 most used scalar functions, without a benchmark crate.
//!
//! Run: `cargo bench --bench plain_calls`. It prints a Markdown table: nanoseconds per call (best of
//! five runs) for `f64` input.

use core::hint::black_box;
use std::io::Write;
use std::time::Instant;

use ricemath_outdoor_sound::{attenuation_coefficient, point_source_level, specular_cos_angle};

const CALLS: u32 = 200_000;

/// Nanoseconds per call of the best of five runs of `f`.
fn time(mut f: impl FnMut(f64) -> f64) -> f64 {
    let mut best = f64::MAX;
    for _ in 0..5 {
        let start = Instant::now();
        let mut sink = 0.0;
        for i in 0..CALLS {
            sink += f(f64::from(i % 97));
        }
        black_box(sink);
        best = best.min(start.elapsed().as_secs_f64() * 1e9 / f64::from(CALLS));
    }
    best
}

fn main() {
    let attenuation = time(|x| {
        attenuation_coefficient(
            black_box(1000.0 + x),
            black_box(293.15),
            black_box(50.0),
            black_box(101.325),
        )
        .unwrap_or(0.0)
    });
    let point = time(|x| {
        point_source_level(black_box(100.0), black_box(1.0), black_box(50.0 + x)).unwrap_or(0.0)
    });
    let cosine = time(|x| {
        specular_cos_angle(black_box(2.0), black_box(1.5), black_box(50.0 + x)).unwrap_or(0.0)
    });
    let mut out = std::io::stdout().lock();
    writeln!(out, "| function | ns per call |").unwrap_or_default();
    writeln!(out, "|---|---|").unwrap_or_default();
    writeln!(out, "| attenuation_coefficient | {attenuation:.2} |").unwrap_or_default();
    writeln!(out, "| point_source_level | {point:.2} |").unwrap_or_default();
    writeln!(out, "| specular_cos_angle | {cosine:.2} |").unwrap_or_default();
}
