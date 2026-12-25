//! Replay of the fixture rows through the exported C functions, and a thread test.
#![cfg(test)]

use core::str::FromStr;
use ricemath_outdoor_sound::{Complex, Error};
use ricemath_outdoor_sound_capi::*;

const F64_ROWS: &str = include_str!("../../tests/fixtures/values.tsv");
const F32_ROWS: &str = include_str!("../../tests/fixtures/values_f32.tsv");
/// Names of docs/withdrawn.txt: rows of these functions are not replayed.
const WITHDRAWN: &str = include_str!("../../docs/withdrawn.txt");

fn is_withdrawn(name: &str) -> bool {
    WITHDRAWN
        .lines()
        .any(|l| l.split('\t').next() == Some(name))
}

trait Parts<T> {
    fn parts(self) -> [T; 2];
}
macro_rules! parts {
    ($t:ty) => {
        impl Parts<$t> for $t {
            fn parts(self) -> [$t; 2] {
                [self, -9.0]
            }
        }
        impl Parts<$t> for Complex<$t> {
            fn parts(self) -> [$t; 2] {
                [self.re, self.im]
            }
        }
    };
}
parts!(f64);
parts!(f32);

/// One call of the core and of the C function on the same arguments, with separate buffers.
struct Run<T> {
    core: Result<[T; 2], Error>,
    code: i32,
    out: [T; 2],
    detail: RmOutdoorsoundErrorDetail,
    params: &'static [&'static str],
}

