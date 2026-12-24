//! C boundary for the `_propagate` calls: arrays of values and standard deviations in, one or
//! two outputs with a note and the full gradient out. Outputs are written only on success.
use super::{
    Fault, RM_OUTDOORSOUND_NULL_POINTER, RmOutdoorsoundErrorDetail, fault_of, finish, positioned,
};
use core::ffi::c_char;
use ricemath_outdoor_sound::uncertain::{Propagated, Uncertain, UncertainError, WarningKind};
use ricemath_outdoor_sound::{Complex, Float};

/// A standard deviation is negative, infinite or NaN.
pub const RM_OUTDOORSOUND_BAD_STD_DEV: i32 = 6;
/// The correlation matrix is not valid.
pub const RM_OUTDOORSOUND_BAD_CORRELATION: i32 = 7;
/// No output is available.
pub const RM_OUTDOORSOUND_UNAVAILABLE: i32 = 8;
/// Note kind: no note.
pub const RM_OUTDOOR_SOUND_NOTE_NONE: u32 = 0;
/// Note kind: the nominal point is near a limit or corner. Bits 8 to 15 hold the 1-based input.
pub const RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT: u32 = 1;
/// Note kind: the output is unavailable.
pub const RM_OUTDOOR_SOUND_NOTE_UNAVAILABLE: u32 = 2;

/// One output: value, standard deviation, note and a reserved word (zero).
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmOutdoorsoundUncertain<T> {
    /// The value, with the bits of the plain call.
    pub value: T,
    /// The standard deviation.
    pub std_dev: T,
    /// The encoded note.
    pub note: u32,
    /// Reserved, zero.
    pub reserved: u32,
}

fn note_of<T>(output: &Uncertain<T>, names: &[&str]) -> u32 {
    let Some(w) = output.warning else { return 0 };
    let index = names
        .iter()
        .position(|n| *n == w.input)
        .map_or(0, |p| u32::try_from(p + 1).unwrap_or(0));
    match w.kind {
        WarningKind::NearLimit => RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT | (index << 8),
        _ => 0,
    }
}

/// A result with one or more outputs.
trait Outputs<T, const N: usize> {
    /// Write the outputs and, when not null, the gradient rows.
    ///
    /// # Safety
    /// `out` must be valid for one output per row and `grad` null or valid for `N` floats per row.
    unsafe fn write(self, names: &[&str; N], out: *mut RmOutdoorsoundUncertain<T>, grad: *mut T);
}

unsafe fn write_row<T: Copy, const N: usize>(
    p: &Propagated<T, N>,
    row: usize,
    names: &[&str; N],
    out: *mut RmOutdoorsoundUncertain<T>,
    grad: *mut T,
) {
    let entry = RmOutdoorsoundUncertain {
        value: p.output.value,
        std_dev: p.output.std_dev,
        note: note_of(&p.output, names),
        reserved: 0,
    };
    // SAFETY: the caller guarantees `out` holds `row + 1` outputs.
    let slot = out.wrapping_add(row);
    // SAFETY: `slot` is inside the caller's output array.
    unsafe { slot.write(entry) };
    if !grad.is_null() {
        for (i, g) in p.gradient.iter().enumerate() {
            // SAFETY: the caller guarantees `grad` holds `(row + 1) * N` floats.
            let slot = grad.wrapping_add(row * N + i);
            // SAFETY: `slot` is inside the caller's gradient array.
            unsafe { slot.write(*g) };
        }
    }
}

impl<T: Copy, const N: usize> Outputs<T, N> for Propagated<T, N> {
    unsafe fn write(self, names: &[&str; N], out: *mut RmOutdoorsoundUncertain<T>, grad: *mut T) {
        // SAFETY: forwarded from the caller.
        unsafe { write_row(&self, 0, names, out, grad) }
    }
}

impl<T: Copy, const N: usize> Outputs<T, N> for Complex<Propagated<T, N>> {
    unsafe fn write(self, names: &[&str; N], out: *mut RmOutdoorsoundUncertain<T>, grad: *mut T) {
        // SAFETY: forwarded from the caller.
        unsafe { write_row(&self.re, 0, names, out, grad) };
        // SAFETY: forwarded from the caller.
        unsafe { write_row(&self.im, 1, names, out, grad) };
    }
}

