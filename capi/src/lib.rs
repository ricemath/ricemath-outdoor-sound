//! C boundary tests and implementation for outdoor sound propagation.

#[cfg(test)]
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
                let temperature: $float = row.split('\t').nth(2).expect("input").parse().expect("number");
                let mut out: $float = -9.0;
                let mut detail = Fault { code: 99, field: "old", reason: "old" }.detail();
                // SAFETY: both output pointers refer to writable, separate objects.
                let code = unsafe { $call(temperature, &raw mut out, &raw mut detail) };
                assert_eq!(code, RM_OUTDOORSOUND_OK);
                assert_eq!(out.to_bits(), ricemath_outdoor_sound::saturation_pressure_ratio(temperature).expect("core").to_bits());
                assert_eq!(detail.code, 0);
                assert_eq!(detail.field, [0; 32]);
                // SAFETY: both output pointers refer to writable, separate objects.
                let code = unsafe { $call(0.0, &raw mut out, &raw mut detail) };
                assert_eq!(code, 257);
                assert_eq!(detail.code, code);
                assert_eq!(detail.field, text("temperature"));
                assert_eq!(detail.reason, text("must be greater than 0"));
                assert_eq!(out.to_bits(), ricemath_outdoor_sound::saturation_pressure_ratio(temperature).expect("core").to_bits());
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
    boundary_test!(boundary_f64, f64, rm_outdoorsound_saturation_pressure_ratio, "../../tests/fixtures/values.tsv");
    boundary_test!(boundary_f32, f32, rm_outdoorsound_saturation_pressure_ratio_f32, "../../tests/fixtures/values_f32.tsv");

    #[test]
    fn detail_layout() {
        assert_eq!(size_of::<RmOutdoorsoundErrorDetail>(), 208);
        assert_eq!([offset_of!(RmOutdoorsoundErrorDetail, code), offset_of!(RmOutdoorsoundErrorDetail, set),
            offset_of!(RmOutdoorsoundErrorDetail, expected), offset_of!(RmOutdoorsoundErrorDetail, found),
            offset_of!(RmOutdoorsoundErrorDetail, index), offset_of!(RmOutdoorsoundErrorDetail, expected_value),
            offset_of!(RmOutdoorsoundErrorDetail, found_value), offset_of!(RmOutdoorsoundErrorDetail, field),
            offset_of!(RmOutdoorsoundErrorDetail, reason)], [0, 4, 8, 16, 24, 32, 40, 48, 80]);
    }
}