macro_rules! optr {
    (real, $o:ident) => {
        $o.as_mut_ptr()
    };
    (cplx, $o:ident) => {
        $o.as_mut_ptr().cast()
    };
}
// One table: the core function and the C names of each function appear once, here.
macro_rules! table {
    ($($name:ident, $c64:ident, $c32:ident, $kind:ident, $pat:pat, $guard:expr,
       [$($param:literal),*], ($($core:expr),*), ($($carg:expr),*);)*) => {
        fn call64(name: &str, a: &[f64]) -> Option<Run<f64>> {
            match name {
                $(stringify!($name) => match a {
                  $pat if $guard => {
                    let core = ricemath_outdoor_sound::$name($($core),*).map(Parts::parts);
                    let mut out = [-9.0_f64; 2];
                    let mut detail = RmOutdoorsoundErrorDetail::default();
                    let (o, d) = (optr!($kind, out), &raw mut detail);
                    // SAFETY: inputs are live, the output and the detail are separate and writable.
                    let code = unsafe { $c64($($carg,)* o, d) };
                    Some(Run { core, code, out, detail, params: &[$($param),*] })
                  }
                  _ => None,
                })*
                _ => None,
            }
        }
        fn call32(name: &str, a: &[f32]) -> Option<Run<f32>> {
            match name {
                $(stringify!($name) => match a {
                  $pat if $guard => {
                    let core = ricemath_outdoor_sound::$name($($core),*).map(Parts::parts);
                    let mut out = [-9.0_f32; 2];
                    let mut detail = RmOutdoorsoundErrorDetail::default();
                    let (o, d) = (optr!($kind, out), &raw mut detail);
                    // SAFETY: inputs are live, the output and the detail are separate and writable.
                    let code = unsafe { $c32($($carg,)* o, d) };
                    Some(Run { core, code, out, detail, params: &[$($param),*] })
                  }
                  _ => None,
                })*
                _ => None,
            }
        }
    };
}
table! {
saturation_pressure_ratio, rm_outdoorsound_saturation_pressure_ratio, rm_outdoorsound_saturation_pressure_ratio_f32, real, [t], true, ["temperature", ""], (*t), (*t);
molar_concentration_water_vapour, rm_outdoorsound_molar_concentration_water_vapour, rm_outdoorsound_molar_concentration_water_vapour_f32, real, [h, t, p], true, ["relative_humidity", "temperature", "pressure", ""], (*h, *t, *p), (*h, *t, *p);
relaxation_frequency_oxygen, rm_outdoorsound_relaxation_frequency_oxygen, rm_outdoorsound_relaxation_frequency_oxygen_f32, real, [m, p], true, ["molar_concentration", "pressure", ""], (*m, *p), (*m, *p);
relaxation_frequency_nitrogen, rm_outdoorsound_relaxation_frequency_nitrogen, rm_outdoorsound_relaxation_frequency_nitrogen_f32, real, [m, t, p], true, ["molar_concentration", "temperature", "pressure", ""], (*m, *t, *p), (*m, *t, *p);
attenuation_coefficient, rm_outdoorsound_attenuation_coefficient, rm_outdoorsound_attenuation_coefficient_f32, real, [f, t, h, p], true, ["frequency", "temperature", "relative_humidity", "pressure", ""], (*f, *t, *h, *p), (*f, *t, *h, *p);
barrier_path_difference, rm_outdoorsound_barrier_path_difference, rm_outdoorsound_barrier_path_difference_f32, real, [sx, sy, ex, ey, rx, ry], true, ["source", "edge", "receiver", ""], ([*sx, *sy], [*ex, *ey], [*rx, *ry]), ([*sx, *sy].as_ptr(), [*ex, *ey].as_ptr(), [*rx, *ry].as_ptr());
fresnel_number, rm_outdoorsound_fresnel_number, rm_outdoorsound_fresnel_number_f32, real, [d, w], true, ["path_difference", "wavelength", ""], (*d, *w), (*d, *w);
barrier_attenuation, rm_outdoorsound_barrier_attenuation, rm_outdoorsound_barrier_attenuation_f32, real, [d, w, c2, c3, m], true, ["path_difference", "wavelength", "c2", "c3", "meteorological_factor", ""], (*d, *w, *c2, *c3, *m), (*d, *w, *c2, *c3, *m);
kurze_anderson_attenuation, rm_outdoorsound_kurze_anderson_attenuation, rm_outdoorsound_kurze_anderson_attenuation_f32, real, [n], true, ["fresnel_number", ""], (*n), (*n);
receiver_level, rm_outdoorsound_receiver_level, rm_outdoorsound_receiver_level_f32, real, [p, d, rest @ ..], true, ["sound_power_level", "directivity_correction", "attenuations", "", ""], (*p, *d, rest), (*p, *d, rest.as_ptr(), rest.len());
meteorological_correction, rm_outdoorsound_meteorological_correction, rm_outdoorsound_meteorological_correction_f32, real, [c0, hs, hr, d], true, ["c0", "source_height", "receiver_height", "distance", ""], (*c0, *hs, *hr, *d), (*c0, *hs, *hr, *d);
a_weighted_level, rm_outdoorsound_a_weighted_level, rm_outdoorsound_a_weighted_level_f32, real, all, all.len() % 2 == 0, ["band_levels", "", "a_corrections", "", ""], (all.split_at(all.len() / 2).0, all.split_at(all.len() / 2).1), (all.split_at(all.len() / 2).0.as_ptr(), all.len() / 2, all.split_at(all.len() / 2).1.as_ptr(), all.len() / 2);
ground_attenuation_alternative, rm_outdoorsound_ground_attenuation_alternative, rm_outdoorsound_ground_attenuation_alternative_f32, real, [h, d], true, ["mean_height", "distance", ""], (*h, *d), (*h, *d);
path_length_difference, rm_outdoorsound_path_length_difference, rm_outdoorsound_path_length_difference_f32, real, [hs, hr, d], true, ["source_height", "receiver_height", "distance", ""], (*hs, *hr, *d), (*hs, *hr, *d);
specular_cos_angle, rm_outdoorsound_specular_cos_angle, rm_outdoorsound_specular_cos_angle_f32, real, [hs, hr, d], true, ["source_height", "receiver_height", "distance", ""], (*hs, *hr, *d), (*hs, *hr, *d);
two_ray_excess_attenuation, rm_outdoorsound_two_ray_excess_attenuation, rm_outdoorsound_two_ray_excess_attenuation_f32, real, [hs, hr, d, k, zr, zi], true, ["source_height", "receiver_height", "distance", "wavenumber", "reflection", ""], (*hs, *hr, *d, *k, Complex::new(*zr, *zi)), (*hs, *hr, *d, *k, [*zr, *zi].as_ptr());
delany_bazley_impedance, rm_outdoorsound_delany_bazley_impedance, rm_outdoorsound_delany_bazley_impedance_f32, cplx, [f, r], true, ["frequency", "flow_resistivity", ""], (*f, *r), (*f, *r);
plane_wave_reflection_coefficient, rm_outdoorsound_plane_wave_reflection_coefficient, rm_outdoorsound_plane_wave_reflection_coefficient_f32, cplx, [zr, zi, c], true, ["impedance", "cos_angle", ""], (Complex::new(*zr, *zi), *c), ([*zr, *zi].as_ptr(), *c);
ray_radius_of_curvature, rm_outdoorsound_ray_radius_of_curvature, rm_outdoorsound_ray_radius_of_curvature_f32, real, [c, g, a], true, ["sound_speed", "gradient", "launch_angle", ""], (*c, *g, *a), (*c, *g, *a);
ray_height, rm_outdoorsound_ray_height, rm_outdoorsound_ray_height_f32, real, [c, g, a, d], true, ["sound_speed", "gradient", "launch_angle", "distance", ""], (*c, *g, *a, *d), (*c, *g, *a, *d);
shadow_zone_distance, rm_outdoorsound_shadow_zone_distance, rm_outdoorsound_shadow_zone_distance_f32, real, [hs, hr, c, g], true, ["source_height", "receiver_height", "sound_speed", "gradient", ""], (*hs, *hr, *c, *g), (*hs, *hr, *c, *g);
point_source_level, rm_outdoorsound_point_source_level, rm_outdoorsound_point_source_level_f32, real, [l, q, d], true, ["sound_power_level", "directivity_factor", "distance", ""], (*l, *q, *d), (*l, *q, *d);
divergence_between, rm_outdoorsound_divergence_between, rm_outdoorsound_divergence_between_f32, real, [r, d], true, ["reference_distance", "distance", ""], (*r, *d), (*r, *d);
line_source_level, rm_outdoorsound_line_source_level, rm_outdoorsound_line_source_level_f32, real, [l, d], true, ["sound_power_level", "distance", ""], (*l, *d), (*l, *d);
finite_line_source_level, rm_outdoorsound_finite_line_source_level, rm_outdoorsound_finite_line_source_level_f32, real, [l, d, s, e], true, ["sound_power_level", "distance", "start", "end", ""], (*l, *d, *s, *e), (*l, *d, *s, *e);
}