fn uncertain_fault(e: &UncertainError, names: &[&str]) -> Fault {
    let position = |name: &str| names.iter().position(|n| *n == name);
    match *e {
        UncertainError::BadStdDev { input } => Fault {
            code: position(input).map_or(RM_OUTDOORSOUND_BAD_STD_DEV, |p| {
                positioned(RM_OUTDOORSOUND_BAD_STD_DEV, p)
            }),
            field: if position(input).is_some() {
                input
            } else {
                "std_devs"
            },
            reason: "the standard deviation is negative, infinite or NaN",
        },
        UncertainError::BadCorrelation { reason } => Fault {
            code: RM_OUTDOORSOUND_BAD_CORRELATION,
            field: "correlation",
            reason,
        },
        UncertainError::Unavailable(u) => Fault {
            code: RM_OUTDOORSOUND_UNAVAILABLE,
            field: "",
            reason: u.reason,
        },
        UncertainError::Plain(ref plain) => fault_of(plain, &[]),
        _ => Fault {
            code: super::RM_OUTDOORSOUND_UNKNOWN_ERROR,
            field: "",
            reason: "unknown error",
        },
    }
}

/// The common body of every `_propagate` export.
///
/// # Safety
/// `values` and `std_devs` address `N` floats; `correlation` is null or addresses `N * N`
/// floats, row-major; `out` addresses `K` outputs; `out_grad` is null or addresses `K * N`
/// floats; `detail` is null or writable; no two of them overlap.
unsafe fn call<T, O, const N: usize>(
    [values, std_devs, correlation]: [*const T; 3],
    out: *mut RmOutdoorsoundUncertain<T>,
    out_grad: *mut T,
    detail: *mut RmOutdoorsoundErrorDetail,
    names: &[&'static str; N],
    f: impl FnOnce(&[T; N], &[T; N], Option<&[[T; N]; N]>) -> Result<O, UncertainError>,
) -> i32
where
    T: Float + Copy,
    O: Outputs<T, N>,
{
    let nulls = [
        (values.is_null(), "values"),
        (std_devs.is_null(), "std_devs"),
        (out.is_null(), "out"),
    ];
    let result = if let Some((position, (_, name))) =
        nulls.iter().enumerate().find(|(_, (null, _))| *null)
    {
        Err(Fault {
            code: positioned(RM_OUTDOORSOUND_NULL_POINTER, position),
            field: name,
            reason: "the pointer is null",
        })
    } else {
        // SAFETY: not null; the caller supplies N readable floats, aligned like `T`.
        let v = unsafe { &*values.cast::<[T; N]>() };
        // SAFETY: as above.
        let s = unsafe { &*std_devs.cast::<[T; N]>() };
        let r = if correlation.is_null() {
            None
        } else {
            // SAFETY: the caller supplies N * N readable floats, row-major.
            Some(unsafe { &*correlation.cast::<[[T; N]; N]>() })
        };
        let run = || f(v, s, r);
        #[cfg(feature = "std")]
        let computed =
            std::panic::catch_unwind(core::panic::AssertUnwindSafe(run)).map_err(|_| Fault {
                code: super::RM_OUTDOORSOUND_PANIC,
                field: "",
                reason: "the library had an internal error",
            });
        #[cfg(not(feature = "std"))]
        let computed: Result<_, Fault> = Ok(run());
        computed
            .and_then(|r| r.map_err(|e| uncertain_fault(&e, names)))
            .map(|o| {
                // SAFETY: the caller guarantees the output storage; nothing is written before success.
                unsafe { o.write(names, out, out_grad) }
            })
    };
    // SAFETY: the caller guarantees `detail` is writable or null.
    unsafe { finish(result, detail) }
}

macro_rules! propagate {
    ($doc:literal, $f64:ident, $f32:ident, $path:path, [$($name:literal),*]) => {
        propagate!(@one $doc, $f64, f64, $path, [$($name),*]);
        propagate!(@one $doc, $f32, f32, $path, [$($name),*]);
    };
    (@one $doc:literal, $fname:ident, $t:ty, $path:path, [$($name:literal),*]) => {
        #[doc = $doc]
        ///
        /// # Safety
        /// `values` and `std_devs` address one float for each input. `correlation` is null
        /// (no correlation) or addresses the row-major matrix. `out` addresses the outputs and
        /// `out_grad` is null or addresses one row of gradient for each output. Detail may be null.
        /// No two objects overlap.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $fname(
            values: *const $t,
            std_devs: *const $t,
            correlation: *const $t,
            out: *mut RmOutdoorsoundUncertain<$t>,
            out_grad: *mut $t,
            detail: *mut RmOutdoorsoundErrorDetail,
        ) -> i32 {
            // SAFETY: the contract above is the contract of `call`.
            unsafe {
                call([values, std_devs, correlation], out, out_grad, detail, &[$($name),*], |v, s, r| $path(v, s, r))
            }
        }
    };
}

