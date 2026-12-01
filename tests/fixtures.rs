//! Checks of the fixture files themselves: both files hold every function of the plan, the
//! tolerance factors have their floor, and the hard cases of `PLAN.md` have rows.

#[cfg(test)]
mod common;

use common::{Table, num};
use ricemath_outdoor_sound::Float;

const PLAN: [&str; 25] = [
    "a_weighted_level",
    "attenuation_coefficient",
    "barrier_attenuation",
    "barrier_path_difference",
    "delany_bazley_impedance",
    "divergence_between",
    "finite_line_source_level",
    "fresnel_number",
    "ground_attenuation_alternative",
    "kurze_anderson_attenuation",
    "line_source_level",
    "meteorological_correction",
    "molar_concentration_water_vapour",
    "path_length_difference",
    "plane_wave_reflection_coefficient",
    "point_source_level",
    "ray_height",
    "ray_radius_of_curvature",
    "receiver_level",
    "relaxation_frequency_nitrogen",
    "relaxation_frequency_oxygen",
    "saturation_pressure_ratio",
    "shadow_zone_distance",
    "specular_cos_angle",
    "two_ray_excess_attenuation",
];

fn names<T: Float>() -> Vec<String> {
    let t = Table::read::<T>();
    let c = t.col("function");
    let mut v: Vec<String> = t.rows.iter().map(|r| r[c].clone()).collect();
    v.sort();
    v.dedup();
    v
}

#[test]
fn both_files_hold_the_plan() {
    assert_eq!(names::<f64>(), PLAN, "values.tsv");
    assert_eq!(names::<f32>(), PLAN, "values_f32.tsv");
}

#[test]
fn value_rows_have_a_bound_and_error_rows_have_none() {
    for t in [Table::read::<f64>(), Table::read::<f32>()] {
        let (e, o) = (t.col("error"), t.col("o"));
        let (s, k) = (t.col("scale"), t.col("k"));
        for r in &t.rows {
            if r[e] == "-" {
                assert!(num(&r[k]) >= 16.0, "{}: {r:?}", t.name);
                assert!(num(&r[s]) >= num(&r[o]).abs(), "{}: {r:?}", t.name);
            } else {
                assert!(r[o] == "-" && r[k] == "-", "{}: {r:?}", t.name);
                assert!(
                    r[e] == "NoValue" || r[e].starts_with("InvalidInput:"),
                    "{}: {r:?}",
                    t.name
                );
            }
        }
    }
}

/// True when `function` has a value row whose arguments equal `want` within a relative 1e-6
/// (the f32 file holds the rounded arguments).
fn has_value(t: &Table, function: &str, want: &[f64]) -> bool {
    let (f, a, o) = (t.col("function"), t.col("args"), t.col("o"));
    t.rows.iter().any(|r| {
        let got = common::args::<f64>(&r[a]);
        r[f] == function
            && r[o] != "-"
            && got.len() == want.len()
            && got
                .iter()
                .zip(want)
                .all(|(g, w)| (g - w).abs() <= 1e-6 * w.abs())
    })
}

/// The hard cases of `PLAN.md` have value rows in both files: a frequency whose square
/// overflows f32, a distance whose square overflows f32, a short line segment far along the
/// line, a long two-ray path with a reflection coefficient of -1, a barrier edge near the line
/// of sight and far away, a nearly straight ray, and band levels whose power ratios overflow.
#[test]
fn the_hard_cases_have_rows() {
    for t in [Table::read::<f64>(), Table::read::<f32>()] {
        let n = &t.name;
        let f = [1e20, 293.15, 50.0, 101_325.0];
        assert!(has_value(&t, "attenuation_coefficient", &f), "{n}");
        assert!(
            has_value(&t, "point_source_level", &[0.0, 1.0, 1e30]),
            "{n}"
        );
        let seg = [80.0, 1.0, 1e6, 1e6 + 10.0];
        assert!(has_value(&t, "finite_line_source_level", &seg), "{n}");
        let far = [1.5, 1.5, 1e4, 0.18, -1.0, 0.0];
        assert!(has_value(&t, "two_ray_excess_attenuation", &far), "{n}");
        assert!(
            has_value(&t, "path_length_difference", &[1e-3, 2.0, 1e8]),
            "{n}"
        );
        let near = [0.0, 0.0, 5.0, 1e-6, 10.0, 0.0];
        assert!(has_value(&t, "barrier_path_difference", &near), "{n}");
        assert!(
            has_value(&t, "ray_height", &[343.0, 1e-9, 0.05, 10.0]),
            "{n}"
        );
        let big = [3500.0, 3490.0, 0.0, 0.0];
        assert!(has_value(&t, "a_weighted_level", &big), "{n}");
    }
}
