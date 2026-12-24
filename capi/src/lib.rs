//! C boundary for outdoor sound propagation. Errors carry no stored state.
#![cfg_attr(not(feature = "std"), no_std)]
use core::ffi::c_char;
use ricemath_outdoor_sound::Error;
#[cfg(all(not(feature = "std"), target_os = "none"))]
#[panic_handler]
fn panic(_: &core::panic::PanicInfo<'_>) -> ! {
    loop {
        core::hint::spin_loop();
    }
}
mod uncertain;
pub use uncertain::*;
/// Success.
pub const RM_OUTDOORSOUND_OK: i32 = 0;
/// A core `Error::InvalidInput`.
pub const RM_OUTDOORSOUND_INVALID_INPUT: i32 = 1;
/// A core `Error::NoValue`.
pub const RM_OUTDOORSOUND_NO_VALUE: i32 = 2;
/// A required pointer is null.
pub const RM_OUTDOORSOUND_NULL_POINTER: i32 = 3;
/// An internal panic was caught.
pub const RM_OUTDOORSOUND_PANIC: i32 = 4;
/// An unrecognized core error.
pub const RM_OUTDOORSOUND_UNKNOWN_ERROR: i32 = 5;
/// The expected count is present.
pub const RM_OUTDOORSOUND_DETAIL_EXPECTED: u32 = 1;
/// The found count is present.
pub const RM_OUTDOORSOUND_DETAIL_FOUND: u32 = 2;
/// The index is present.
pub const RM_OUTDOORSOUND_DETAIL_INDEX: u32 = 4;
/// The expected value is present.
pub const RM_OUTDOORSOUND_DETAIL_EXPECTED_VALUE: u32 = 8;
/// The found value is present.
pub const RM_OUTDOORSOUND_DETAIL_FOUND_VALUE: u32 = 16;
/// Optional failure details, with zero-terminated UTF-8 text.
#[repr(C)]
#[derive(Debug)]
pub struct RmOutdoorsoundErrorDetail {
    /// Full return code.
    pub code: i32,
    /// Presence bits for numeric fields.
    pub set: u32,
    /// Expected count.
    pub expected: u64,
    /// Actual count.
    pub found: u64,
    /// Failing element index.
    pub index: u64,
    /// Expected numeric value.
    pub expected_value: f64,
    /// Actual numeric value.
    pub found_value: f64,
    /// Argument name.
    pub field: [c_char; 32],
    /// Failure explanation.
    pub reason: [c_char; 128],
}
#[rustfmt::skip]
impl Default for RmOutdoorsoundErrorDetail {
    fn default() -> Self {
        Self { code: 0, set: 0, expected: 0, found: 0, index: 0,
            expected_value: 0.0, found_value: 0.0, field: [0; 32], reason: [0; 128] }
    }
}
/// A complex number as two consecutive floats: real part, then imaginary part.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmOutdoorsoundComplex<T> {
    /// Real part.
    pub re: T,
    /// Imaginary part.
    pub im: T,
}
impl<T> From<ricemath_outdoor_sound::Complex<T>> for RmOutdoorsoundComplex<T> {
    fn from(z: ricemath_outdoor_sound::Complex<T>) -> Self {
        Self { re: z.re, im: z.im }
    }
}
/// A failure ready to cross the C boundary.
#[derive(Debug)]
pub struct Fault {
    code: i32,
    field: &'static str,
    reason: &'static str,
}
fn text<const N: usize>(s: &str) -> [c_char; N] {
    let mut out = [0; N];
    let mut end = s.len().min(N.saturating_sub(1));
    while !s.is_char_boundary(end) {
        end -= 1;
    }
    for (slot, byte) in out.iter_mut().zip(s.bytes().take(end)) {
        *slot = c_char::from_ne_bytes([byte]);
    }
    out
}
impl Fault {
    /// Build one detail value; absent numeric fields are zero.
    #[must_use]
    pub fn detail(&self) -> RmOutdoorsoundErrorDetail {
        RmOutdoorsoundErrorDetail {
            code: self.code,
            field: text(self.field),
            reason: text(self.reason),
            ..Default::default()
        }
    }
}
fn positioned(kind: i32, position: usize) -> i32 {
    i32::try_from(position)
        .ok()
        .and_then(|p| p.checked_add(1))
        .and_then(|p| p.checked_mul(256))
        .and_then(|p| p.checked_add(kind))
        .unwrap_or(kind)
}
/// Map core argument names to C parameter positions.
#[must_use]
pub fn fault_of(e: &Error, params: &[&[&str]]) -> Fault {
    match *e {
        Error::InvalidInput { name, reason } => Fault {
            code: params
                .iter()
                .position(|names| names.contains(&name))
                .map_or(RM_OUTDOORSOUND_INVALID_INPUT, |p| {
                    positioned(RM_OUTDOORSOUND_INVALID_INPUT, p)
                }),
            field: name,
            reason,
        },
        Error::NoValue { reason } => Fault {
            code: RM_OUTDOORSOUND_NO_VALUE,
            field: "",
            reason,
        },
        _ => Fault {
            code: RM_OUTDOORSOUND_UNKNOWN_ERROR,
            field: "",
            reason: "unknown error",
        },
    }
}
/// Encode the error kind and, when known, its C parameter position.
#[must_use]
pub fn error_code(e: &Error, params: &[&[&str]]) -> i32 {
    fault_of(e, params).code
}
fn run<T>(
    checks: &[(bool, &'static str)],
    params: &[&[&str]],
    call: impl FnOnce() -> Result<T, Error>,
) -> Result<T, Fault> {
    if let Some((position, (_, name))) = checks.iter().enumerate().find(|(_, (null, _))| *null) {
        return Err(Fault {
            code: positioned(RM_OUTDOORSOUND_NULL_POINTER, position),
            field: name,
            reason: "the pointer is null",
        });
    }
    #[cfg(feature = "std")]
    let result =
        std::panic::catch_unwind(core::panic::AssertUnwindSafe(call)).map_err(|_| Fault {
            code: RM_OUTDOORSOUND_PANIC,
            field: "",
            reason: "the library had an internal error",
        })?;
    #[cfg(not(feature = "std"))]
    let result = call();
    result.map_err(|e| fault_of(&e, params))
}
unsafe fn put<T>(out: *mut T, result: Result<T, Fault>) -> Result<(), Fault> {
    result.map(|value| {
        // SAFETY: the boundary caller supplies a valid writable output, checked for null by run.
        unsafe {
            out.write(value);
        }
    })
}
unsafe fn finish(result: Result<(), Fault>, detail: *mut RmOutdoorsoundErrorDetail) -> i32 {
    let value = result
        .err()
        .map_or_else(RmOutdoorsoundErrorDetail::default, |fault| fault.detail());
    let code = value.code;
    if !detail.is_null() {
        // SAFETY: the boundary caller supplies a writable, aligned detail object or null.
        unsafe {
            detail.write(value);
        }
    }
    code
}
/// C argument rules: `f64` is `double`; generic floats have an `f32`/`float` twin.
/// Integers retain width: `u64`/`uint64_t`, `i64`/`int64_t`, `usize`/`size_t`,
/// `u32`/`uint32_t`. A `bool` is `int32_t` (0 or 1). A slice is a pointer and
/// `size_t` length, with a non-null pointer even when empty. A point points to
/// two consecutive floats. Result structs are `#[repr(C)]` mirrors converted
/// with `From`; an `Option` result has a value and `int32_t` flag. A `Vec`
/// result uses a caller buffer, capacity and written count. Callbacks are C
/// function pointers with `void *ctx`; enums without data are `int32_t` codes.
/// Outputs come last, followed by optional error detail.
#[rustfmt::skip]
macro_rules! abi {
    ($t:ty, real) => { $t };
    ($t:ty, output) => { *mut $t };
    ($t:ty, complex_output) => { *mut RmOutdoorsoundComplex<$t> };
    ($t:ty, point) => { *const $t };
    ($t:ty, slice) => { *const $t };
    ($t:ty, length) => { usize };
    (@point $p:ident) => {{
        // SAFETY: run checked for null; the caller supplies two aligned readable floats.
        unsafe { $p.cast::<[_; 2]>().read() }
    }};
    (@slice $p:ident, $len:ident) => {{
        // SAFETY: run checked for null; the caller supplies a valid aligned slice of this length.
        unsafe { core::slice::from_raw_parts($p, $len) }
    }};
    (@put $p:ident, output, $result:ident) => {{
        // SAFETY: run checked the pointer for null; the caller guarantees writable storage.
        unsafe { put($p, $result) }
    }};
    (@put $p:ident, complex_output, $result:ident) => {{
        // SAFETY: run checked the pointer for null; the caller guarantees writable storage.
        unsafe { put($p, $result) }
    }};
    (@put $p:ident, $kind:ident, $result:ident) => { $result };
}
#[rustfmt::skip]
macro_rules! null {
    ($p:ident, real) => { false };
    ($p:ident, output) => { $p.is_null() };
    ($p:ident, complex_output) => { $p.is_null() };
    ($p:ident, point) => { $p.is_null() };
    ($p:ident, slice) => { $p.is_null() };
    ($p:ident, length) => { false };
}
#[rustfmt::skip]
macro_rules! names {
    ($p:ident, real) => { &[stringify!($p)] };
    ($p:ident, point) => { &[stringify!($p)] };
    ($p:ident, slice) => { &[stringify!($p)] };
    ($p:ident, length) => { &[] };
    ($p:ident, output) => { &[] };
    ($p:ident, complex_output) => { &[] };
}
macro_rules! export {
    ($doc:literal, $f64:ident, $f32:ident, ($($p:ident: $kind:ident),*), $body:expr) => {
        export!(@one $doc, $f64, f64, ($($p: $kind),*), $body);
        export!(@one $doc, $f32, f32, ($($p: $kind),*), $body);
    };
    (@one $doc:literal, $name:ident, $t:ty, ($($p:ident: $kind:ident),*), $body:expr) => {
        #[doc = $doc]
        ///
        /// # Safety
        /// Input points must address two aligned readable floats. Input slices must
        /// address their stated number of aligned readable floats in one allocation;
        /// their total size must not exceed `isize::MAX`. Empty slices must be non-null.
        /// Non-null outputs must be aligned and valid for writes of their types.
        /// Output objects and detail must not overlap. Detail may be null.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $name($($p: abi!($t, $kind),)* detail: *mut RmOutdoorsoundErrorDetail) -> i32 {
            let result = run(&[$((null!($p, $kind), stringify!($p))),*], &[$(names!($p, $kind)),*], || $body);
            $(let result = abi!(@put $p, $kind, result);)*
            // SAFETY: the caller guarantees detail is writable or null and separate from outputs.
            unsafe { finish(result, detail) }
        }
    };
}
/// Extract the low-byte error kind.
#[must_use]
#[unsafe(no_mangle)]
pub extern "C" fn rm_outdoorsound_error_kind(code: i32) -> i32 {
    code & 255
}
/// Return a static, zero-terminated kind name.
#[must_use]
#[unsafe(no_mangle)]
pub extern "C" fn rm_outdoorsound_error_kind_name(code: i32) -> *const c_char {
    match rm_outdoorsound_error_kind(code) {
        0 => c"ok",
        1 => c"invalid_input",
        2 => c"no_value",
        3 => c"null_pointer",
        4 => c"panic",
        5 => c"unknown_error",
        6 => c"bad_std_dev",
        7 => c"bad_correlation",
        8 => c"unavailable",
        _ => c"unknown",
    }
    .as_ptr()
}
const fn version_bytes<const N: usize>() -> [u8; N] {
    let mut out = [0; N];
    let mut source = ricemath_outdoor_sound::VERSION.as_bytes();
    let mut target: &mut [u8] = &mut out;
    while let ([byte, rest @ ..], [slot, tail @ ..]) = (source, target) {
        *slot = *byte;
        source = rest;
        target = tail;
    }
    out
}
static VERSION: [u8; ricemath_outdoor_sound::VERSION.len() + 1] = version_bytes();
/// Return the static, zero-terminated core version.
#[must_use]
#[unsafe(no_mangle)]
pub extern "C" fn rm_outdoorsound_version() -> *const c_char {
    VERSION.as_ptr().cast()
}
export!("Saturation pressure ratio at temperature in kelvin.", rm_outdoorsound_saturation_pressure_ratio, rm_outdoorsound_saturation_pressure_ratio_f32, (temperature: real, out: output), ricemath_outdoor_sound::saturation_pressure_ratio(temperature));
export!("Water vapour molar concentration in percent.", rm_outdoorsound_molar_concentration_water_vapour, rm_outdoorsound_molar_concentration_water_vapour_f32, (relative_humidity: real, temperature: real, pressure: real, out: output), ricemath_outdoor_sound::molar_concentration_water_vapour(relative_humidity, temperature, pressure));
export!("Oxygen relaxation frequency in hertz.", rm_outdoorsound_relaxation_frequency_oxygen, rm_outdoorsound_relaxation_frequency_oxygen_f32, (molar_concentration: real, pressure: real, out: output), ricemath_outdoor_sound::relaxation_frequency_oxygen(molar_concentration, pressure));
export!("Nitrogen relaxation frequency in hertz.", rm_outdoorsound_relaxation_frequency_nitrogen, rm_outdoorsound_relaxation_frequency_nitrogen_f32, (molar_concentration: real, temperature: real, pressure: real, out: output), ricemath_outdoor_sound::relaxation_frequency_nitrogen(molar_concentration, temperature, pressure));
export!("Atmospheric attenuation coefficient in dB/m.", rm_outdoorsound_attenuation_coefficient, rm_outdoorsound_attenuation_coefficient_f32, (frequency: real, temperature: real, relative_humidity: real, pressure: real, out: output), ricemath_outdoor_sound::attenuation_coefficient(frequency, temperature, relative_humidity, pressure));
export!("Signed path difference over a thin barrier edge.", rm_outdoorsound_barrier_path_difference, rm_outdoorsound_barrier_path_difference_f32, (source: point, edge: point, receiver: point, out: output), ricemath_outdoor_sound::barrier_path_difference(abi!(@point source), abi!(@point edge), abi!(@point receiver)));
export!("Dimensionless Fresnel number.", rm_outdoorsound_fresnel_number, rm_outdoorsound_fresnel_number_f32, (path_difference: real, wavelength: real, out: output), ricemath_outdoor_sound::fresnel_number(path_difference, wavelength));
export!("Barrier attenuation with caller coefficients in decibels.", rm_outdoorsound_barrier_attenuation, rm_outdoorsound_barrier_attenuation_f32, (path_difference: real, wavelength: real, c2: real, c3: real, meteorological_factor: real, out: output), ricemath_outdoor_sound::barrier_attenuation(path_difference, wavelength, c2, c3, meteorological_factor));
export!("Kurze-Anderson attenuation in decibels.", rm_outdoorsound_kurze_anderson_attenuation, rm_outdoorsound_kurze_anderson_attenuation_f32, (fresnel_number: real, out: output), ricemath_outdoor_sound::kurze_anderson_attenuation(fresnel_number));
export!("Receiver level in decibels.", rm_outdoorsound_receiver_level, rm_outdoorsound_receiver_level_f32, (sound_power_level: real, directivity_correction: real, attenuations: slice, attenuations_len: length, out: output), ricemath_outdoor_sound::receiver_level(sound_power_level, directivity_correction, abi!(@slice attenuations, attenuations_len)));
export!("Meteorological correction in decibels.", rm_outdoorsound_meteorological_correction, rm_outdoorsound_meteorological_correction_f32, (c0: real, source_height: real, receiver_height: real, distance: real, out: output), ricemath_outdoor_sound::meteorological_correction(c0, source_height, receiver_height, distance));
export!("A-weighted band energy sum in decibels.", rm_outdoorsound_a_weighted_level, rm_outdoorsound_a_weighted_level_f32, (band_levels: slice, band_levels_len: length, a_corrections: slice, a_corrections_len: length, out: output), ricemath_outdoor_sound::a_weighted_level(abi!(@slice band_levels, band_levels_len), abi!(@slice a_corrections, a_corrections_len)));
export!("Alternative ground attenuation in decibels.", rm_outdoorsound_ground_attenuation_alternative, rm_outdoorsound_ground_attenuation_alternative_f32, (mean_height: real, distance: real, out: output), ricemath_outdoor_sound::ground_attenuation_alternative(mean_height, distance));
export!("Path length difference of the reflected ray in metres.", rm_outdoorsound_path_length_difference, rm_outdoorsound_path_length_difference_f32, (source_height: real, receiver_height: real, distance: real, out: output), ricemath_outdoor_sound::path_length_difference(source_height, receiver_height, distance));
export!("Cosine of the specular grazing angle.", rm_outdoorsound_specular_cos_angle, rm_outdoorsound_specular_cos_angle_f32, (source_height: real, receiver_height: real, distance: real, out: output), ricemath_outdoor_sound::specular_cos_angle(source_height, receiver_height, distance));
export!("Two-ray excess attenuation in decibels; reflection is real part then imaginary part.", rm_outdoorsound_two_ray_excess_attenuation, rm_outdoorsound_two_ray_excess_attenuation_f32, (source_height: real, receiver_height: real, distance: real, wavenumber: real, reflection: point, out: output), { let [re, im] = abi!(@point reflection); ricemath_outdoor_sound::two_ray_excess_attenuation(source_height, receiver_height, distance, wavenumber, ricemath_outdoor_sound::Complex::new(re, im)) });
export!("Delany-Bazley normalised impedance.", rm_outdoorsound_delany_bazley_impedance, rm_outdoorsound_delany_bazley_impedance_f32, (frequency: real, flow_resistivity: real, out: complex_output), ricemath_outdoor_sound::delany_bazley_impedance(frequency, flow_resistivity).map(RmOutdoorsoundComplex::from));
export!("Plane-wave reflection coefficient; impedance is real part then imaginary part.", rm_outdoorsound_plane_wave_reflection_coefficient, rm_outdoorsound_plane_wave_reflection_coefficient_f32, (impedance: point, cos_angle: real, out: complex_output), { let [re, im] = abi!(@point impedance); ricemath_outdoor_sound::plane_wave_reflection_coefficient(ricemath_outdoor_sound::Complex::new(re, im), cos_angle).map(RmOutdoorsoundComplex::from) });
export!("Ray radius of curvature in metres.", rm_outdoorsound_ray_radius_of_curvature, rm_outdoorsound_ray_radius_of_curvature_f32, (sound_speed: real, gradient: real, launch_angle: real, out: output), ricemath_outdoor_sound::ray_radius_of_curvature(sound_speed, gradient, launch_angle));
export!("Ray height in metres.", rm_outdoorsound_ray_height, rm_outdoorsound_ray_height_f32, (sound_speed: real, gradient: real, launch_angle: real, distance: real, out: output), ricemath_outdoor_sound::ray_height(sound_speed, gradient, launch_angle, distance));
export!("Shadow zone distance in metres.", rm_outdoorsound_shadow_zone_distance, rm_outdoorsound_shadow_zone_distance_f32, (source_height: real, receiver_height: real, sound_speed: real, gradient: real, out: output), ricemath_outdoor_sound::shadow_zone_distance(source_height, receiver_height, sound_speed, gradient));
export!("Point source sound level in decibels.", rm_outdoorsound_point_source_level, rm_outdoorsound_point_source_level_f32, (sound_power_level: real, directivity_factor: real, distance: real, out: output), ricemath_outdoor_sound::point_source_level(sound_power_level, directivity_factor, distance));
export!("Geometric divergence between two distances in decibels.", rm_outdoorsound_divergence_between, rm_outdoorsound_divergence_between_f32, (reference_distance: real, distance: real, out: output), ricemath_outdoor_sound::divergence_between(reference_distance, distance));
export!("Infinite line source level in decibels.", rm_outdoorsound_line_source_level, rm_outdoorsound_line_source_level_f32, (sound_power_level: real, distance: real, out: output), ricemath_outdoor_sound::line_source_level(sound_power_level, distance));
export!("Finite line source level in decibels.", rm_outdoorsound_finite_line_source_level, rm_outdoorsound_finite_line_source_level_f32, (sound_power_level: real, distance: real, start: real, end: real, out: output), ricemath_outdoor_sound::finite_line_source_level(sound_power_level, distance, start, end));
#[cfg(test)]
#[rustfmt::skip]
mod tests {
    use super::*;
    use core::mem::{offset_of, size_of};
    use core::ptr;
    macro_rules! boundary_test {
        ($test:ident, $float:ty, $call:ident, $fixtures:literal) => {
            #[test]
            fn $test() {
                let row = include_str!($fixtures).lines()
                    .find(|line| line.starts_with("saturation_pressure_ratio\t-\t"))
                    .expect("saturation fixture");
                let temperature: $float = row.split('\t').nth(2).expect("input")
                    .parse().expect("number");
                let mut out: $float = -9.0;
                let mut detail = Fault { code: 99, field: "old", reason: "old" }.detail();
                let expected = ricemath_outdoor_sound::saturation_pressure_ratio(temperature)
                    .expect("core").to_bits();
                // SAFETY: both output pointers refer to writable, separate objects.
                let code = unsafe { $call(temperature, &raw mut out, &raw mut detail) };
                assert_eq!(code, RM_OUTDOORSOUND_OK);
                assert_eq!(out.to_bits(), expected);
                assert_eq!(detail.code, 0);
                assert_eq!(detail.field, [0; 32]);
                assert_eq!(detail.reason, [0; 128]);
                assert_eq!((detail.set, detail.expected, detail.found, detail.index), (0, 0, 0, 0));
                let values = (detail.expected_value.to_bits(), detail.found_value.to_bits());
                assert_eq!(values, (0, 0));
                // SAFETY: both output pointers refer to writable, separate objects.
                let code = unsafe { $call(0.0, &raw mut out, &raw mut detail) };
                assert_eq!(code, 257);
                assert_eq!(detail.code, code);
                assert_eq!(detail.field, text("temperature"));
                assert_eq!(detail.reason, text("must be greater than 0"));
                assert_eq!(out.to_bits(), expected);
                // SAFETY: null is permitted for detail; out is writable.
                assert_eq!(unsafe { $call(0.0, &raw mut out, ptr::null_mut()) }, code);
                // SAFETY: null outputs are checked before use; detail is writable.
                assert_eq!(unsafe { $call(0.0, ptr::null_mut(), &raw mut detail) }, 515);
                assert_eq!(detail.field, text("out"));
                assert_eq!(detail.reason, text("the pointer is null"));
                // SAFETY: both null pointers are handled by the boundary.
                assert_eq!(unsafe { $call(temperature, ptr::null_mut(), ptr::null_mut()) }, 515);
            }
        };
    }
    boundary_test!(boundary_f64, f64, rm_outdoorsound_saturation_pressure_ratio,
        "../../tests/fixtures/values.tsv");
    boundary_test!(boundary_f32, f32, rm_outdoorsound_saturation_pressure_ratio_f32,
        "../../tests/fixtures/values_f32.tsv");
    #[test]
    fn shared_errors_and_text() {
        let error = Error::InvalidInput { name: "core_name", reason: "bad" };
        assert_eq!(error_code(&error, &[&[], &["alias", "core_name"]]), 513);
        assert_eq!(error_code(&error, &[]), 1);
        assert_eq!(error_code(&Error::NoValue { reason: "none" }, &[]), 2);
        let utf8 = [c_char::from_ne_bytes([0xc3]), c_char::from_ne_bytes([0xa9]), 0, 0];
        assert_eq!(text::<4>("éé"), utf8);
        let failed = run::<()>(&[(false, "a"), (true, "b"), (true, "c")], &[], || Ok(()));
        assert_eq!(failed.expect_err("null").field, "b");
        for (code, name) in [(0, c"ok"), (257, c"invalid_input"), (2, c"no_value"),
            (515, c"null_pointer"), (4, c"panic"), (5, c"unknown_error"), (255, c"unknown")] {
            assert_eq!(rm_outdoorsound_error_kind(code), code & 255);
            // SAFETY: the query always returns a static zero-terminated string.
            let actual = unsafe { core::ffi::CStr::from_ptr(rm_outdoorsound_error_kind_name(code)) };
            assert_eq!(actual, name);
        }
        // SAFETY: the version query returns a static zero-terminated string.
        let version = unsafe { core::ffi::CStr::from_ptr(rm_outdoorsound_version()) };
        assert_eq!(version.to_bytes(), ricemath_outdoor_sound::VERSION.as_bytes());
    }
    #[cfg(feature = "std")]
    #[test]
    fn panic_is_a_fault() {
        let fault = run::<()>(&[], &[], || panic!("test panic")).expect_err("caught panic");
        assert_eq!(fault.code, 4);
        assert_eq!(fault.reason, "the library had an internal error");
    }
    #[test]
    fn detail_layout() {
        type D = RmOutdoorsoundErrorDetail;
        assert_eq!(size_of::<D>(), 208);
        assert_eq!(offset_of!(D, code), 0);
        assert_eq!(offset_of!(D, set), 4);
        assert_eq!(offset_of!(D, expected), 8);
        assert_eq!(offset_of!(D, found), 16);
        assert_eq!(offset_of!(D, index), 24);
        assert_eq!(offset_of!(D, expected_value), 32);
        assert_eq!(offset_of!(D, found_value), 40);
        assert_eq!(offset_of!(D, field), 48);
        assert_eq!(offset_of!(D, reason), 80);
    }
    // Given fixture inputs, each width preserves core bits and clears success details.
    macro_rules! module_tests {
        ($test:ident, $float:ty, $fixtures:literal, $d:tt; $($core:ident => $call:ident),+ $(,)?) => {
            #[test]
            fn $test() {
                macro_rules! valid {
                    ($d name:ident, $d ffi:ident, $d pattern:pat, ($d ($d arg:expr),*), ($d ($d carg:expr),*)) => {
                        for row in include_str!($fixtures).lines().filter(|line| {
                            line.split('\t').next() == Some(stringify!($d name))
                                && line.split('\t').nth(3) == Some("-")
                        }) {
                            let args = row.split('\t').nth(2).expect("arguments");
                            let len = args.split(';').count();
                            let mut storage: [$float; 16] = [0.0; 16];
                            assert!(len <= storage.len());
                            for (slot, value) in storage.iter_mut().zip(args.split(';')) {
                                *slot = value.parse().expect("number");
                            }
                            let values = storage.get(..len).expect("fixture size");
                            match values { $d pattern if !values.is_empty() => {
                            let expected = ricemath_outdoor_sound::$d name($d ($d arg),*).expect("core").to_bits();
                            let mut out: $float = -9.0;
                            let mut detail = Fault { code: 99, field: "old", reason: "old" }.detail();
                            // SAFETY: fixture arrays are live and outputs are writable and separate.
                            let code = unsafe { $d ffi($d ($d carg,)* &raw mut out, &raw mut detail) };
                            assert_eq!(code, RM_OUTDOORSOUND_OK);
                            assert_eq!(out.to_bits(), expected);
                            assert_clear(&detail);
                            // SAFETY: inputs remain live, out is writable, and detail may be null.
                            assert_eq!(unsafe { $d ffi($d ($d carg,)* &raw mut out, ptr::null_mut()) }, 0);
                            assert_eq!(out.to_bits(), expected);
                            // SAFETY: the boundary rejects null output before reading inputs.
                            let code = unsafe { $d ffi($d ($d carg,)* ptr::null_mut(), &raw mut detail) };
                            let position = 0 $d (+ { let _ = &$d carg; 1 })*;
                            assert_eq!(code, positioned(RM_OUTDOORSOUND_NULL_POINTER, position));
                            assert_eq!(detail.code, code);
                            assert_eq!(detail.field, text("out"));
                            assert_eq!(detail.reason, text("the pointer is null"));
                            }, _ => panic!("fixture shape") }
                        }
                    };
                }
                $(module_tests!(@valid valid, $core, $call);)+
                macro_rules! failure {
                    ($d ffi:ident, ($d ($d arg:expr),*), $d code:expr, $d field:literal, $d reason:literal) => {
                        let sentinel: $float = -9.0;
                        let mut out = sentinel;
                        let mut detail = RmOutdoorsoundErrorDetail::default();
                        // SAFETY: inputs and outputs are valid or explicitly checked null pointers.
                        let code = unsafe { $d ffi($d ($d arg,)* &raw mut out, &raw mut detail) };
                        assert_eq!(code, $d code);
                        assert_eq!(detail.code, code);
                        assert_eq!(detail.field, text($d field));
                        assert_eq!(detail.reason, text($d reason));
                        assert_eq!(out.to_bits(), sentinel.to_bits());
                        assert_absent(&detail);
                        // SAFETY: detail may be null and the output is writable.
                        assert_eq!(unsafe { $d ffi($d ($d arg,)* &raw mut out, ptr::null_mut()) }, code);
                        assert_eq!(out.to_bits(), sentinel.to_bits());
                    };
                }
                $(module_tests!(@error failure, $core, $call, $float);)+
            }
        };
        (@valid $v:ident, molar_concentration_water_vapour, $ffi:ident) => {
            $v!(molar_concentration_water_vapour, $ffi, [relative_humidity, temperature, pressure], (*relative_humidity, *temperature, *pressure), (*relative_humidity, *temperature, *pressure));
        };
        (@valid $v:ident, relaxation_frequency_oxygen, $ffi:ident) => {
            $v!(relaxation_frequency_oxygen, $ffi, [molar_concentration, pressure], (*molar_concentration, *pressure), (*molar_concentration, *pressure));
        };
        (@valid $v:ident, relaxation_frequency_nitrogen, $ffi:ident) => {
            $v!(relaxation_frequency_nitrogen, $ffi, [molar_concentration, temperature, pressure], (*molar_concentration, *temperature, *pressure), (*molar_concentration, *temperature, *pressure));
        };
        (@valid $v:ident, attenuation_coefficient, $ffi:ident) => {
            $v!(attenuation_coefficient, $ffi, [frequency, temperature, relative_humidity, pressure], (*frequency, *temperature, *relative_humidity, *pressure), (*frequency, *temperature, *relative_humidity, *pressure));
        };
        (@valid $v:ident, barrier_path_difference, $ffi:ident) => {
            $v!(barrier_path_difference, $ffi, [sx, sy, ex, ey, rx, ry], ([*sx, *sy], [*ex, *ey], [*rx, *ry]), ([*sx, *sy].as_ptr(), [*ex, *ey].as_ptr(), [*rx, *ry].as_ptr()));
        };
        (@valid $v:ident, fresnel_number, $ffi:ident) => {
            $v!(fresnel_number, $ffi, [path_difference, wavelength], (*path_difference, *wavelength), (*path_difference, *wavelength));
        };
        (@valid $v:ident, barrier_attenuation, $ffi:ident) => {
            $v!(barrier_attenuation, $ffi, [path_difference, wavelength, c2, c3, meteorological_factor], (*path_difference, *wavelength, *c2, *c3, *meteorological_factor), (*path_difference, *wavelength, *c2, *c3, *meteorological_factor));
        };
        (@valid $v:ident, kurze_anderson_attenuation, $ffi:ident) => {
            $v!(kurze_anderson_attenuation, $ffi, [fresnel_number], (*fresnel_number), (*fresnel_number));
        };
        (@valid $v:ident, receiver_level, $ffi:ident) => {
            $v!(receiver_level, $ffi, [sound_power_level, directivity_correction, attenuations @ ..], (*sound_power_level, *directivity_correction, attenuations), (*sound_power_level, *directivity_correction, attenuations.as_ptr(), attenuations.len()));
        };
        (@valid $v:ident, meteorological_correction, $ffi:ident) => {
            $v!(meteorological_correction, $ffi, [c0, source_height, receiver_height, distance], (*c0, *source_height, *receiver_height, *distance), (*c0, *source_height, *receiver_height, *distance));
        };
        (@valid $v:ident, a_weighted_level, $ffi:ident) => {
            $v!(a_weighted_level, $ffi, values,
                (values.split_at(values.len() / 2).0, values.split_at(values.len() / 2).1),
                (values.as_ptr(), values.len() / 2, values.split_at(values.len() / 2).1.as_ptr(), values.len() / 2));
        };
        (@valid $v:ident, ground_attenuation_alternative, $ffi:ident) => {
            $v!(ground_attenuation_alternative, $ffi, [mean_height, distance], (*mean_height, *distance), (*mean_height, *distance));
        };
        (@valid $v:ident, path_length_difference, $ffi:ident) => {
            $v!(path_length_difference, $ffi, [source_height, receiver_height, distance], (*source_height,*receiver_height,*distance), (*source_height,*receiver_height,*distance));
        };
        (@valid $v:ident, specular_cos_angle, $ffi:ident) => {
            $v!(specular_cos_angle, $ffi, [source_height, receiver_height, distance], (*source_height,*receiver_height,*distance), (*source_height,*receiver_height,*distance));
        };
        (@valid $v:ident, ray_radius_of_curvature, $ffi:ident) => {
            $v!(ray_radius_of_curvature, $ffi, [sound_speed, gradient, launch_angle], (*sound_speed,*gradient,*launch_angle), (*sound_speed,*gradient,*launch_angle));
        };
        (@valid $v:ident, ray_height, $ffi:ident) => {
            $v!(ray_height, $ffi, [sound_speed, gradient, launch_angle, distance], (*sound_speed,*gradient,*launch_angle,*distance), (*sound_speed,*gradient,*launch_angle,*distance));
        };
        (@valid $v:ident, shadow_zone_distance, $ffi:ident) => {
            $v!(shadow_zone_distance, $ffi, [source_height, receiver_height, sound_speed, gradient], (*source_height,*receiver_height,*sound_speed,*gradient), (*source_height,*receiver_height,*sound_speed,*gradient));
        };
        (@valid $v:ident, point_source_level, $ffi:ident) => {
            $v!(point_source_level, $ffi, [sound_power_level, directivity_factor, distance], (*sound_power_level,*directivity_factor,*distance), (*sound_power_level,*directivity_factor,*distance));
        };
        (@valid $v:ident, divergence_between, $ffi:ident) => {
            $v!(divergence_between, $ffi, [reference_distance, distance], (*reference_distance,*distance), (*reference_distance,*distance));
        };
        (@valid $v:ident, line_source_level, $ffi:ident) => {
            $v!(line_source_level, $ffi, [sound_power_level, distance], (*sound_power_level,*distance), (*sound_power_level,*distance));
        };
        (@valid $v:ident, finite_line_source_level, $ffi:ident) => {
            $v!(finite_line_source_level, $ffi, [sound_power_level, distance, start, end], (*sound_power_level,*distance,*start,*end), (*sound_power_level,*distance,*start,*end));
        };
        (@error $e:ident, path_length_difference, $ffi:ident, $float:ty) => {
            $e!($ffi, (-1.0, 1.0, 1.0), 257, "source_height", "must be at least 0");
        };
        (@error $e:ident, ray_height, $ffi:ident, $float:ty) => {
            $e!($ffi, (0.0, 0.0, 0.0, 0.0), 257, "sound_speed", "must be greater than 0");
        };
        (@error $e:ident, point_source_level, $ffi:ident, $float:ty) => {
            $e!($ffi, (0.0, 0.0, 1.0), 513, "directivity_factor", "must be greater than 0");
        };
        (@error $e:ident, relaxation_frequency_oxygen, $ffi:ident, $float:ty) => {
            $e!($ffi, (0.0, 0.0), 513, "pressure", "must be greater than 0");
        };
        (@error $e:ident, barrier_attenuation, $ffi:ident, $float:ty) => {
            $e!($ffi, (0.0, 1.0, 1.0, 0.0, 1.0), 1025, "c3", "must be greater than 0");
            $e!($ffi, (-9.0, 1.0, 1.0, 1.0, 1.0), 2, "", "the logarithm argument must be positive");
        };
        (@error $e:ident, a_weighted_level, $ffi:ident, $float:ty) => {
            let levels: [$float; 1] = [60.0];
            $e!($ffi, (levels.as_ptr(), 1, levels.as_ptr(), 0), 769,
                "a_corrections", "must match the number of band levels");
            $e!($ffi, (levels.as_ptr(), 0, levels.as_ptr(), 0), 257,
                "band_levels", "must not be empty");
            $e!($ffi, (ptr::null(), 0, levels.as_ptr(), 0), 259,
                "band_levels", "the pointer is null");
            $e!($ffi, (levels.as_ptr(), 1, ptr::null(), 0), 771,
                "a_corrections", "the pointer is null");
        };
        (@error $e:ident, receiver_level, $ffi:ident, $float:ty) => {
            let values: [$float; 1] = [0.0];
            $e!($ffi, (0.0, 0.0, ptr::null(), 0), 771, "attenuations", "the pointer is null");
            let mut out: $float = -9.0;
            // SAFETY: the empty slice pointer is non-null and the output is writable.
            assert_eq!(unsafe { $ffi(0.0, 0.0, values.as_ptr(), 0, &raw mut out, ptr::null_mut()) }, 0);
            assert_eq!(out.to_bits(), <$float>::to_bits(0.0));
        };
        (@error $e:ident, barrier_path_difference, $ffi:ident, $float:ty) => {
            let point: [$float; 2] = [0.0, 0.0];
            $e!($ffi, (ptr::null(), point.as_ptr(), point.as_ptr()), 259, "source", "the pointer is null");
            $e!($ffi, (point.as_ptr(), ptr::null(), point.as_ptr()), 515, "edge", "the pointer is null");
            $e!($ffi, (point.as_ptr(), point.as_ptr(), ptr::null()), 771, "receiver", "the pointer is null");
        };
        (@error $e:ident, $core:ident, $ffi:ident, $float:ty) => {};
    }
    fn assert_absent(detail: &RmOutdoorsoundErrorDetail) {
        assert_eq!((detail.set, detail.expected, detail.found, detail.index), (0, 0, 0, 0));
        assert_eq!((detail.expected_value.to_bits(), detail.found_value.to_bits()), (0, 0));
    }
    fn assert_clear(detail: &RmOutdoorsoundErrorDetail) {
        assert_absent(detail);
        assert_eq!(detail.code, 0);
        assert_eq!(detail.field, [0; 32]);
        assert_eq!(detail.reason, [0; 128]);
    }
    module_tests!(modules_f64, f64, "../../tests/fixtures/values.tsv", $;
        molar_concentration_water_vapour => rm_outdoorsound_molar_concentration_water_vapour,
        relaxation_frequency_oxygen => rm_outdoorsound_relaxation_frequency_oxygen,
        relaxation_frequency_nitrogen => rm_outdoorsound_relaxation_frequency_nitrogen,
        attenuation_coefficient => rm_outdoorsound_attenuation_coefficient,
        barrier_path_difference => rm_outdoorsound_barrier_path_difference,
        fresnel_number => rm_outdoorsound_fresnel_number,
        barrier_attenuation => rm_outdoorsound_barrier_attenuation,
        kurze_anderson_attenuation => rm_outdoorsound_kurze_anderson_attenuation,
        receiver_level => rm_outdoorsound_receiver_level,
        meteorological_correction => rm_outdoorsound_meteorological_correction,
        a_weighted_level => rm_outdoorsound_a_weighted_level,
        ground_attenuation_alternative => rm_outdoorsound_ground_attenuation_alternative,
        path_length_difference => rm_outdoorsound_path_length_difference,
        specular_cos_angle => rm_outdoorsound_specular_cos_angle,
        ray_radius_of_curvature => rm_outdoorsound_ray_radius_of_curvature,
        ray_height => rm_outdoorsound_ray_height,
        shadow_zone_distance => rm_outdoorsound_shadow_zone_distance,
        point_source_level => rm_outdoorsound_point_source_level,
        divergence_between => rm_outdoorsound_divergence_between,
        line_source_level => rm_outdoorsound_line_source_level,
        finite_line_source_level => rm_outdoorsound_finite_line_source_level
    );
    module_tests!(modules_f32, f32, "../../tests/fixtures/values_f32.tsv", $;
        molar_concentration_water_vapour => rm_outdoorsound_molar_concentration_water_vapour_f32,
        relaxation_frequency_oxygen => rm_outdoorsound_relaxation_frequency_oxygen_f32,
        relaxation_frequency_nitrogen => rm_outdoorsound_relaxation_frequency_nitrogen_f32,
        attenuation_coefficient => rm_outdoorsound_attenuation_coefficient_f32,
        barrier_path_difference => rm_outdoorsound_barrier_path_difference_f32,
        fresnel_number => rm_outdoorsound_fresnel_number_f32,
        barrier_attenuation => rm_outdoorsound_barrier_attenuation_f32,
        kurze_anderson_attenuation => rm_outdoorsound_kurze_anderson_attenuation_f32,
        receiver_level => rm_outdoorsound_receiver_level_f32,
        meteorological_correction => rm_outdoorsound_meteorological_correction_f32,
        a_weighted_level => rm_outdoorsound_a_weighted_level_f32,
        ground_attenuation_alternative => rm_outdoorsound_ground_attenuation_alternative_f32,
        path_length_difference => rm_outdoorsound_path_length_difference_f32,
        specular_cos_angle => rm_outdoorsound_specular_cos_angle_f32,
        ray_radius_of_curvature => rm_outdoorsound_ray_radius_of_curvature_f32,
        ray_height => rm_outdoorsound_ray_height_f32,
        shadow_zone_distance => rm_outdoorsound_shadow_zone_distance_f32,
        point_source_level => rm_outdoorsound_point_source_level_f32,
        divergence_between => rm_outdoorsound_divergence_between_f32,
        line_source_level => rm_outdoorsound_line_source_level_f32,
        finite_line_source_level => rm_outdoorsound_finite_line_source_level_f32
    );
    // Given fixture rows, complex-valued boundary functions keep the core bits.
    macro_rules! complex_tests {
        ($test:ident, $float:ty, $fixtures:literal, $imp:ident, $refl:ident, $two:ident) => {
            #[test]
            fn $test() {
                let row = |name: &str, variant: &str| -> [$float; 6] {
                    let line = include_str!($fixtures).lines().find(|l| {
                        l.split('\t').next() == Some(name) && l.split('\t').nth(1) == Some(variant)
                            && l.split('\t').nth(3) == Some("-")
                    }).expect("fixture row");
                    let mut v: [$float; 6] = [0.0; 6];
                    for (slot, x) in v.iter_mut().zip(line.split('\t').nth(2).expect("args").split(';')) {
                        *slot = x.parse().expect("number");
                    }
                    v
                };
                let sentinel: $float = -9.0;
                let mut detail = Fault { code: 99, field: "old", reason: "old" }.detail();
                let [f, r, ..] = row("delany_bazley_impedance", "re");
                let core = ricemath_outdoor_sound::delany_bazley_impedance(f, r).expect("core");
                let mut z = RmOutdoorsoundComplex { re: sentinel, im: sentinel };
                // SAFETY: outputs are writable and separate.
                assert_eq!(unsafe { $imp(f, r, &raw mut z, &raw mut detail) }, 0);
                assert_eq!((z.re.to_bits(), z.im.to_bits()), (core.re.to_bits(), core.im.to_bits()));
                assert_clear(&detail);
                // SAFETY: the null output is checked first.
                assert_eq!(unsafe { $imp(f, r, ptr::null_mut(), &raw mut detail) }, 771);
                assert_eq!(detail.field, text("out"));
                // SAFETY: null detail is permitted.
                assert_eq!(unsafe { $imp(f, r, ptr::null_mut(), ptr::null_mut()) }, 771);
                let mut keep = RmOutdoorsoundComplex { re: sentinel, im: sentinel };
                // SAFETY: outputs are writable and separate.
                assert_eq!(unsafe { $imp(0.0, r, &raw mut keep, &raw mut detail) }, 257);
                assert_eq!(detail.field, text("frequency"));
                assert_eq!(detail.reason, text("must be greater than 0"));
                assert_eq!((keep.re.to_bits(), keep.im.to_bits()), (sentinel.to_bits(), sentinel.to_bits()));
                let imp = [z.re, z.im];
                let core = ricemath_outdoor_sound::plane_wave_reflection_coefficient(
                    ricemath_outdoor_sound::Complex::new(imp[0], imp[1]), 0.5).expect("core");
                // SAFETY: the point holds two floats; outputs are writable.
                assert_eq!(unsafe { $refl(imp.as_ptr(), 0.5, &raw mut z, &raw mut detail) }, 0);
                assert_eq!((z.re.to_bits(), z.im.to_bits()), (core.re.to_bits(), core.im.to_bits()));
                // SAFETY: a null point is checked first.
                assert_eq!(unsafe { $refl(ptr::null(), 0.5, &raw mut z, &raw mut detail) }, 259);
                assert_eq!(detail.field, text("impedance"));
                // SAFETY: a null output is checked.
                assert_eq!(unsafe { $refl(imp.as_ptr(), 0.5, ptr::null_mut(), &raw mut detail) }, 771);
                // SAFETY: null detail is permitted.
                assert_eq!(unsafe { $refl(imp.as_ptr(), 0.5, ptr::null_mut(), ptr::null_mut()) }, 771);
                let [h, g, d, k, a, b] = row("two_ray_excess_attenuation", "-");
                let refl = [a, b];
                let core = ricemath_outdoor_sound::two_ray_excess_attenuation(h, g, d, k,
                    ricemath_outdoor_sound::Complex::new(a, b)).expect("core");
                let mut out: $float = sentinel;
                // SAFETY: the point holds two floats; the output is writable.
                assert_eq!(unsafe { $two(h, g, d, k, refl.as_ptr(), &raw mut out, &raw mut detail) }, 0);
                assert_eq!(out.to_bits(), core.to_bits());
                out = sentinel;
                // SAFETY: arguments are valid; the output is writable.
                assert_eq!(unsafe { $two(-1.0, g, d, k, refl.as_ptr(), &raw mut out, &raw mut detail) }, 257);
                assert_eq!(detail.field, text("source_height"));
                assert_eq!(out.to_bits(), sentinel.to_bits());
                // SAFETY: null pointers are checked first.
                assert_eq!(unsafe { $two(h, g, d, k, ptr::null(), &raw mut out, &raw mut detail) }, 1283);
                // SAFETY: null pointers are checked first.
                assert_eq!(unsafe { $two(h, g, d, k, refl.as_ptr(), ptr::null_mut(), ptr::null_mut()) }, 1539);
            }
        };
    }
    complex_tests!(complex_f64, f64, "../../tests/fixtures/values.tsv",
        rm_outdoorsound_delany_bazley_impedance, rm_outdoorsound_plane_wave_reflection_coefficient,
        rm_outdoorsound_two_ray_excess_attenuation);
    complex_tests!(complex_f32, f32, "../../tests/fixtures/values_f32.tsv",
        rm_outdoorsound_delany_bazley_impedance_f32, rm_outdoorsound_plane_wave_reflection_coefficient_f32,
        rm_outdoorsound_two_ray_excess_attenuation_f32);
    #[test]
    fn complex_layout() {
        assert_eq!(size_of::<RmOutdoorsoundComplex<f64>>(), 16);
        assert_eq!(offset_of!(RmOutdoorsoundComplex<f64>, im), 8);
        assert_eq!(size_of::<RmOutdoorsoundComplex<f32>>(), 8);
        assert_eq!(offset_of!(RmOutdoorsoundComplex<f32>, im), 4);
    }
}