/// Return static text for an encoded note.
#[must_use]
#[unsafe(no_mangle)]
pub extern "C" fn rm_outdoor_sound_note_text(note: u32) -> *const c_char {
    match note & 255 {
        RM_OUTDOOR_SOUND_NOTE_NONE => c"none",
        RM_OUTDOOR_SOUND_NOTE_NEAR_LIMIT => {
            c"near_limit: the point is within 2 standard deviations of a limit or near a corner"
        }
        RM_OUTDOOR_SOUND_NOTE_UNAVAILABLE => {
            c"unavailable: the output has no valid standard deviation"
        }
        _ => c"unknown note",
    }
    .as_ptr()
}

propagate!(
    "Propagates uncertainty through `saturation_pressure_ratio`: 1 inputs, 1 output.",
    rm_outdoorsound_saturation_pressure_ratio_propagate,
    rm_outdoorsound_saturation_pressure_ratio_propagate_f32,
    ricemath_outdoor_sound::absorption::saturation_pressure_ratio_propagate,
    ["temperature"]
);
propagate!(
    "Propagates uncertainty through `molar_concentration_water_vapour`: 3 inputs, 1 output.",
    rm_outdoorsound_molar_concentration_water_vapour_propagate,
    rm_outdoorsound_molar_concentration_water_vapour_propagate_f32,
    ricemath_outdoor_sound::absorption::molar_concentration_water_vapour_propagate,
    ["relative_humidity", "temperature", "pressure"]
);
propagate!(
    "Propagates uncertainty through `relaxation_frequency_oxygen`: 2 inputs, 1 output.",
    rm_outdoorsound_relaxation_frequency_oxygen_propagate,
    rm_outdoorsound_relaxation_frequency_oxygen_propagate_f32,
    ricemath_outdoor_sound::absorption::relaxation_frequency_oxygen_propagate,
    ["molar_concentration", "pressure"]
);
propagate!(
    "Propagates uncertainty through `relaxation_frequency_nitrogen`: 3 inputs, 1 output.",
    rm_outdoorsound_relaxation_frequency_nitrogen_propagate,
    rm_outdoorsound_relaxation_frequency_nitrogen_propagate_f32,
    ricemath_outdoor_sound::absorption::relaxation_frequency_nitrogen_propagate,
    ["molar_concentration", "temperature", "pressure"]
);
propagate!(
    "Propagates uncertainty through `attenuation_coefficient`: 4 inputs, 1 output.",
    rm_outdoorsound_attenuation_coefficient_propagate,
    rm_outdoorsound_attenuation_coefficient_propagate_f32,
    ricemath_outdoor_sound::absorption::attenuation_coefficient_propagate,
    ["frequency", "temperature", "relative_humidity", "pressure"]
);
propagate!(
    "Propagates uncertainty through `fresnel_number`: 2 inputs, 1 output.",
    rm_outdoorsound_fresnel_number_propagate,
    rm_outdoorsound_fresnel_number_propagate_f32,
    ricemath_outdoor_sound::barrier::fresnel_number_propagate,
    ["path_difference", "wavelength"]
);
propagate!(
    "Propagates uncertainty through `barrier_attenuation`: 5 inputs, 1 output.",
    rm_outdoorsound_barrier_attenuation_propagate,
    rm_outdoorsound_barrier_attenuation_propagate_f32,
    ricemath_outdoor_sound::barrier::barrier_attenuation_propagate,
    [
        "path_difference",
        "wavelength",
        "c2",
        "c3",
        "meteorological_factor"
    ]
);
propagate!(
    "Propagates uncertainty through `barrier_path_difference`: 6 inputs, 1 output.",
    rm_outdoorsound_barrier_path_difference_propagate,
    rm_outdoorsound_barrier_path_difference_propagate_f32,
    ricemath_outdoor_sound::barrier::barrier_path_difference_propagate,
    [
        "source_x",
        "source_y",
        "edge_x",
        "edge_y",
        "receiver_x",
        "receiver_y"
    ]
);
propagate!(
    "Propagates uncertainty through `kurze_anderson_attenuation`: 1 inputs, 1 output.",
    rm_outdoorsound_kurze_anderson_attenuation_propagate,
    rm_outdoorsound_kurze_anderson_attenuation_propagate_f32,
    ricemath_outdoor_sound::barrier::kurze_anderson_attenuation_propagate,
    ["fresnel_number"]
);
propagate!(
    "Propagates uncertainty through `meteorological_correction`: 4 inputs, 1 output.",
    rm_outdoorsound_meteorological_correction_propagate,
    rm_outdoorsound_meteorological_correction_propagate_f32,
    ricemath_outdoor_sound::budget::meteorological_correction_propagate,
    ["c0", "source_height", "receiver_height", "distance"]
);
propagate!(
    "Propagates uncertainty through `ground_attenuation_alternative`: 2 inputs, 1 output.",
    rm_outdoorsound_ground_attenuation_alternative_propagate,
    rm_outdoorsound_ground_attenuation_alternative_propagate_f32,
    ricemath_outdoor_sound::budget::ground_attenuation_alternative_propagate,
    ["mean_height", "distance"]
);
propagate!(
    "Propagates uncertainty through `path_length_difference`: 3 inputs, 1 output.",
    rm_outdoorsound_path_length_difference_propagate,
    rm_outdoorsound_path_length_difference_propagate_f32,
    ricemath_outdoor_sound::ground::path_length_difference_propagate,
    ["source_height", "receiver_height", "distance"]
);
propagate!(
    "Propagates uncertainty through `specular_cos_angle`: 3 inputs, 1 output.",
    rm_outdoorsound_specular_cos_angle_propagate,
    rm_outdoorsound_specular_cos_angle_propagate_f32,
    ricemath_outdoor_sound::ground::specular_cos_angle_propagate,
    ["source_height", "receiver_height", "distance"]
);
propagate!(
    "Propagates uncertainty through `two_ray_excess_attenuation`: 6 inputs, 1 output.",
    rm_outdoorsound_two_ray_excess_attenuation_propagate,
    rm_outdoorsound_two_ray_excess_attenuation_propagate_f32,
    ricemath_outdoor_sound::ground::two_ray_excess_attenuation_propagate,
    [
        "source_height",
        "receiver_height",
        "distance",
        "wavenumber",
        "reflection_re",
        "reflection_im"
    ]
);
propagate!(
    "Propagates uncertainty through `delany_bazley_impedance`: 2 inputs, 2 outputs.",
    rm_outdoorsound_delany_bazley_impedance_propagate,
    rm_outdoorsound_delany_bazley_impedance_propagate_f32,
    ricemath_outdoor_sound::reflection::delany_bazley_impedance_propagate,
    ["frequency", "flow_resistivity"]
);
propagate!(
    "Propagates uncertainty through `plane_wave_reflection_coefficient`: 3 inputs, 2 outputs.",
    rm_outdoorsound_plane_wave_reflection_coefficient_propagate,
    rm_outdoorsound_plane_wave_reflection_coefficient_propagate_f32,
    ricemath_outdoor_sound::reflection::plane_wave_reflection_coefficient_propagate,
    ["impedance_re", "impedance_im", "cos_angle"]
);
propagate!(
    "Propagates uncertainty through `ray_radius_of_curvature`: 3 inputs, 1 output.",
    rm_outdoorsound_ray_radius_of_curvature_propagate,
    rm_outdoorsound_ray_radius_of_curvature_propagate_f32,
    ricemath_outdoor_sound::refraction::ray_radius_of_curvature_propagate,
    ["sound_speed", "gradient", "launch_angle"]
);
propagate!(
    "Propagates uncertainty through `ray_height`: 4 inputs, 1 output.",
    rm_outdoorsound_ray_height_propagate,
    rm_outdoorsound_ray_height_propagate_f32,
    ricemath_outdoor_sound::refraction::ray_height_propagate,
    ["sound_speed", "gradient", "launch_angle", "distance"]
);
propagate!(
    "Propagates uncertainty through `shadow_zone_distance`: 4 inputs, 1 output.",
    rm_outdoorsound_shadow_zone_distance_propagate,
    rm_outdoorsound_shadow_zone_distance_propagate_f32,
    ricemath_outdoor_sound::refraction::shadow_zone_distance_propagate,
    [
        "source_height",
        "receiver_height",
        "sound_speed",
        "gradient"
    ]
);
propagate!(
    "Propagates uncertainty through `point_source_level`: 3 inputs, 1 output.",
    rm_outdoorsound_point_source_level_propagate,
    rm_outdoorsound_point_source_level_propagate_f32,
    ricemath_outdoor_sound::spreading::point_source_level_propagate,
    ["sound_power_level", "directivity_factor", "distance"]
);
propagate!(
    "Propagates uncertainty through `divergence_between`: 2 inputs, 1 output.",
    rm_outdoorsound_divergence_between_propagate,
    rm_outdoorsound_divergence_between_propagate_f32,
    ricemath_outdoor_sound::spreading::divergence_between_propagate,
    ["reference_distance", "distance"]
);
propagate!(
    "Propagates uncertainty through `line_source_level`: 2 inputs, 1 output.",
    rm_outdoorsound_line_source_level_propagate,
    rm_outdoorsound_line_source_level_propagate_f32,
    ricemath_outdoor_sound::spreading::line_source_level_propagate,
    ["sound_power_level", "distance"]
);
propagate!(
    "Propagates uncertainty through `finite_line_source_level`: 4 inputs, 1 output.",
    rm_outdoorsound_finite_line_source_level_propagate,
    rm_outdoorsound_finite_line_source_level_propagate_f32,
    ricemath_outdoor_sound::spreading::finite_line_source_level_propagate,
    ["sound_power_level", "distance", "start", "end"]
);

