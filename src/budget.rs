//! The combination equations of the ISO 9613-2 method: the level at the receiver from the
//! sound power level and the attenuation terms, the meteorological correction, the
//! A-weighted level from band levels, and the alternative ground attenuation. Every value of
//! a table of the standard is a caller input.
//!
//! Status: planned. Row `ISO-9613-2-COMBINATION-EQUATIONS` writes this module and its test
//! file `tests/budget.rs`, and sets `status: implemented` in `spec/budget.yaml`. Nothing else
//! is in this file yet.
//!
//! Functions to write (keep each signature exactly; the spec file holds the formula, the
//! input rules, the citations and the routes):
//!
//! ```text
//! pub fn receiver_level<T: Float>(sound_power_level: T, directivity_correction: T, attenuations: &[T]) -> Result<T, Error>
//! pub fn meteorological_correction<T: Float>(c0: T, source_height: T, receiver_height: T, distance: T) -> Result<T, Error>
//! pub fn a_weighted_level<T: Float>(band_levels: &[T], a_corrections: &[T]) -> Result<T, Error>
//! pub fn ground_attenuation_alternative<T: Float>(mean_height: T, distance: T) -> Result<T, Error>
//! ```
//!
//! Levels and attenuations in decibels, heights and distances in metres:
//!
//! ```text
//! L    = Lw + Dc - (A1 + A2 + ...)                      (the caller lists the terms)
//! Cmet = 0 for dp <= 10 (hs + hr), else C0 (1 - 10 (hs + hr) / dp)
//! LA   = 10 log10(sum of 10^((L_j + A_j) / 10))         (A_j: the caller's band corrections)
//! Agr  = 4.8 - (2 hm / d) (17 + 300 / d), and 0 where this is negative
//! ```
//!
//! `C0` and the A corrections of the bands are values that the caller takes from the standards;
//! the crate holds no table. The equations of ISO 9613-2 were not read in the seed session
//! (`read: none` in the spec); the owner decides on their check against the standard.
//!
//! Inputs, checked first in the order of the arguments: levels and corrections finite
//! (`crate::error::check_finite`), else `Error::InvalidInput` with the name of the argument
//! (`"attenuations"` for any value of the slice; an empty slice is valid); `c0`,
//! `source_height`, `receiver_height` and `mean_height` finite and at least 0
//! (`check_non_negative`); `distance` finite and greater than 0 (`check_positive`);
//! `band_levels` not empty with finite values, else `"band_levels"`; `a_corrections` with
//! finite values and the same length as `band_levels`, else `"a_corrections"`. A result that
//! is not finite gives `Error::NoValue`.
//!
//! Method (keep the operation order: the tolerance factors of the fixture rows were measured
//! for it, `tools/oracle/mirror.py`):
//!
//! ```text
//! receiver_level:   s = 0;  for each a in slice order: s = s + a;   (lw + dc) - s
//! meteorological_correction:  m = 10 (hs + hr);  dp <= m: 0;  else c0 (1 - m / dp)
//! a_weighted_level: v_j = L_j + A_j;  m = largest v_j;
//!                   s = 0;  for each j in order: s = s + exp10((v_j - m) / 10);  m + 10 log10(s)
//! ground_attenuation_alternative:  g = 4.8 - ((2 hm) / d) (17 + 300 / d);  g > 0: g;  else 0
//! ```
//!
//! The textbook energy sum overflows for the fixture levels of 3500 dB (f64) and 380 dB (f32).