trait Fl: Copy + FromStr + Send + Sync {
    const WIDTH: &'static str;
    fn bits(self) -> u64;
    fn sentinel() -> u64;
    fn call(name: &str, a: &[Self]) -> Option<Run<Self>>;
}
impl Fl for f64 {
    const WIDTH: &'static str = "f64";
    fn bits(self) -> u64 {
        self.to_bits()
    }
    fn sentinel() -> u64 {
        (-9.0_f64).to_bits()
    }
    fn call(name: &str, a: &[Self]) -> Option<Run<Self>> {
        call64(name, a)
    }
}
impl Fl for f32 {
    const WIDTH: &'static str = "f32";
    fn bits(self) -> u64 {
        u64::from(self.to_bits())
    }
    fn sentinel() -> u64 {
        u64::from((-9.0_f32).to_bits())
    }
    fn call(name: &str, a: &[Self]) -> Option<Run<Self>> {
        call32(name, a)
    }
}

/// A fixture row: function, arguments, the error column.
struct Row<T> {
    name: String,
    args: Vec<T>,
    error: String,
}
fn rows<T: Fl>(text: &str) -> Vec<Row<T>> {
    let mut list = Vec::new();
    for line in text
        .lines()
        .filter(|l| !l.starts_with('#') && !l.starts_with("function\t"))
    {
        let c: Vec<&str> = line.split('\t').collect();
        let args = if c[2] == "-" {
            Vec::new()
        } else {
            c[2].split(';')
                .map(|v| v.parse().unwrap_or_else(|_| panic!("number {v}")))
                .collect()
        };
        list.push(Row {
            name: c[0].to_string(),
            args,
            error: c[3].to_string(),
        });
    }
    list
}
fn field_of(detail: &RmOutdoorsoundErrorDetail) -> String {
    let bytes: Vec<u8> = detail
        .field
        .iter()
        .take_while(|c| **c != 0)
        .map(|c| c.to_ne_bytes()[0])
        .collect();
    String::from_utf8_lossy(&bytes).into_owned()
}
/// The first difference of one row, or None.
fn judge<T: Fl>(name: &str, error: &str, run: &Run<T>) -> Option<String> {
    let bad = |why: String| Some(format!("{name}: {why}"));
    let got = run.out.map(Fl::bits);
    match &run.core {
        Ok(parts) => {
            let want = parts.map(Fl::bits);
            if error != "-" {
                return bad(format!("fixture error {error} but core Ok"));
            }
            if run.code != 0 || run.detail.code != 0 || want != got {
                return bad(format!("code {} bits {got:x?} want {want:x?}", run.code));
            }
            None
        }
        Err(e) => {
            let (code, field) = match e {
                Error::InvalidInput { name: n, .. } => {
                    let Some(pos) = run.params.iter().position(|p| p == n) else {
                        return bad(format!("core name {n} is not in the table"));
                    };
                    (
                        i32::try_from((pos + 1) * 256 + 1).unwrap_or(-1),
                        (*n).to_string(),
                    )
                }
                Error::NoValue { .. } => (2, String::new()),
                _ => return bad("core error not in the table".to_string()),
            };
            let named = if field.is_empty() {
                "NoValue".to_string()
            } else {
                format!("InvalidInput:{field}")
            };
            let seen = field_of(&run.detail);
            if run.code != code || run.detail.code != code || seen != field {
                return bad(format!(
                    "code {} want {code}, field {seen:?} want {field:?}",
                    run.code
                ));
            }
            if got != [T::sentinel(); 2] || named != error {
                return bad(format!("out {got:x?}, core {named}, fixture {error}"));
            }
            None
        }
    }
}
fn replay<T: Fl>(text: &str) {
    let (mut used, mut skipped, mut errors) = (0_usize, 0_usize, 0_usize);
    let mut diffs = Vec::new();
    for row in rows::<T>(text) {
        if is_withdrawn(&row.name) {
            continue;
        }
        let Some(run) = T::call(&row.name, &row.args) else {
            skipped += 1;
            continue;
        };
        used += 1;
        errors += usize::from(run.core.is_err());
        diffs.extend(judge(&row.name, &row.error, &run));
    }
    println!(
        "{}: replayed {used} rows ({errors} error rows), skipped {skipped}",
        T::WIDTH
    );
    assert!(used > 0, "no row replayed");
    let shown = diffs
        .iter()
        .take(20)
        .cloned()
        .collect::<Vec<_>>()
        .join("\n");
    assert!(diffs.is_empty(), "{} rows differ:\n{shown}", diffs.len());
}
#[test]
fn replay_f64() {
    replay::<f64>(F64_ROWS);
}
#[test]
fn replay_f32() {
    replay::<f32>(F32_ROWS);
}

