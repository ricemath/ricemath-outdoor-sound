//! Numbered WebAssembly calls for outdoor sound propagation.
use core::{cell::RefCell, ffi::CStr};
use ricemath_outdoor_sound::{self as r, Float};
use ricemath_outdoor_sound_capi::{self as capi, RmOutdoorsoundErrorDetail as Detail};
/// Invalid function number, argument count, or list length.
pub const RM_OUTDOORSOUND_WASM_BAD_CALL: i32 = 100;
const MAX_ARGS: usize = 16_777_216;
/// A call-list failure or the unchanged C representation of a core failure.
#[derive(Debug)]
pub enum Fault {
    /// Invalid call framing.
    BadCall(&'static str),
    /// Core error with its C argument position.
    Core(capi::Fault),
}
impl Fault {
    fn detail(self) -> Detail {
        match self {
            Self::Core(fault) => fault.detail(),
            Self::BadCall(reason) => {
                let mut detail = Detail {
                    code: RM_OUTDOORSOUND_WASM_BAD_CALL,
                    ..Default::default()
                };
                for (slot, byte) in detail.reason.iter_mut().zip(reason.bytes()) {
                    *slot = core::ffi::c_char::from_ne_bytes([byte]);
                }
                detail
            }
        }
    }
}
/// Function numbers follow the numeric C export order.
#[rustfmt::skip]
pub const FUNCTION_NAMES: [&CStr; 25] = [
    c"saturation_pressure_ratio",     c"molar_concentration_water_vapour",
    c"relaxation_frequency_oxygen",     c"relaxation_frequency_nitrogen",
    c"attenuation_coefficient",     c"barrier_path_difference",
    c"fresnel_number",     c"barrier_attenuation",
    c"kurze_anderson_attenuation",     c"receiver_level",
    c"meteorological_correction",     c"a_weighted_level",
    c"ground_attenuation_alternative",     c"path_length_difference",
    c"specular_cos_angle",     c"two_ray_excess_attenuation",
    c"delany_bazley_impedance",     c"plane_wave_reflection_coefficient",
    c"ray_radius_of_curvature",     c"ray_height",
    c"shadow_zone_distance",     c"point_source_level",
    c"divergence_between",     c"line_source_level",
    c"finite_line_source_level",
];
#[rustfmt::skip]
fn parameters(function: u32) -> &'static [&'static [&'static str]] {
    match function {
        0 => &[&["temperature"]],
        1 => &[&["relative_humidity"], &["temperature"], &["pressure"]],
        2 => &[&["molar_concentration"], &["pressure"]],
        3 => &[&["molar_concentration"], &["temperature"], &["pressure"]],
        4 => &[&["frequency"], &["temperature"], &["relative_humidity"], &["pressure"]],
        5 => &[&["source"], &["edge"], &["receiver"]],
        6 => &[&["path_difference"], &["wavelength"]],
        7 => &[&["path_difference"], &["wavelength"], &["c2"], &["c3"], &["meteorological_factor"]],
        8 => &[&["fresnel_number"]],
        9 => &[&["sound_power_level"], &["directivity_correction"], &["attenuations"], &[]],
        10 => &[&["c0"], &["source_height"], &["receiver_height"], &["distance"]],
        11 => &[&["band_levels"], &[], &["a_corrections"], &[]],
        12 => &[&["mean_height"], &["distance"]],
        13 | 14 => &[&["source_height"], &["receiver_height"], &["distance"]],
        15 => &[&["source_height"], &["receiver_height"], &["distance"], &["wavenumber"], &["reflection"]],
        16 => &[&["frequency"], &["flow_resistivity"]],
        17 => &[&["impedance"], &["cos_angle"]],
        18 => &[&["sound_speed"], &["gradient"], &["launch_angle"]],
        19 => &[&["sound_speed"], &["gradient"], &["launch_angle"], &["distance"]],
        20 => &[&["source_height"], &["receiver_height"], &["sound_speed"], &["gradient"]],
        21 => &[&["sound_power_level"], &["directivity_factor"], &["distance"]],
        22 => &[&["reference_distance"], &["distance"]],
        23 => &[&["sound_power_level"], &["distance"]],
        24 => &[&["sound_power_level"], &["distance"], &["start"], &["end"]],
        _ => &[],
    }
}
fn pack<T: Float>(value: T) -> Vec<f64> {
    vec![value.to_f64()]
}
fn pack_complex<T: Float>(value: r::Complex<T>) -> Vec<f64> {
    vec![value.re.to_f64(), value.im.to_f64()]
}
/// Dispatch a list without performing any acoustic calculation here.
///
/// # Errors
/// Returns `BadCall` for invalid framing and `Core` for core validation failures.
/// Results are empty on failure. Two slices use a leading first-slice length.
#[rustfmt::skip]
pub fn call<T: Float>(function: u32, args: &[f64], out: &mut Vec<f64>) -> Result<(), Fault> {
    out.clear();
    if args.len() > MAX_ARGS || function >= 25 { return Err(Fault::BadCall("unknown function or oversized list")); }
    let (split, args) = if function == 11 {
        let (prefix, tail) = args.split_first().ok_or(Fault::BadCall("missing slice length"))?;
        let count = prefix.to_string().parse::<usize>().map_err(|_| Fault::BadCall("slice length must be a nonnegative integer"))?;
        if count > tail.len() { return Err(Fault::BadCall("slice length exceeds list")); }
        (count, tail)
    } else { (0, args) };
    let values: Vec<T> = args.iter().map(|v| T::from_f64(*v)).collect();
    let result = match (function, values.as_slice()) {
        (0, [temperature]) => r::saturation_pressure_ratio(*temperature).map(pack),
        (1, [relative_humidity, temperature, pressure]) => r::molar_concentration_water_vapour(*relative_humidity, *temperature, *pressure).map(pack),
        (2, [molar_concentration, pressure]) => r::relaxation_frequency_oxygen(*molar_concentration, *pressure).map(pack),
        (3, [molar_concentration, temperature, pressure]) => r::relaxation_frequency_nitrogen(*molar_concentration, *temperature, *pressure).map(pack),
        (4, [frequency, temperature, relative_humidity, pressure]) => r::attenuation_coefficient(*frequency, *temperature, *relative_humidity, *pressure).map(pack),
        (5, [source_0, source_1, edge_0, edge_1, receiver_0, receiver_1]) => r::barrier_path_difference([*source_0, *source_1], [*edge_0, *edge_1], [*receiver_0, *receiver_1]).map(pack),
        (6, [path_difference, wavelength]) => r::fresnel_number(*path_difference, *wavelength).map(pack),
        (7, [path_difference, wavelength, c2, c3, meteorological_factor]) => r::barrier_attenuation(*path_difference, *wavelength, *c2, *c3, *meteorological_factor).map(pack),
        (8, [fresnel_number]) => r::kurze_anderson_attenuation(*fresnel_number).map(pack),
        (9, [sound_power_level, directivity_correction, attenuations @ ..]) => r::receiver_level(*sound_power_level, *directivity_correction, attenuations).map(pack),
        (10, [c0, source_height, receiver_height, distance]) => r::meteorological_correction(*c0, *source_height, *receiver_height, *distance).map(pack),
        (11, all) => { let (bands, corrections) = all.split_at(split); r::a_weighted_level(bands, corrections).map(pack) },
        (12, [mean_height, distance]) => r::ground_attenuation_alternative(*mean_height, *distance).map(pack),
        (13, [source_height, receiver_height, distance]) => r::path_length_difference(*source_height, *receiver_height, *distance).map(pack),
        (14, [source_height, receiver_height, distance]) => r::specular_cos_angle(*source_height, *receiver_height, *distance).map(pack),
        (15, [source_height, receiver_height, distance, wavenumber, reflection_0, reflection_1]) => r::two_ray_excess_attenuation(*source_height, *receiver_height, *distance, *wavenumber, r::Complex::new(*reflection_0, *reflection_1)).map(pack),
        (16, [frequency, flow_resistivity]) => r::delany_bazley_impedance(*frequency, *flow_resistivity).map(pack_complex),
        (17, [impedance_0, impedance_1, cos_angle]) => r::plane_wave_reflection_coefficient(r::Complex::new(*impedance_0, *impedance_1), *cos_angle).map(pack_complex),
        (18, [sound_speed, gradient, launch_angle]) => r::ray_radius_of_curvature(*sound_speed, *gradient, *launch_angle).map(pack),
        (19, [sound_speed, gradient, launch_angle, distance]) => r::ray_height(*sound_speed, *gradient, *launch_angle, *distance).map(pack),
        (20, [source_height, receiver_height, sound_speed, gradient]) => r::shadow_zone_distance(*source_height, *receiver_height, *sound_speed, *gradient).map(pack),
        (21, [sound_power_level, directivity_factor, distance]) => r::point_source_level(*sound_power_level, *directivity_factor, *distance).map(pack),
        (22, [reference_distance, distance]) => r::divergence_between(*reference_distance, *distance).map(pack),
        (23, [sound_power_level, distance]) => r::line_source_level(*sound_power_level, *distance).map(pack),
        (24, [sound_power_level, distance, start, end]) => r::finite_line_source_level(*sound_power_level, *distance, *start, *end).map(pack),
        _ => return Err(Fault::BadCall("wrong argument count")),
    };
    out.extend(result.map_err(|e| Fault::Core(capi::fault_of(&e, parameters(function))))?);
    Ok(())
}
#[derive(Debug, Default)]
struct State {
    args: Vec<f64>,
    out: Vec<f64>,
    detail: Detail,
}
std::thread_local! { static STATE: RefCell<State> = RefCell::new(State::default()); }
fn run<T: Float>(function: u32) -> i32 {
    STATE.with_borrow_mut(|s| {
        s.detail = call::<T>(function, &s.args, &mut s.out)
            .err()
            .map_or_else(Detail::default, Fault::detail);
        s.detail.code
    })
}
fn address<T>(ptr: *const T) -> u32 {
    u32::try_from(ptr as usize).unwrap_or(0)
}
macro_rules! export {
    ($doc:literal, $name:ident($($arg:ident: $ty:ty),*) -> $result:ty $body:block) => {
        #[doc = $doc]
        // SAFETY: each symbol has the documented scalar C ABI and unique export name.
        #[unsafe(no_mangle)]
        pub extern "C" fn $name($($arg: $ty),*) -> $result $body
    };
}
type PropagateFn<T> = unsafe extern "C" fn(
    *const T,
    *const T,
    *const T,
    *mut capi::RmOutdoorsoundUncertain<T>,
    *mut T,
    *mut Detail,
) -> i32;
/// Layout of the argument list: `N` values, `N` standard deviations, then (optional) an `N * N`
/// row-major correlation matrix. Each output writes `value, std_dev, note, gradient (N)`.
/// The note is the C note: bits 0 to 7 the kind, bits 8 to 15 the 1-based input of a near limit.
fn run_propagate<T: Float + Copy, const N: usize, const K: usize>(
    args: &[f64],
    f: PropagateFn<T>,
    out: &mut Vec<f64>,
    detail: &mut Detail,
) -> i32 {
    let plain = 2 * N;
    if args.len() != plain && args.len() != plain + N * N {
        *detail = Fault::BadCall("wrong argument count").detail();
        return detail.code;
    }
    let values: Vec<T> = args.iter().map(|v| T::from_f64(*v)).collect();
    let correlation: *const T = values
        .get(plain..)
        .filter(|c| !c.is_empty())
        .map_or(core::ptr::null(), <[T]>::as_ptr);
    let deviations: *const T = values.get(N..).map_or(core::ptr::null(), <[T]>::as_ptr);
    let mut rows = vec![
        capi::RmOutdoorsoundUncertain {
            value: T::ZERO,
            std_dev: T::ZERO,
            note: 0,
            reserved: 0
        };
        K
    ];
    let mut gradient = vec![T::ZERO; K * N];
    *detail = Detail::default();
    // SAFETY: the pointers address `N` values, `N` deviations, a null or `N * N` correlation floats,
    // `K` output rows and `K * N` gradient floats, none overlapping; `detail` is writable.
    let status = unsafe {
        f(
            values.as_ptr(),
            deviations,
            correlation,
            rows.as_mut_ptr(),
            gradient.as_mut_ptr(),
            detail,
        )
    };
    if status == 0 {
        for (row, grad) in rows.iter().zip(gradient.chunks(N)) {
            out.extend([
                row.value.to_f64(),
                row.std_dev.to_f64(),
                f64::from(row.note),
            ]);
            out.extend(grad.iter().map(|g| g.to_f64()));
        }
    }
    status
}
macro_rules! propagate_table {
    ($(($number:literal, $n:literal, $k:literal, $f64:ident, $f32:ident)),* $(,)?) => {
        /// Propagate uncertainty through function `function` in f64 or f32 precision.
        fn propagate(function: u32, single: bool, args: &[f64], out: &mut Vec<f64>, detail: &mut Detail) -> i32 {
            out.clear();
            match function {
                $($number => if single { run_propagate::<f32, $n, $k>(args, capi::$f32, out, detail) } else { run_propagate::<f64, $n, $k>(args, capi::$f64, out, detail) },)*
                _ => { *detail = Fault::BadCall("function has no uncertainty form").detail(); detail.code }
            }
        }
        /// Input count and output count of each function with an uncertainty form.
        pub const fn propagate_shape(function: u32) -> Option<(u32, u32)> {
            match function { $($number => Some(($n, $k)),)* _ => None }
        }
    };
}
propagate_table!(
    (
        0,
        1,
        1,
        rm_outdoorsound_saturation_pressure_ratio_propagate,
        rm_outdoorsound_saturation_pressure_ratio_propagate_f32
    ),
    (
        1,
        3,
        1,
        rm_outdoorsound_molar_concentration_water_vapour_propagate,
        rm_outdoorsound_molar_concentration_water_vapour_propagate_f32
    ),
    (
        2,
        2,
        1,
        rm_outdoorsound_relaxation_frequency_oxygen_propagate,
        rm_outdoorsound_relaxation_frequency_oxygen_propagate_f32
    ),
    (
        3,
        3,
        1,
        rm_outdoorsound_relaxation_frequency_nitrogen_propagate,
        rm_outdoorsound_relaxation_frequency_nitrogen_propagate_f32
    ),
    (
        4,
        4,
        1,
        rm_outdoorsound_attenuation_coefficient_propagate,
        rm_outdoorsound_attenuation_coefficient_propagate_f32
    ),
    (
        5,
        6,
        1,
        rm_outdoorsound_barrier_path_difference_propagate,
        rm_outdoorsound_barrier_path_difference_propagate_f32
    ),
    (
        6,
        2,
        1,
        rm_outdoorsound_fresnel_number_propagate,
        rm_outdoorsound_fresnel_number_propagate_f32
    ),
    (
        7,
        5,
        1,
        rm_outdoorsound_barrier_attenuation_propagate,
        rm_outdoorsound_barrier_attenuation_propagate_f32
    ),
    (
        8,
        1,
        1,
        rm_outdoorsound_kurze_anderson_attenuation_propagate,
        rm_outdoorsound_kurze_anderson_attenuation_propagate_f32
    ),
    (
        10,
        4,
        1,
        rm_outdoorsound_meteorological_correction_propagate,
        rm_outdoorsound_meteorological_correction_propagate_f32
    ),
    (
        12,
        2,
        1,
        rm_outdoorsound_ground_attenuation_alternative_propagate,
        rm_outdoorsound_ground_attenuation_alternative_propagate_f32
    ),
    (
        13,
        3,
        1,
        rm_outdoorsound_path_length_difference_propagate,
        rm_outdoorsound_path_length_difference_propagate_f32
    ),
    (
        14,
        3,
        1,
        rm_outdoorsound_specular_cos_angle_propagate,
        rm_outdoorsound_specular_cos_angle_propagate_f32
    ),
    (
        15,
        6,
        1,
        rm_outdoorsound_two_ray_excess_attenuation_propagate,
        rm_outdoorsound_two_ray_excess_attenuation_propagate_f32
    ),
    (
        16,
        2,
        2,
        rm_outdoorsound_delany_bazley_impedance_propagate,
        rm_outdoorsound_delany_bazley_impedance_propagate_f32
    ),
    (
        17,
        3,
        2,
        rm_outdoorsound_plane_wave_reflection_coefficient_propagate,
        rm_outdoorsound_plane_wave_reflection_coefficient_propagate_f32
    ),
    (
        18,
        3,
        1,
        rm_outdoorsound_ray_radius_of_curvature_propagate,
        rm_outdoorsound_ray_radius_of_curvature_propagate_f32
    ),
    (
        19,
        4,
        1,
        rm_outdoorsound_ray_height_propagate,
        rm_outdoorsound_ray_height_propagate_f32
    ),
    (
        20,
        4,
        1,
        rm_outdoorsound_shadow_zone_distance_propagate,
        rm_outdoorsound_shadow_zone_distance_propagate_f32
    ),
    (
        21,
        3,
        1,
        rm_outdoorsound_point_source_level_propagate,
        rm_outdoorsound_point_source_level_propagate_f32
    ),
    (
        22,
        2,
        1,
        rm_outdoorsound_divergence_between_propagate,
        rm_outdoorsound_divergence_between_propagate_f32
    ),
    (
        23,
        2,
        1,
        rm_outdoorsound_line_source_level_propagate,
        rm_outdoorsound_line_source_level_propagate_f32
    ),
    (
        24,
        4,
        1,
        rm_outdoorsound_finite_line_source_level_propagate,
        rm_outdoorsound_finite_line_source_level_propagate_f32
    ),
);
fn run_uncertain(function: u32, single: bool) -> i32 {
    STATE.with_borrow_mut(|s| {
        let State { args, out, detail } = s;
        propagate(function, single, args, out, detail)
    })
}
export!("Allocate a writable f64 argument list; zero means an invalid count.", rm_outdoorsound_wasm_args(count: u32) -> u32 {
    STATE.with_borrow_mut(|s| {
        s.out.clear();
        if count > 16_777_216 { s.args.clear(); s.detail = Fault::BadCall("oversized list").detail(); return 0; }
        s.args.resize(usize::try_from(count).unwrap_or(0), 0.0);
        s.detail = Detail::default();
        address(s.args.as_ptr())
    })
});
export!("Evaluate arguments in f64 precision.", rm_outdoorsound_wasm_call(function: u32) -> i32 { run::<f64>(function) });
export!("Round float arguments to f32, evaluate, and widen results to f64.", rm_outdoorsound_wasm_call_f32(function: u32) -> i32 { run::<f32>(function) });
export!("Propagate uncertainty in f64 precision; the list holds values, deviations and an optional correlation matrix.", rm_outdoorsound_wasm_propagate(function: u32) -> i32 { run_uncertain(function, false) });
export!("Propagate uncertainty in f32 precision; results are widened to f64.", rm_outdoorsound_wasm_propagate_f32(function: u32) -> i32 { run_uncertain(function, true) });
export!("Number of inputs of a function with an uncertainty form, or zero.", rm_outdoorsound_wasm_propagate_inputs(function: u32) -> u32 { propagate_shape(function).map_or(0, |s| s.0) });
export!("Number of outputs of a function with an uncertainty form, or zero.", rm_outdoorsound_wasm_propagate_outputs(function: u32) -> u32 { propagate_shape(function).map_or(0, |s| s.1) });
export!("Address of the result list, valid until the next allocation or call.", rm_outdoorsound_wasm_result_ptr() -> u32 { STATE.with_borrow(|s| address(s.out.as_ptr())) });
export!("Number of f64 results.", rm_outdoorsound_wasm_result_len() -> u32 { STATE.with_borrow(|s| u32::try_from(s.out.len()).unwrap_or(0)) });
export!("Address of the C error detail record, overwritten by allocation or call.", rm_outdoorsound_wasm_error_ptr() -> u32 { STATE.with_borrow(|s| address(core::ptr::from_ref(&s.detail))) });
export!("Number of numbered operations.", rm_outdoorsound_wasm_function_count() -> u32 { 25 });
export!("Address of a zero-terminated name, or zero for an unknown number.", rm_outdoorsound_wasm_function_name(function: u32) -> u32 {
    usize::try_from(function).ok().and_then(|i| FUNCTION_NAMES.get(i)).map_or(0, |s| address(s.as_ptr()))
});
export!("Address of a static status kind name.", rm_outdoorsound_wasm_status_name(status: i32) -> u32 {
    if status == RM_OUTDOORSOUND_WASM_BAD_CALL { address(c"bad_call".as_ptr()) } else { address(capi::rm_outdoorsound_error_kind_name(status)) }
});
export!("Address of the zero-terminated core version.", rm_outdoorsound_wasm_version() -> u32 { address(capi::rm_outdoorsound_version()) });
#[cfg(test)]
#[rustfmt::skip]
mod tests {
    use super::*;
    // Given valid lists, both precisions must return the direct core bits for every operation.
    macro_rules! check {
            ($number:expr, $name:ident, [$($arg:expr),*], |$v:ident| $direct:expr) => { check!($number, $name, [$($arg),*], |$v| $direct, pack); };
            ($number:expr, $name:ident, [$($arg:expr),*], |$v:ident| $direct:expr, $pack:ident) => { #[test] fn $name() {
                let args: &[f64] = &[$($arg),*];
                let mut out = Vec::new();
                let $v: Vec<f64> = args.to_vec();
                let expected = $direct.map($pack).unwrap();
                call::<f64>($number, args, &mut out).unwrap();
                STATE.with_borrow_mut(|s| s.args = args.to_vec());
                assert_eq!(rm_outdoorsound_wasm_call($number), 0);
                STATE.with_borrow(|s| assert_eq!(s.out.iter().map(|x| x.to_bits()).collect::<Vec<_>>(), expected.iter().map(|x| x.to_bits()).collect::<Vec<_>>()));
                assert_eq!(out.iter().map(|x| x.to_bits()).collect::<Vec<_>>(), expected.iter().map(|x| x.to_bits()).collect::<Vec<_>>());
                assert_eq!(FUNCTION_NAMES[usize::try_from($number).unwrap()].to_bytes(), stringify!($name).as_bytes());
                let $v: Vec<f32> = args.iter().map(|x| f32::from_f64(*x)).collect();
                let expected = $direct.map($pack).unwrap();
                STATE.with_borrow_mut(|s| s.args = args.to_vec());
                assert_eq!(rm_outdoorsound_wasm_call_f32($number), 0);
                STATE.with_borrow(|s| assert_eq!(s.out.iter().map(|x| x.to_bits()).collect::<Vec<_>>(), expected.iter().map(|x| x.to_bits()).collect::<Vec<_>>()));
            } };
        }
        check!(1, molar_concentration_water_vapour, [70.1, 293.15, 101_325.1], |v| r::molar_concentration_water_vapour(v[0],v[1],v[2]));
        check!(5, barrier_path_difference, [0.1, 1.1, 5.1, 3.1, 10.1, 1.1], |v| r::barrier_path_difference([v[0],v[1]],[v[2],v[3]],[v[4],v[5]]));
        check!(6, fresnel_number, [0.1, 0.34], |v| r::fresnel_number(v[0],v[1]));
        check!(7, barrier_attenuation, [0.1, 0.34, 20.1, 1.1, 0.9], |v| r::barrier_attenuation(v[0],v[1],v[2],v[3],v[4]));
        check!(8, kurze_anderson_attenuation, [1.1], |v| r::kurze_anderson_attenuation(v[0]));
        check!(9, receiver_level, [90.1, 3.1, 2.1, 4.1], |v| r::receiver_level(v[0],v[1],&v[2..]));
        check!(11, a_weighted_level, [2.0, 70.1, 65.1, -3.1, -1.1], |v| r::a_weighted_level(&v[1..3],&v[3..]));
        check!(12, ground_attenuation_alternative, [1.1, 100.1], |v| r::ground_attenuation_alternative(v[0],v[1]));
        check!(13, path_length_difference, [2.1, 1.1, 100.1], |v| r::path_length_difference(v[0],v[1],v[2]));
        check!(14, specular_cos_angle, [2.1, 1.1, 100.1], |v| r::specular_cos_angle(v[0],v[1],v[2]));
        check!(15, two_ray_excess_attenuation, [2.1, 1.1, 100.1, 3.1, 0.5, -0.1], |v| r::two_ray_excess_attenuation(v[0],v[1],v[2],v[3],r::Complex::new(v[4],v[5])));
        check!(16, delany_bazley_impedance, [1000.1, 20000.1], |v| r::delany_bazley_impedance(v[0],v[1]), pack_complex);
        check!(17, plane_wave_reflection_coefficient, [2.1, -1.1, 0.5], |v| r::plane_wave_reflection_coefficient(r::Complex::new(v[0],v[1]),v[2]), pack_complex);
        check!(18, ray_radius_of_curvature, [340.1, 0.1, 0.2], |v| r::ray_radius_of_curvature(v[0],v[1],v[2]));
        check!(19, ray_height, [340.1, 0.1, 0.2, 100.1], |v| r::ray_height(v[0],v[1],v[2],v[3]));
        check!(20, shadow_zone_distance, [2.1, 1.1, 340.1, -0.1], |v| r::shadow_zone_distance(v[0],v[1],v[2],v[3]));
        check!(21, point_source_level, [90.1, 1.1, 10.1], |v| r::point_source_level(v[0],v[1],v[2]));
        check!(22, divergence_between, [1.1, 10.1], |v| r::divergence_between(v[0],v[1]));
        check!(23, line_source_level, [90.1, 10.1], |v| r::line_source_level(v[0],v[1]));
        check!(24, finite_line_source_level, [90.1, 10.1, -5.1, 5.1], |v| r::finite_line_source_level(v[0],v[1],v[2],v[3]));
    // Given each withdrawn function, the call returns the withdrawn error in both precisions and its uncertainty form too.
    #[test]
    fn withdrawn_functions_return_the_error() {
        for (function, args) in [(0, vec![293.15]), (2, vec![1.1, 101_325.1]), (3, vec![1.1, 293.15, 101_325.1]), (4, vec![1000.1, 293.15, 70.1, 101_325.1]), (10, vec![3.1, 2.1, 1.1, 100.1])] {
            for single in [false, true] {
                STATE.with_borrow_mut(|s| s.args.clone_from(&args));
                let status = if single { rm_outdoorsound_wasm_call_f32(function) } else { rm_outdoorsound_wasm_call(function) };
                assert_ne!(status, 0);
                assert_ne!(status, RM_OUTDOORSOUND_WASM_BAD_CALL);
                STATE.with_borrow(|s| assert_eq!(s.out.len(), 0));
            }
        }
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
                STATE.with_borrow(|s| { assert_eq!(s.detail.field, expected.field); assert_eq!(s.out.len(), 0); });
            }
        }
    }
    #[test]
    fn names_match_c_exports() {
        let names: Vec<_> = include_str!("../../capi/src/lib.rs").lines().filter(|l| l.starts_with("export!(")).map(|l| l.split(", ").nth(1).unwrap().trim_start_matches("rm_outdoorsound_")).collect();
        assert_eq!(names.len(), FUNCTION_NAMES.len());
        for (name, c) in names.iter().zip(FUNCTION_NAMES) { assert_eq!(name.as_bytes(), c.to_bytes()); }
    }
    #[test]
    fn framing_edges_and_success_clear_detail() {
        for (function, args) in [(6, vec![]), (6, vec![1.0, 2.0, 3.0]), (25, vec![]), (11, vec![]), (11, vec![-1.0]), (11, vec![1.5]), (11, vec![f64::NAN]), (11, vec![f64::INFINITY]), (11, vec![16_777_217.0]), (11, vec![2.0, 70.0])] {
            for single in [false, true] {
                STATE.with_borrow_mut(|s| { s.args.clone_from(&args); s.out = vec![123.0]; });
                assert_eq!(if single { run::<f32>(function) } else { run::<f64>(function) }, 100);
                STATE.with_borrow(|s| { assert_eq!(s.out.len(), 0); assert_eq!(s.detail.code, 100); });
            }
        }
        assert_eq!(rm_outdoorsound_wasm_args(16_777_217), 0);
        STATE.with_borrow(|s| { assert_eq!(s.args.len(), 0); assert_eq!(s.detail.code, 100); });
        rm_outdoorsound_wasm_args(1);
        STATE.with_borrow_mut(|s| s.args = vec![0.1, 0.34]);
        assert_eq!(run::<f64>(6), 0);
        STATE.with_borrow(|s| { assert_eq!(s.detail.code, 0); assert_eq!(s.detail.set, 0); assert_eq!(s.detail.field, [0; 32]); assert_eq!(s.detail.reason, [0; 128]); });
        let mut out = vec![1.0];
        assert!(matches!(call::<f64>(0, &vec![0.0; MAX_ARGS + 1], &mut out), Err(Fault::BadCall(_))));
        assert_eq!(out.len(), 0);
    }
    // Given values and deviations, the uncertainty call returns the plain value bits and the core deviation.
    #[test]
    fn propagate_matches_core() {
        let mut out = Vec::new();
        let mut detail = Detail::default();
        let expected = r::spreading::divergence_between_propagate(&[1.1_f64, 10.1], &[0.05_f64, 0.5], None).unwrap();
        assert_eq!(propagate(22, false, &[1.1, 10.1, 0.05, 0.5], &mut out, &mut detail), 0);
        assert_eq!(out.len(), 5);
        assert_eq!(out[0].to_bits(), r::divergence_between(1.1_f64, 10.1).unwrap().to_bits());
        assert_eq!(out[1].to_bits(), expected.output.std_dev.to_bits());
        assert_eq!(out[3].to_bits(), expected.gradient[0].to_bits());
        // Two outputs, a correlation matrix and the f32 form.
        assert_eq!(propagate(16, false, &[1000.0, 20000.0, 1.0, 100.0, 1.0, 0.0, 0.0, 1.0], &mut out, &mut detail), 0);
        assert_eq!(out.len(), 10);
        assert_eq!(propagate(16, true, &[1000.0, 20000.0, 1.0, 100.0], &mut out, &mut detail), 0);
        assert_eq!(out.len(), 10);
        // Failures: bad deviation, bad count, bad correlation, unknown function, no uncertainty form.
        assert_eq!(propagate(22, false, &[1.1, 10.1, -1.0, 0.5], &mut out, &mut detail) & 0xff, 6);
        assert_eq!(out.len(), 0);
        assert_eq!(propagate(22, false, &[1.1], &mut out, &mut detail), 100);
        assert_ne!(propagate(1, false, &[50.0, 293.15, 101_325.0, 1.0, 1.0, 1.0, 1.0, 0.0, 0.0, 0.0, 1.0, 0.0, 0.0, 0.0, 1.0][..12], &mut out, &mut detail), 0);
        assert_eq!(propagate(9, false, &[1.0], &mut out, &mut detail), 100);
        assert_eq!(propagate_shape(16), Some((2, 2)));
        assert_eq!(propagate_shape(11), None);
    }
    #[test]
    fn bad_call_clears_results() {
        let mut out = vec![99.0];
        assert!(call::<f64>(6, &[], &mut out).is_err());
        assert_eq!(out.len(), 0);
        assert_eq!(run::<f64>(u32::MAX), RM_OUTDOORSOUND_WASM_BAD_CALL);
    }
}
