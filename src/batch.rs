//! Batch functions: slices in, a slice of results out. Lane `i` of the output has the same bits,
//! or the same [`Error`], as the scalar function called with element `i` of each input.
//!
//! The functions work in chunks of at most 64 lanes and allocate nothing. A wrong length gives a
//! [`BatchError`] and writes nothing. [`batch_kernel`] names the kernel in use.
//!
//! Chosen: `path_length_difference` (hypot, add, multiply, divide), `specular_cos_angle` (hypot,
//! divide) and `fresnel_number` (multiply, divide). Left out: the functions whose time is in
//! `log10`, `atan`, `exp` or `pow`, and the functions that reduce a slice.
//!
//! With the feature `simd` on `x86_64` (std), `fresnel_number_batch` runs an AVX2 kernel. The two
//! functions with `hypot` stay scalar: the `hypot` of `libm` has no vector form with the same bits.

use core::fmt;

use crate::barrier::fresnel_number;
use crate::ground::{path_length_difference, specular_cos_angle};
use crate::{Error, Float};

mod kernel;
use kernel::{CHUNK, fresnel_lanes, lanes3};
pub use kernel::{batch_kernel, force_scalar_kernel};

/// A batch call with input and output slices of different lengths.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
#[non_exhaustive]
pub enum BatchError {
    /// An input slice and the output slice differ in length.
    LengthMismatch {
        /// The length of the output slice.
        expected: usize,
        /// The length of the input slice that differs.
        found: usize,
    },
}

impl fmt::Display for BatchError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        match self {
            Self::LengthMismatch { expected, found } => {
                write!(f, "length mismatch: expected {expected}, found {found}")
            }
        }
    }
}

impl core::error::Error for BatchError {}

fn same(expected: usize, found: usize) -> Result<(), BatchError> {
    if expected == found {
        Ok(())
    } else {
        Err(BatchError::LengthMismatch { expected, found })
    }
}

fn run3<T: Float>(
    f: fn(T, T, T) -> Result<T, Error>,
    a: &[T],
    b: &[T],
    c: &[T],
    out: &mut [Result<T, Error>],
) -> Result<(), BatchError> {
    same(out.len(), a.len())?;
    same(out.len(), b.len())?;
    same(out.len(), c.len())?;
    let chunks = out
        .chunks_mut(CHUNK)
        .zip(a.chunks(CHUNK))
        .zip(b.chunks(CHUNK))
        .zip(c.chunks(CHUNK));
    for (((o, x), y), z) in chunks {
        lanes3(f, x, y, z, o);
    }
    Ok(())
}

/// Finds reflected-minus-direct path lengths for many geometries. Use it to fill a result slice in one call.
/// [`path_length_difference`] for many inputs.
///
/// # How it fits
/// Applies [`crate::path_length_difference`] separately to each lane.
/// Read about [Wave interference](https://en.wikipedia.org/wiki/Wave_interference).
///
/// # Errors
/// Returns [`BatchError::LengthMismatch`] if a length differs from `out.len()`; nothing is
/// written then. Each lane holds the result or the [`Error`] of the scalar function.
///
/// # Example
/// ```
/// use ricemath_outdoor_sound::batch::path_length_difference_batch;
/// let mut out = [Ok(1.0_f64); 2];
/// path_length_difference_batch(&[0.0, 2.0], &[1.0, 1.5], &[10.0, 100.0], &mut out)?;
/// assert_eq!(out[0], Ok(0.0));
/// # Ok::<(), ricemath_outdoor_sound::batch::BatchError>(())
/// ```
pub fn path_length_difference_batch<F: Float>(
    source_height: &[F],
    receiver_height: &[F],
    distance: &[F],
    out: &mut [Result<F, Error>],
) -> Result<(), BatchError> {
    run3(
        path_length_difference,
        source_height,
        receiver_height,
        distance,
        out,
    )
}

/// Finds ground-reflection angle factors for many geometries. Use it to prepare a group of incidence angles.
/// [`specular_cos_angle`] for many inputs.
///
/// # How it fits
/// Applies [`crate::specular_cos_angle`] separately to each lane.
/// Read about [Specular reflection](https://en.wikipedia.org/wiki/Specular_reflection).
///
/// # Errors
/// Returns [`BatchError::LengthMismatch`] if a length differs from `out.len()`; nothing is
/// written then. Each lane holds the result or the [`Error`] of the scalar function.
///
/// # Example
/// ```
/// use ricemath_outdoor_sound::batch::specular_cos_angle_batch;
/// let mut out = [Ok(0.0_f64); 1];
/// specular_cos_angle_batch(&[1.0], &[2.0], &[4.0], &mut out)?;
/// assert!(out[0].is_ok());
/// # Ok::<(), ricemath_outdoor_sound::batch::BatchError>(())
/// ```
pub fn specular_cos_angle_batch<F: Float>(
    source_height: &[F],
    receiver_height: &[F],
    distance: &[F],
    out: &mut [Result<F, Error>],
) -> Result<(), BatchError> {
    run3(
        specular_cos_angle,
        source_height,
        receiver_height,
        distance,
        out,
    )
}

/// Compares extra paths with wavelengths for many cases. Use it to prepare a group of barrier estimates.
/// [`fresnel_number`] for many inputs.
///
/// # How it fits
/// Applies [`crate::fresnel_number`] separately to each lane.
/// Read about [Fresnel number](https://en.wikipedia.org/wiki/Fresnel_number).
///
/// # Errors
/// Returns [`BatchError::LengthMismatch`] if a length differs from `out.len()`; nothing is
/// written then. Each lane holds the result or the [`Error`] of the scalar function.
///
/// # Example
/// ```
/// use ricemath_outdoor_sound::batch::fresnel_number_batch;
/// let mut out = [Ok(0.0_f64); 1];
/// fresnel_number_batch(&[1.0], &[2.0], &mut out)?;
/// assert_eq!(out[0], Ok(1.0));
/// # Ok::<(), ricemath_outdoor_sound::batch::BatchError>(())
/// ```
pub fn fresnel_number_batch<F: Float>(
    path_difference: &[F],
    wavelength: &[F],
    out: &mut [Result<F, Error>],
) -> Result<(), BatchError> {
    same(out.len(), path_difference.len())?;
    same(out.len(), wavelength.len())?;
    let chunks = out
        .chunks_mut(CHUNK)
        .zip(path_difference.chunks(CHUNK))
        .zip(wavelength.chunks(CHUNK));
    for ((o, x), y) in chunks {
        fresnel_lanes(fresnel_number, x, y, o);
    }
    Ok(())
}

#[rustfmt::skip]
#[path = "generated/batch.rs"]
mod forms;
pub use forms::*;
