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
impl Default for RmOutdoorsoundErrorDetail {
    fn default() -> Self {
        Self {
            code: 0,
            set: 0,
            expected: 0,
            found: 0,
            index: 0,
            expected_value: 0.0,
            found_value: 0.0,
            field: [0; 32],
            reason: [0; 128],
        }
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
#[rustfmt::skip]
macro_rules! abi {
    ($t:ty, real) => { $t };
    ($t:ty, output) => { *mut $t };
    (@put $p:ident, real, $result:ident) => { $result };
    (@put $p:ident, output, $result:ident) => {{
        // SAFETY: run checked the pointer for null; the caller guarantees writable storage.
        unsafe { put($p, $result) }
    }};
}
#[rustfmt::skip]
macro_rules! null {
    ($p:ident, real) => { false };
    ($p:ident, output) => { $p.is_null() };
}
#[rustfmt::skip]
macro_rules! names {
    ($p:ident, real) => { &[stringify!($p)] };
    ($p:ident, output) => { &[] };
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
        /// Non-null pointers must be aligned and valid for writes of their types.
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
#[cfg(test)]
mod tests {
    use super::*;
    use core::mem::{offset_of, size_of};
    use core::ptr;
    macro_rules! boundary_test {
        ($test:ident, $float:ty, $call:ident, $fixtures:literal) => {
            #[test]
            fn $test() {
                let row = include_str!($fixtures)
                    .lines()
                    .find(|line| line.starts_with("saturation_pressure_ratio\t-\t"))
                    .expect("saturation fixture");
                let temperature: $float = row
                    .split('\t')
                    .nth(2)
                    .expect("input")
                    .parse()
                    .expect("number");
                let mut out: $float = -9.0;
                let mut detail = Fault {
                    code: 99,
                    field: "old",
                    reason: "old",
                }
                .detail();
                // SAFETY: both output pointers refer to writable, separate objects.
                let code = unsafe { $call(temperature, &raw mut out, &raw mut detail) };
                let expected =
                    ricemath_outdoor_sound::saturation_pressure_ratio(temperature).expect("core");
                assert_eq!(code, RM_OUTDOORSOUND_OK);
                assert_eq!(out.to_bits(), expected.to_bits());
                assert_eq!(detail.code, 0);
                assert_eq!(detail.field, [0; 32]);
                assert_eq!(detail.reason, [0; 128]);
                assert_eq!(
                    (detail.set, detail.expected, detail.found, detail.index),
                    (0, 0, 0, 0)
                );
                assert_eq!(
                    (
                        detail.expected_value.to_bits(),
                        detail.found_value.to_bits()
                    ),
                    (0, 0)
                );
                // SAFETY: both output pointers refer to writable, separate objects.
                let code = unsafe { $call(0.0, &raw mut out, &raw mut detail) };
                assert_eq!(code, 257);
                assert_eq!(detail.code, code);
                assert_eq!(detail.field, text("temperature"));
                assert_eq!(detail.reason, text("must be greater than 0"));
                assert_eq!(out.to_bits(), expected.to_bits());
                // SAFETY: null is permitted for detail; out is writable.
                assert_eq!(unsafe { $call(0.0, &raw mut out, ptr::null_mut()) }, code);
                // SAFETY: null outputs are checked before use; detail is writable.
                assert_eq!(unsafe { $call(0.0, ptr::null_mut(), &raw mut detail) }, 515);
                assert_eq!(detail.field, text("out"));
                assert_eq!(detail.reason, text("the pointer is null"));
                // SAFETY: both null pointers are handled by the boundary.
                assert_eq!(
                    // SAFETY: both null pointers are handled by the boundary.
                    unsafe { $call(temperature, ptr::null_mut(), ptr::null_mut()) },
                    515
                );
            }
        };
    }
    boundary_test!(
        boundary_f64,
        f64,
        rm_outdoorsound_saturation_pressure_ratio,
        "../../tests/fixtures/values.tsv"
    );
    boundary_test!(
        boundary_f32,
        f32,
        rm_outdoorsound_saturation_pressure_ratio_f32,
        "../../tests/fixtures/values_f32.tsv"
    );
    #[test]
    fn shared_errors_and_text() {
        let error = Error::InvalidInput {
            name: "core_name",
            reason: "bad",
        };
        assert_eq!(error_code(&error, &[&[], &["alias", "core_name"]]), 513);
        assert_eq!(error_code(&error, &[]), 1);
        assert_eq!(error_code(&Error::NoValue { reason: "none" }, &[]), 2);
        assert_eq!(
            text::<4>("éé"),
            [
                c_char::from_ne_bytes([0xc3]),
                c_char::from_ne_bytes([0xa9]),
                0,
                0
            ]
        );
        let failed = run::<()>(&[(false, "a"), (true, "b"), (true, "c")], &[], || Ok(()));
        assert_eq!(failed.expect_err("null").field, "b");
        for (code, name) in [
            (0, c"ok"),
            (257, c"invalid_input"),
            (2, c"no_value"),
            (515, c"null_pointer"),
            (4, c"panic"),
            (5, c"unknown_error"),
            (255, c"unknown"),
        ] {
            assert_eq!(rm_outdoorsound_error_kind(code), code & 255);
            // SAFETY: the query always returns a static zero-terminated string.
            assert_eq!(
                unsafe { core::ffi::CStr::from_ptr(rm_outdoorsound_error_kind_name(code)) },
                name
            );
        }
        // SAFETY: the version query returns a static zero-terminated string.
        assert_eq!(
            unsafe { core::ffi::CStr::from_ptr(rm_outdoorsound_version()) }.to_bytes(),
            ricemath_outdoor_sound::VERSION.as_bytes()
        );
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
        assert_eq!(size_of::<RmOutdoorsoundErrorDetail>(), 208);
        macro_rules! offsets { ($($field:ident),*) => { [$(offset_of!(RmOutdoorsoundErrorDetail, $field)),*] }; }
        assert_eq!(
            offsets!(
                code,
                set,
                expected,
                found,
                index,
                expected_value,
                found_value,
                field,
                reason
            ),
            [0, 4, 8, 16, 24, 32, 40, 48, 80]
        );
    }
}
