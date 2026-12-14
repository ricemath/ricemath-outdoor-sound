//! Numbered WebAssembly calls for outdoor sound propagation.
#[cfg(test)]
#[rustfmt::skip]
mod tests {
    use super::*;
    // Given valid lists, both precisions must return the direct core bits for every operation.
    #[test]
    fn all_core_bits() {
        macro_rules! check {
            ($number:expr, $name:ident, [$($arg:expr),*], |$v:ident| $direct:expr) => { check!($number, $name, [$($arg),*], |$v| $direct, pack); };
            ($number:expr, $name:ident, [$($arg:expr),*], |$v:ident| $direct:expr, $pack:ident) => {{
                let args: &[f64] = &[$($arg),*];
                let mut out = Vec::new();
                let $v: Vec<f64> = args.to_vec();
                let expected = $direct.map($pack).unwrap();
                call::<f64>($number, args, &mut out).unwrap();
                assert_eq!(out.iter().map(|x| x.to_bits()).collect::<Vec<_>>(), expected.iter().map(|x| x.to_bits()).collect::<Vec<_>>());
                assert_eq!(FUNCTION_NAMES[$number as usize].to_bytes(), stringify!($name).as_bytes());
                let $v: Vec<f32> = args.iter().map(|x| f32::from_f64(*x)).collect();
                let expected = $direct.map($pack).unwrap();
                STATE.with_borrow_mut(|s| s.args = args.to_vec());
                assert_eq!(rm_outdoorsound_wasm_call_f32($number), 0);
                STATE.with_borrow(|s| assert_eq!(s.out.iter().map(|x| x.to_bits()).collect::<Vec<_>>(), expected.iter().map(|x| x.to_bits()).collect::<Vec<_>>()));
            }};
        }
        check!(0, saturation_pressure_ratio, [293.15], |v| r::saturation_pressure_ratio(v[0]));
        check!(1, molar_concentration_water_vapour, [70.1, 293.15, 101325.1], |v| r::molar_concentration_water_vapour(v[0],v[1],v[2]));
        check!(2, relaxation_frequency_oxygen, [1.1, 101325.1], |v| r::relaxation_frequency_oxygen(v[0],v[1]));
        check!(3, relaxation_frequency_nitrogen, [1.1, 293.15, 101325.1], |v| r::relaxation_frequency_nitrogen(v[0],v[1],v[2]));
        check!(4, attenuation_coefficient, [1000.1, 293.15, 70.1, 101325.1], |v| r::attenuation_coefficient(v[0],v[1],v[2],v[3]));
        check!(5, barrier_path_difference, [0.1, 1.1, 5.1, 3.1, 10.1, 1.1], |v| r::barrier_path_difference([v[0],v[1]],[v[2],v[3]],[v[4],v[5]]));
        check!(6, fresnel_number, [0.1, 0.34], |v| r::fresnel_number(v[0],v[1]));
        check!(7, barrier_attenuation, [0.1, 0.34, 20.1, 1.1, 0.9], |v| r::barrier_attenuation(v[0],v[1],v[2],v[3],v[4]));
        check!(8, kurze_anderson_attenuation, [1.1], |v| r::kurze_anderson_attenuation(v[0]));
        check!(9, receiver_level, [90.1, 3.1, 2.1, 4.1], |v| r::receiver_level(v[0],v[1],&v[2..]));
        check!(10, meteorological_correction, [3.1, 2.1, 1.1, 100.1], |v| r::meteorological_correction(v[0],v[1],v[2],v[3]));
        check!(11, a_weighted_level, [2, 70.1, 65.1, -3.1, -1.1], |v| r::a_weighted_level(&v[1..3],&v[3..]));
        check!(12, ground_attenuation_alternative, [1.1, 100.1], |v| r::ground_attenuation_alternative(v[0],v[1]));
        check!(13, path_length_difference, [2.1, 1.1, 100.1], |v| r::path_length_difference(v[0],v[1],v[2]));
        check!(14, specular_cos_angle, [2.1, 1.1, 100.1], |v| r::specular_cos_angle(v[0],v[1],v[2]));
        check!(15, two_ray_excess_attenuation, [2.1, 1.1, 100.1, 3.1, 0.5, -0.1], |v| r::two_ray_excess_attenuation(v[0],v[1],v[2],v[3],r::Complex::new(v[4],v[5])));
        check!(16, delany_bazley_impedance, [1000.1, 20000.1], |v| r::delany_bazley_impedance(v[0],v[1]), pack_complex);
        check!(17, plane_wave_reflection_coefficient, [2.1, -1.1, 0.5], |v| r::plane_wave_reflection_coefficient(r::Complex::new(v[0],v[1]),v[2]), pack_complex);
        check!(18, ray_radius_of_curvature, [340.1, 0.1, 0.2], |v| r::ray_radius_of_curvature(v[0],v[1],v[2]));
        check!(19, ray_height, [340.1, 0.1, 0.2, 100.1], |v| r::ray_height(v[0],v[1],v[2],v[3]));
        check!(20, shadow_zone_distance, [2.1, 1.1, 340.1, 0.1], |v| r::shadow_zone_distance(v[0],v[1],v[2],v[3]));
        check!(21, point_source_level, [90.1, 1.1, 10.1], |v| r::point_source_level(v[0],v[1],v[2]));
        check!(22, divergence_between, [1.1, 10.1], |v| r::divergence_between(v[0],v[1]));
        check!(23, line_source_level, [90.1, 10.1], |v| r::line_source_level(v[0],v[1]));
        check!(24, finite_line_source_level, [90.1, 10.1, -5.1, 5.1], |v| r::finite_line_source_level(v[0],v[1],v[2],v[3]));
    }
    #[test]
    fn c_errors_and_details() {
        for (function, args, params, error) in [
            (0, vec![0.0], vec![&["temperature"][..]], r::saturation_pressure_ratio(0.0).unwrap_err()),
            (6, vec![1.0, 0.0], vec![&["path_difference"][..], &["wavelength"][..]], r::fresnel_number(1.0, 0.0).unwrap_err()),
            (12, vec![-1.0, 2.0], vec![&["mean_height"][..]], r::ground_attenuation_alternative(-1.0, 2.0).unwrap_err()),
            (13, vec![-1.0, 1.0, 2.0], vec![&["source_height"][..]], r::path_length_difference(-1.0, 1.0, 2.0).unwrap_err()),
            (16, vec![0.0, 1000.0], vec![&["frequency"][..]], r::delany_bazley_impedance(0.0, 1000.0).unwrap_err()),
            (18, vec![0.0, 0.1, 0.0], vec![&["sound_speed"][..]], r::ray_radius_of_curvature(0.0, 0.1, 0.0).unwrap_err()),
            (21, vec![90.0, 0.0, 1.0], vec![&["sound_power_level"][..], &["directivity_factor"][..]], r::point_source_level(90.0, 0.0, 1.0).unwrap_err()),
        ] {
            for single in [false, true] {
                STATE.with_borrow_mut(|s| s.args.clone_from(&args));
                let status = if single { rm_outdoorsound_wasm_call_f32(function) } else { rm_outdoorsound_wasm_call(function) };
                let expected = capi::fault_of(&error, &params).detail();
                assert_eq!(status, expected.code);
                STATE.with_borrow(|s| { assert_eq!(s.detail.field, expected.field); assert!(s.out.is_empty()); });
            }
        }
    }
    #[test]
    fn names_match_c_exports() {
        let names: Vec<_> = include_str!("../../capi/src/lib.rs").lines().filter(|l| l.starts_with("export!(")).map(|l| l.split(", ").nth(1).unwrap().trim_start_matches("rm_outdoorsound_")).collect();
        assert_eq!(names.len(), FUNCTION_NAMES.len());
        for (name, c) in names.iter().zip(FUNCTION_NAMES) { assert_eq!(name.as_bytes(), c.to_bytes()); }
        let missing: Vec<&str> = Vec::new();
        assert!(missing.is_empty(), "missing named functions: {missing:?}");
    }
    #[test]
    fn bad_call_clears_results() {
        let mut out = vec![99.0];
        assert!(call::<f64>(0, &[], &mut out).is_err());
        assert!(out.is_empty());
        assert_eq!(run::<f64>(u32::MAX), RM_OUTDOORSOUND_WASM_BAD_CALL);
    }
}
