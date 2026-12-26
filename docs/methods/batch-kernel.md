# Methods: batch kernel (src/batch/kernel.rs)

## force_scalar_kernel

A test hook. `force_scalar_kernel(true)` makes the batch functions use the scalar kernel; `false` lets the run-time
check choose. Without the feature `simd` (or off x86_64 and aarch64, or without std) the call does nothing. It changes no
result, only the kernel.

## batch_kernel

Returns the name of the kernel in use: `"avx2"` with the feature `simd` on a processor that has AVX2 (std build, x86_64),
else `"scalar"`. It reads the run-time selection; it does no calculation on data.