/// The code, the output bits and the detail field of one call.
fn signature<T: Fl>(row: &Row<T>) -> (i32, [u64; 2], String) {
    let run = T::call(&row.name, &row.args).expect("row of a named function");
    (run.code, run.out.map(Fl::bits), field_of(&run.detail))
}
#[test]
fn threads_share_no_state() {
    let named = [
        "saturation_pressure_ratio",
        "fresnel_number",
        "receiver_level",
        "two_ray_excess_attenuation",
    ];
    let list: Vec<Row<f64>> = rows::<f64>(F64_ROWS)
        .into_iter()
        .filter(|r| named.contains(&r.name.as_str()))
        .collect();
    let serial: Vec<_> = list.iter().map(signature).collect();
    assert!(serial.iter().any(|s| s.0 == 0) && serial.iter().any(|s| s.0 != 0));
    let n = list.len();
    let diffs: Vec<String> = std::thread::scope(|scope| {
        let workers: Vec<_> = (0..4)
            .map(|k| {
                let (list, serial) = (&list, &serial);
                scope.spawn(move || {
                    let mut diffs = Vec::new();
                    for _ in 0..3 {
                        for i in 0..n {
                            let at = (i + k * n / 4) % n;
                            if signature(&list[at]) != serial[at] {
                                diffs.push(format!("thread {k} row {at} ({})", list[at].name));
                            }
                        }
                    }
                    diffs
                })
            })
            .collect();
        workers
            .into_iter()
            .flat_map(|w| w.join().expect("thread"))
            .collect()
    });
    let shown = diffs
        .iter()
        .take(20)
        .cloned()
        .collect::<Vec<_>>()
        .join("\n");
    assert!(diffs.is_empty(), "{} differences:\n{shown}", diffs.len());
}
