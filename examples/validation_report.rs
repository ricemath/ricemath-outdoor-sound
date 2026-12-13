//! The validation report: replays every row of `tests/fixtures/values.tsv` and `values_f32.tsv`
//! through the root re-exports of all 25 functions and prints one JSON object (sorted keys,
//! fixed formatting). `docs/validation-report.json` holds the output; the gate compares them.
//! A row that misses its bound makes the example print the row on stderr and exit with 1.
//!
//! With the argument `--fixture-results` the example prints the result of each fixture row
//! instead, for the replay of the Python package (`python/tests/test_replay.py`). A line has the
//! type, the function, the variant, the arguments of the fixture, the 64 bits of the result (as
//! `f64`) and the text of the error, with tabs between them and `-` for none. The last line is
//! `END` and the count of the lines before it.

#[expect(
    clippy::panic,
    clippy::indexing_slicing,
    clippy::print_stderr,
    dead_code,
    reason = "shared test helper reused by the validation report example"
)]
#[path = "../tests/common/mod.rs"]
mod common;

use core::panic::AssertUnwindSafe;
use std::io::Write;
use std::panic;
use std::process::ExitCode;

use ricemath_outdoor_sound::{
    Error, Float, a_weighted_level, attenuation_coefficient, barrier_attenuation,
    barrier_path_difference, delany_bazley_impedance, divergence_between, finite_line_source_level,
    fresnel_number, ground_attenuation_alternative, kurze_anderson_attenuation, line_source_level,
    meteorological_correction, molar_concentration_water_vapour, path_length_difference,
    plane_wave_reflection_coefficient, point_source_level, ray_height, ray_radius_of_curvature,
    receiver_level, relaxation_frequency_nitrogen, relaxation_frequency_oxygen,
    saturation_pressure_ratio, shadow_zone_distance, specular_cos_angle,
    two_ray_excess_attenuation,
};

type Call<T> = Box<dyn Fn(&str, &[T]) -> Result<T, Error>>;

/// Argument `i` of a row (NaN if the row is short, which the replay then reports).
fn g<T: Float>(a: &[T], i: usize) -> T {
    a.get(i).copied().unwrap_or_else(|| T::from_f64(f64::NAN))
}

/// The arguments `i..j` of a row.
fn sl<T: Float>(a: &[T], i: usize, j: usize) -> &[T] {
    a.get(i..j).unwrap_or_default()
}

/// The arguments from `i` on.
fn tail<T: Float>(a: &[T], i: usize) -> &[T] {
    a.get(i..).unwrap_or_default()
}

/// The 25 functions, by name, as calls through the root path.
fn functions<T: Float>() -> Vec<(&'static str, Call<T>)> {
    let mut all = functions_a();
    all.extend(functions_b());
    all.extend(functions_c());
    all
}

/// The first functions of the list.
fn functions_a<T: Float>() -> Vec<(&'static str, Call<T>)> {
    vec![
        (
            "a_weighted_level",
            Box::new(|_, a| {
                let (l, c) = common::halves(a);
                a_weighted_level(l, c)
            }),
        ),
        (
            "attenuation_coefficient",
            Box::new(|_, a| attenuation_coefficient(g(a, 0), g(a, 1), g(a, 2), g(a, 3))),
        ),
        (
            "barrier_attenuation",
            Box::new(|_, a| barrier_attenuation(g(a, 0), g(a, 1), g(a, 2), g(a, 3), g(a, 4))),
        ),
        (
            "barrier_path_difference",
            Box::new(|_, a| {
                barrier_path_difference(
                    common::point(sl(a, 0, 2)),
                    common::point(sl(a, 2, 4)),
                    common::point(sl(a, 4, 6)),
                )
            }),
        ),
        (
            "delany_bazley_impedance",
            Box::new(|v, a| delany_bazley_impedance(g(a, 0), g(a, 1)).map(|z| common::part(v, z))),
        ),
        (
            "divergence_between",
            Box::new(|_, a| divergence_between(g(a, 0), g(a, 1))),
        ),
        (
            "finite_line_source_level",
            Box::new(|_, a| finite_line_source_level(g(a, 0), g(a, 1), g(a, 2), g(a, 3))),
        ),
        (
            "fresnel_number",
            Box::new(|_, a| fresnel_number(g(a, 0), g(a, 1))),
        ),
        (
            "ground_attenuation_alternative",
            Box::new(|_, a| ground_attenuation_alternative(g(a, 0), g(a, 1))),
        ),
    ]
}

/// The middle functions of the list.
fn functions_b<T: Float>() -> Vec<(&'static str, Call<T>)> {
    vec![
        (
            "kurze_anderson_attenuation",
            Box::new(|_, a| kurze_anderson_attenuation(g(a, 0))),
        ),
        (
            "line_source_level",
            Box::new(|_, a| line_source_level(g(a, 0), g(a, 1))),
        ),
        (
            "meteorological_correction",
            Box::new(|_, a| meteorological_correction(g(a, 0), g(a, 1), g(a, 2), g(a, 3))),
        ),
        (
            "molar_concentration_water_vapour",
            Box::new(|_, a| molar_concentration_water_vapour(g(a, 0), g(a, 1), g(a, 2))),
        ),
        (
            "path_length_difference",
            Box::new(|_, a| path_length_difference(g(a, 0), g(a, 1), g(a, 2))),
        ),
        (
            "plane_wave_reflection_coefficient",
            Box::new(|v, a| {
                plane_wave_reflection_coefficient(common::complex(sl(a, 0, 2)), g(a, 2))
                    .map(|z| common::part(v, z))
            }),
        ),
        (
            "point_source_level",
            Box::new(|_, a| point_source_level(g(a, 0), g(a, 1), g(a, 2))),
        ),
        (
            "ray_height",
            Box::new(|_, a| ray_height(g(a, 0), g(a, 1), g(a, 2), g(a, 3))),
        ),
        (
            "ray_radius_of_curvature",
            Box::new(|_, a| ray_radius_of_curvature(g(a, 0), g(a, 1), g(a, 2))),
        ),
        (
            "receiver_level",
            Box::new(|_, a| receiver_level(g(a, 0), g(a, 1), tail(a, 2))),
        ),
        (
            "relaxation_frequency_nitrogen",
            Box::new(|_, a| relaxation_frequency_nitrogen(g(a, 0), g(a, 1), g(a, 2))),
        ),
        (
            "relaxation_frequency_oxygen",
            Box::new(|_, a| relaxation_frequency_oxygen(g(a, 0), g(a, 1))),
        ),
    ]
}

