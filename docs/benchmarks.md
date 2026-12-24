# Benchmarks of the batch functions

The batch functions are `path_length_difference_batch`, `specular_cos_angle_batch` and
`fresnel_number_batch`. This document shows the time of each one for 64, 1,000 and 100,000 elements.

Each time is in nanoseconds per element (lower is better). Three ways are measured:

- `scalar loop`: a loop over the scalar function.
- `batch scalar`: the batch function with the scalar kernel.
- `batch simd`: the batch function with the kernel that the run-time check chooses (AVX2 here).

## Setup

- Processor family: Intel Xeon (Broadwell generation), with AVX2.
- Compiler: rustc 1.100.1 (20ddd0171 2026-11-25), `cargo bench` profile.
- Input: `f64` values. Each number is the best of five runs.

## Command

```sh
cargo bench --features simd --bench batch
```

## Results

| function | n | scalar loop ns | batch scalar ns | batch simd ns |
|---|---|---|---|---|
| path_length_difference | 64 | 52.10 | 51.10 | 47.73 |
| specular_cos_angle | 64 | 34.26 | 32.76 | 31.86 |
| fresnel_number | 64 | 6.68 | 6.48 | 10.21 |
| path_length_difference | 1000 | 40.12 | 48.67 | 45.27 |
| specular_cos_angle | 1000 | 31.47 | 25.65 | 33.65 |
| fresnel_number | 1000 | 7.91 | 6.93 | 11.26 |
| path_length_difference | 100000 | 52.72 | 52.60 | 49.77 |
| specular_cos_angle | 100000 | 35.42 | 37.21 | 34.78 |
| fresnel_number | 100000 | 9.71 | 6.39 | 10.82 |

## Reading the table

- The gain is small. The two functions with `hypot` use the scalar kernel in the SIMD build.
  `libm` has no vector `hypot` with the same bits. Their differences are within the noise of the run.
- `fresnel_number_batch` with the AVX2 kernel is slower than the scalar kernel here. The scalar
  code is already fast, and the vector kernel has extra checks to keep the same bits.
- The runs are short and the numbers move by some percent from run to run. Repeat the command on
  your own processor before you decide.
- Results do not change with the kernel. Each lane has the same bits as the scalar function.

## Plain calls

The time of one call of the 3 most used scalar functions, with `f64` input, before any change for
uncertain numbers. Method: a loop of 200,000 calls with inputs that change a little from call to call
(`black_box` on each input), and the best of five runs. Compiler: `cargo bench` profile.

```sh
cargo bench --bench plain_calls
```

| function | ns per call |
|---|---|
| attenuation_coefficient | 222.54 |
| point_source_level | 42.19 |
| specular_cos_angle | 22.02 |