/// One measured input: a value and its standard deviation.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmOutdoorsoundMeasured<T> {
    /// The nominal value.
    pub value: T,
    /// The standard deviation.
    pub std_dev: T,
}

/// A measured complex input: real part, then imaginary part.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmOutdoorsoundMeasuredComplex<T> {
    /// The real part.
    pub re: RmOutdoorsoundMeasured<T>,
    /// The imaginary part.
    pub im: RmOutdoorsoundMeasured<T>,
}

/// A complex result: real part, then imaginary part, each with its own note.
#[repr(C)]
#[derive(Clone, Copy, Debug)]
pub struct RmOutdoorsoundUncertainComplex<T> {
    /// The real part.
    pub re: RmOutdoorsoundUncertain<T>,
    /// The imaginary part.
    pub im: RmOutdoorsoundUncertain<T>,
}

/// An input item: pointer to measured numbers, count of numbers, name of the C parameter.
type Item<T> = (*const RmOutdoorsoundMeasured<T>, usize, &'static str);

/// The common body of every `_u` export: gather the measured inputs, then use `call`.
///
/// # Safety
/// Each item pointer is null or addresses its count of measured numbers; `out` and `detail`
/// follow the contract of `call`.
unsafe fn call_u<T, O, const N: usize, const P: usize>(
    items: [Item<T>; P],
    out: *mut RmOutdoorsoundUncertain<T>,
    detail: *mut RmOutdoorsoundErrorDetail,
    names: &[&'static str; N],
    f: impl FnOnce(&[T; N], &[T; N], Option<&[[T; N]; N]>) -> Result<O, UncertainError>,
) -> i32
where
    T: Float + Copy,
    O: Outputs<T, N>,
{
    let null = items
        .iter()
        .enumerate()
        .find(|(_, i)| i.0.is_null())
        .map(|(p, i)| (p, i.2))
        .or_else(|| out.is_null().then_some((P, "out")));
    if let Some((position, field)) = null {
        // SAFETY: the caller guarantees `detail` is writable or null.
        return unsafe {
            finish(
                Err(Fault {
                    code: positioned(RM_OUTDOORSOUND_NULL_POINTER, position),
                    field,
                    reason: "the pointer is null",
                }),
                detail,
            )
        };
    }
    // SAFETY: not null (checked above); the first item holds at least one number.
    let first = unsafe { *items[0].0 };
    let mut values = [first.value; N];
    let mut devs = [first.std_dev; N];
    let mut k = 0;
    for (ptr, count, _) in items {
        for j in 0..count {
            // SAFETY: the caller supplies `count` readable measured numbers at `ptr`.
            let m = unsafe { *ptr.wrapping_add(j) };
            if let (Some(v), Some(d)) = (values.get_mut(k), devs.get_mut(k)) {
                *v = m.value;
                *d = m.std_dev;
            }
            k += 1;
        }
    }
    // SAFETY: both arrays are valid for N floats, `out` was checked, detail per the contract.
    unsafe {
        call(
            [values.as_ptr(), devs.as_ptr(), core::ptr::null()],
            out,
            core::ptr::null_mut(),
            detail,
            names,
            f,
        )
    }
}

macro_rules! mty {
    (r, $t:ty) => { RmOutdoorsoundMeasured<$t> };
    (c, $t:ty) => { *const RmOutdoorsoundMeasuredComplex<$t> };
}
macro_rules! mitem {
    (r, $id:ident, $t:ty) => {
        (core::ptr::addr_of!($id), 1usize, stringify!($id))
    };
    (c, $id:ident, $t:ty) => {
        (
            $id.cast::<RmOutdoorsoundMeasured<$t>>(),
            2usize,
            stringify!($id),
        )
    };
}
macro_rules! oty {
    (1, $t:ty) => { RmOutdoorsoundUncertain<$t> };
    (2, $t:ty) => { RmOutdoorsoundUncertainComplex<$t> };
}

macro_rules! measured {
    ($doc:literal, $f64:ident, $f32:ident, $path:path, $k:tt, [$($name:literal),*], [$($kind:tt $p:ident),*]) => {
        measured!(@one $doc, $f64, f64, $path, $k, [$($name),*], [$($kind $p),*]);
        measured!(@one $doc, $f32, f32, $path, $k, [$($name),*], [$($kind $p),*]);
    };
    (@one $doc:literal, $fname:ident, $t:ty, $path:path, $k:tt, [$($name:literal),*], [$($kind:tt $p:ident),*]) => {
        #[doc = $doc]
        ///
        /// # Safety
        /// Each pointer parameter is valid for one measured object. `out` addresses the output
        /// (two for a complex result). Detail may be null. No two objects overlap.
        #[unsafe(no_mangle)]
        pub unsafe extern "C" fn $fname(
            $($p: mty!($kind, $t),)*
            out: *mut oty!($k, $t),
            detail: *mut RmOutdoorsoundErrorDetail,
        ) -> i32 {
            // SAFETY: the contract above is the contract of `call_u`.
            unsafe {
                call_u(
                    [$(mitem!($kind, $p, $t)),*],
                    out.cast::<RmOutdoorsoundUncertain<$t>>(),
                    detail,
                    &[$($name),*],
                    |v, s, r| $path(v, s, r),
                )
            }
        }
    };
}

measured!(
    "Measured call of `saturation_pressure_ratio`: 1 inputs, 1 output.",
    rm_outdoor_sound_saturation_pressure_ratio_u,
    rm_outdoor_sound_saturation_pressure_ratio_f32_u,
    ricemath_outdoor_sound::absorption::saturation_pressure_ratio_propagate,
    1,
    ["temperature"],
    [r temperature]
);
measured!(
    "Measured call of `molar_concentration_water_vapour`: 3 inputs, 1 output.",
    rm_outdoor_sound_molar_concentration_water_vapour_u,
    rm_outdoor_sound_molar_concentration_water_vapour_f32_u,
    ricemath_outdoor_sound::absorption::molar_concentration_water_vapour_propagate,
    1,
    ["relative_humidity", "temperature", "pressure"],
    [r relative_humidity, r temperature, r pressure]
);
measured!(
    "Measured call of `relaxation_frequency_oxygen`: 2 inputs, 1 output.",
    rm_outdoor_sound_relaxation_frequency_oxygen_u,
    rm_outdoor_sound_relaxation_frequency_oxygen_f32_u,
    ricemath_outdoor_sound::absorption::relaxation_frequency_oxygen_propagate,
    1,
    ["molar_concentration", "pressure"],
    [r molar_concentration, r pressure]
);
measured!(
    "Measured call of `relaxation_frequency_nitrogen`: 3 inputs, 1 output.",
    rm_outdoor_sound_relaxation_frequency_nitrogen_u,
    rm_outdoor_sound_relaxation_frequency_nitrogen_f32_u,
    ricemath_outdoor_sound::absorption::relaxation_frequency_nitrogen_propagate,
    1,
    ["molar_concentration", "temperature", "pressure"],
    [r molar_concentration, r temperature, r pressure]
);
measured!(
    "Measured call of `attenuation_coefficient`: 4 inputs, 1 output.",
    rm_outdoor_sound_attenuation_coefficient_u,
    rm_outdoor_sound_attenuation_coefficient_f32_u,
    ricemath_outdoor_sound::absorption::attenuation_coefficient_propagate,
    1,
    ["frequency", "temperature", "relative_humidity", "pressure"],
    [r frequency, r temperature, r relative_humidity, r pressure]
);
measured!(
    "Measured call of `fresnel_number`: 2 inputs, 1 output.",
    rm_outdoor_sound_fresnel_number_u,
    rm_outdoor_sound_fresnel_number_f32_u,
    ricemath_outdoor_sound::barrier::fresnel_number_propagate,
    1,
    ["path_difference", "wavelength"],
    [r path_difference, r wavelength]
);
measured!(
    "Measured call of `barrier_attenuation`: 5 inputs, 1 output.",
    rm_outdoor_sound_barrier_attenuation_u,
    rm_outdoor_sound_barrier_attenuation_f32_u,
    ricemath_outdoor_sound::barrier::barrier_attenuation_propagate,
    1,
    ["path_difference", "wavelength", "c2", "c3", "meteorological_factor"],
    [r path_difference, r wavelength, r c2, r c3, r meteorological_factor]
);
measured!(
    "Measured call of `barrier_path_difference`: 6 inputs, 1 output.",
    rm_outdoor_sound_barrier_path_difference_u,
    rm_outdoor_sound_barrier_path_difference_f32_u,
    ricemath_outdoor_sound::barrier::barrier_path_difference_propagate,
    1,
    ["source_x", "source_y", "edge_x", "edge_y", "receiver_x", "receiver_y"],
    [c source, c edge, c receiver]
);
measured!(
    "Measured call of `kurze_anderson_attenuation`: 1 inputs, 1 output.",
    rm_outdoor_sound_kurze_anderson_attenuation_u,
    rm_outdoor_sound_kurze_anderson_attenuation_f32_u,
    ricemath_outdoor_sound::barrier::kurze_anderson_attenuation_propagate,
    1,
    ["fresnel_number"],
    [r fresnel_number]
);
measured!(
    "Measured call of `meteorological_correction`: 4 inputs, 1 output.",
    rm_outdoor_sound_meteorological_correction_u,
    rm_outdoor_sound_meteorological_correction_f32_u,
    ricemath_outdoor_sound::budget::meteorological_correction_propagate,
    1,
    ["c0", "source_height", "receiver_height", "distance"],
    [r c0, r source_height, r receiver_height, r distance]
);
measured!(
    "Measured call of `ground_attenuation_alternative`: 2 inputs, 1 output.",
    rm_outdoor_sound_ground_attenuation_alternative_u,
    rm_outdoor_sound_ground_attenuation_alternative_f32_u,
    ricemath_outdoor_sound::budget::ground_attenuation_alternative_propagate,
    1,
    ["mean_height", "distance"],
    [r mean_height, r distance]
);
measured!(
    "Measured call of `path_length_difference`: 3 inputs, 1 output.",
    rm_outdoor_sound_path_length_difference_u,
    rm_outdoor_sound_path_length_difference_f32_u,
    ricemath_outdoor_sound::ground::path_length_difference_propagate,
    1,
    ["source_height", "receiver_height", "distance"],
    [r source_height, r receiver_height, r distance]
);
measured!(
    "Measured call of `specular_cos_angle`: 3 inputs, 1 output.",
    rm_outdoor_sound_specular_cos_angle_u,
    rm_outdoor_sound_specular_cos_angle_f32_u,
    ricemath_outdoor_sound::ground::specular_cos_angle_propagate,
    1,
    ["source_height", "receiver_height", "distance"],
    [r source_height, r receiver_height, r distance]
);
measured!(
    "Measured call of `two_ray_excess_attenuation`: 6 inputs, 1 output.",
    rm_outdoor_sound_two_ray_excess_attenuation_u,
    rm_outdoor_sound_two_ray_excess_attenuation_f32_u,
    ricemath_outdoor_sound::ground::two_ray_excess_attenuation_propagate,
    1,
    ["source_height", "receiver_height", "distance", "wavenumber", "reflection_re", "reflection_im"],
    [r source_height, r receiver_height, r distance, r wavenumber, c reflection]
);
measured!(
    "Measured call of `delany_bazley_impedance`: 2 inputs, 2 output.",
    rm_outdoor_sound_delany_bazley_impedance_u,
    rm_outdoor_sound_delany_bazley_impedance_f32_u,
    ricemath_outdoor_sound::reflection::delany_bazley_impedance_propagate,
    2,
    ["frequency", "flow_resistivity"],
    [r frequency, r flow_resistivity]
);
measured!(
    "Measured call of `plane_wave_reflection_coefficient`: 3 inputs, 2 output.",
    rm_outdoor_sound_plane_wave_reflection_coefficient_u,
    rm_outdoor_sound_plane_wave_reflection_coefficient_f32_u,
    ricemath_outdoor_sound::reflection::plane_wave_reflection_coefficient_propagate,
    2,
    ["impedance_re", "impedance_im", "cos_angle"],
    [c impedance, r cos_angle]
);
measured!(
    "Measured call of `ray_radius_of_curvature`: 3 inputs, 1 output.",
    rm_outdoor_sound_ray_radius_of_curvature_u,
    rm_outdoor_sound_ray_radius_of_curvature_f32_u,
    ricemath_outdoor_sound::refraction::ray_radius_of_curvature_propagate,
    1,
    ["sound_speed", "gradient", "launch_angle"],
    [r sound_speed, r gradient, r launch_angle]
);
measured!(
    "Measured call of `ray_height`: 4 inputs, 1 output.",
    rm_outdoor_sound_ray_height_u,
    rm_outdoor_sound_ray_height_f32_u,
    ricemath_outdoor_sound::refraction::ray_height_propagate,
    1,
    ["sound_speed", "gradient", "launch_angle", "distance"],
    [r sound_speed, r gradient, r launch_angle, r distance]
);
measured!(
    "Measured call of `shadow_zone_distance`: 4 inputs, 1 output.",
    rm_outdoor_sound_shadow_zone_distance_u,
    rm_outdoor_sound_shadow_zone_distance_f32_u,
    ricemath_outdoor_sound::refraction::shadow_zone_distance_propagate,
    1,
    ["source_height", "receiver_height", "sound_speed", "gradient"],
    [r source_height, r receiver_height, r sound_speed, r gradient]
);
measured!(
    "Measured call of `point_source_level`: 3 inputs, 1 output.",
    rm_outdoor_sound_point_source_level_u,
    rm_outdoor_sound_point_source_level_f32_u,
    ricemath_outdoor_sound::spreading::point_source_level_propagate,
    1,
    ["sound_power_level", "directivity_factor", "distance"],
    [r sound_power_level, r directivity_factor, r distance]
);
measured!(
    "Measured call of `divergence_between`: 2 inputs, 1 output.",
    rm_outdoor_sound_divergence_between_u,
    rm_outdoor_sound_divergence_between_f32_u,
    ricemath_outdoor_sound::spreading::divergence_between_propagate,
    1,
    ["reference_distance", "distance"],
    [r reference_distance, r distance]
);
measured!(
    "Measured call of `line_source_level`: 2 inputs, 1 output.",
    rm_outdoor_sound_line_source_level_u,
    rm_outdoor_sound_line_source_level_f32_u,
    ricemath_outdoor_sound::spreading::line_source_level_propagate,
    1,
    ["sound_power_level", "distance"],
    [r sound_power_level, r distance]
);
measured!(
    "Measured call of `finite_line_source_level`: 4 inputs, 1 output.",
    rm_outdoor_sound_finite_line_source_level_u,
    rm_outdoor_sound_finite_line_source_level_f32_u,
    ricemath_outdoor_sound::spreading::finite_line_source_level_propagate,
    1,
    ["sound_power_level", "distance", "start", "end"],
    [r sound_power_level, r distance, r start, r end]
);