/// The last functions of the list.
fn functions_c<T: Float>() -> Vec<(&'static str, Call<T>)> {
    vec![
        (
            "saturation_pressure_ratio",
            Box::new(|_, a| saturation_pressure_ratio(g(a, 0))),
        ),
        (
            "shadow_zone_distance",
            Box::new(|_, a| shadow_zone_distance(g(a, 0), g(a, 1), g(a, 2), g(a, 3))),
        ),
        (
            "specular_cos_angle",
            Box::new(|_, a| specular_cos_angle(g(a, 0), g(a, 1), g(a, 2))),
        ),
        (
            "two_ray_excess_attenuation",
            Box::new(|_, a| {
                two_ray_excess_attenuation(
                    g(a, 0),
                    g(a, 1),
                    g(a, 2),
                    g(a, 3),
                    common::complex(sl(a, 4, 6)),
                )
            }),
        ),
    ]
}

/// The largest bound `k` of the rows of one function.
fn largest_k(table: &common::Table, name: &str) -> f64 {
    let (cf, ck) = (table.col("function"), table.col("k"));
    table
        .rows
        .iter()
        .filter(|r| r.get(cf).map(String::as_str) == Some(name))
        .filter_map(|r| r.get(ck))
        .filter_map(|k| k.parse::<f64>().ok())
        .fold(0.0, f64::max)
}

/// The JSON object of one type; `Err` holds the text of the failed rows.
fn report<T: Float>(out: &mut String) -> Result<(), String> {
    use core::fmt::Write as _;
    let table = common::Table::read::<T>();
    let list = functions::<T>();
    for (i, (name, call)) in list.iter().enumerate() {
        let run = panic::catch_unwind(AssertUnwindSafe(|| common::replay::<T, _>(name, call)));
        let r = run.map_err(|payload| {
            payload
                .downcast_ref::<String>()
                .cloned()
                .or_else(|| payload.downcast_ref::<&str>().map(|s| (*s).to_string()))
                .unwrap_or_else(|| format!("{name}: the replay failed"))
        })?;
        let k = largest_k(&table, name);
        let sep = if i + 1 == list.len() { "" } else { "," };
        let _ = writeln!(
            out,
            "    \"{name}\": {{\"bound_k\": {k:.3}, \"error_rows\": {}, \"rows\": {}, \
             \"worst_error\": {:.3}, \"x_rows\": {}}}{sep}",
            r.error_rows, r.rows, r.worst, r.x_rows
        );
        if r.worst > k {
            return Err(format!(
                "{name}: largest error {:.3} is above the bound {k:.3}",
                r.worst
            ));
        }
    }
    Ok(())
}

/// Writes one line for each fixture row of the type `T`; returns the count of the lines.
fn fixture_results<T: Float>(out: &mut String) -> usize {
    use core::fmt::Write as _;
    let table = common::Table::read::<T>();
    let precision = if T::MANTISSA_DIGITS == 53 {
        "f64"
    } else {
        "f32"
    };
    let columns = [
        table.col("function"),
        table.col("variant"),
        table.col("args"),
    ];
    let list = functions::<T>();
    let mut count = 0;
    for row in &table.rows {
        let [name, variant, args] = columns.map(|c| row.get(c).map_or("", String::as_str));
        let Some((_, call)) = list.iter().find(|(function, _)| *function == name) else {
            continue;
        };
        let (bits, error) = match call(variant, &common::args::<T>(args)) {
            Ok(y) => (format!("{:016x}", y.to_f64().to_bits()), "-".to_string()),
            Err(error) => ("-".to_string(), error.to_string()),
        };
        let _ = writeln!(
            out,
            "{precision}\t{name}\t{variant}\t{args}\t{bits}\t{error}"
        );
        count += 1;
    }
    count
}

fn main() -> ExitCode {
    if std::env::args().nth(1).as_deref() == Some("--fixture-results") {
        let mut lines = String::new();
        let count = fixture_results::<f64>(&mut lines) + fixture_results::<f32>(&mut lines);
        let end = format!("END {count}\n");
        lines.push_str(&end);
        return match std::io::stdout().write_all(lines.as_bytes()) {
            Ok(()) => ExitCode::SUCCESS,
            Err(_) => ExitCode::FAILURE,
        };
    }
    panic::set_hook(Box::new(|_| {}));
    let mut text = String::from("{\n  \"f32\": {\n");
    let mut result = report::<f32>(&mut text);
    text.push_str("  },\n  \"f64\": {\n");
    result = result.and_then(|()| report::<f64>(&mut text));
    text.push_str("  }\n}\n");
    match result {
        Ok(()) => {
            let _ = std::io::stdout().write_all(text.as_bytes());
            ExitCode::SUCCESS
        }
        Err(rows) => {
            let _ = writeln!(std::io::stderr(), "validation report: {rows}");
            ExitCode::FAILURE
        }
    }
}
