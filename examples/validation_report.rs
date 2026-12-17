//! The validation report: replays every row of `tests/fixtures/values.tsv` and `values_f32.tsv`
//! through the root re-exports of all 25 functions and prints one JSON object (sorted keys,
//! fixed formatting). `docs/validation-report.json` holds the output; the gate compares them.
//! A row that misses its bound makes the example print the row on stderr and exit with 1.
//!
//! The fixture reader lives in this file. The shared test helper panics, indexes, prints on
//! stderr and keeps a helper that this example never calls. Those are the lints this example
//! must not carry. The checks here use the same comparisons and the same operation order.
//!
//! With the argument `--fixture-results` the example prints the result of each fixture row
//! instead, for the replay of the Python package (`python/tests/test_replay.py`). A line has the
//! type, the function, the variant, the arguments of the fixture, the 64 bits of the result (as
//! `f64`) and the text of the error, with tabs between them and `-` for none. The last line is
//! `END` and the count of the lines before it.

use core::fmt::Write as _;
use core::panic::AssertUnwindSafe;
use std::fs;
use std::io::Write;
use std::panic;
use std::path::PathBuf;
use std::process::ExitCode;

use ricemath_outdoor_sound::{
    Complex, Error, Float, a_weighted_level, attenuation_coefficient, barrier_attenuation,
    barrier_path_difference, delany_bazley_impedance, divergence_between, finite_line_source_level,
    fresnel_number, ground_attenuation_alternative, kurze_anderson_attenuation, line_source_level,
    meteorological_correction, molar_concentration_water_vapour, path_length_difference,
    plane_wave_reflection_coefficient, point_source_level, ray_height, ray_radius_of_curvature,
    receiver_level, relaxation_frequency_nitrogen, relaxation_frequency_oxygen,
    saturation_pressure_ratio, shadow_zone_distance, specular_cos_angle,
    two_ray_excess_attenuation,
};

type Call<T> = Box<dyn Fn(&str, &[T]) -> Result<T, Error>>;

/// One fixture file: the column names and the data rows (the header lines `#` are skipped).
struct Table {
    name: String,
    columns: Vec<String>,
    rows: Vec<Vec<String>>,
}

/// What a replay did.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
struct Report {
    /// The rows of the function.
    rows: usize,
    /// The rows that must give an error (`NoValue` or `InvalidInput`).
    error_rows: usize,
    /// The rows with a route X value.
    x_rows: usize,
    /// The largest error of route O, in units of `eps * scale` of its row (the bound is `k`).
    worst: f64,
}

/// Column indexes used by a replay.
struct Cols {
    function: usize,
    variant: usize,
    args: usize,
    error: usize,
    oracle: usize,
    scale: usize,
    bound_k: usize,
    route_x: usize,
}

impl Cols {
    /// The columns of `table`, or an error when one is missing.
    fn from_table(table: &Table) -> Result<Self, String> {
        let file = table.name.as_str();
        let columns = &table.columns;
        Ok(Self {
            function: column(columns, "function", file)?,
            variant: column(columns, "variant", file)?,
            args: column(columns, "args", file)?,
            error: column(columns, "error", file)?,
            oracle: column(columns, "o", file)?,
            scale: column(columns, "scale", file)?,
            bound_k: column(columns, "k", file)?,
            route_x: column(columns, "x", file)?,
        })
    }
}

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

/// Two slices of equal length from the spread-out arguments (band levels, then corrections).
fn halves<T: Float>(a: &[T]) -> (&[T], &[T]) {
    a.split_at(a.len() / 2)
}

/// The first two values of `parts`.
fn two<T: Float>(parts: &[T]) -> Result<(T, T), Error> {
    match (parts.first().copied(), parts.get(1).copied()) {
        (Some(first), Some(second)) => Ok((first, second)),
        _ => Err(Error::InvalidInput {
            name: "args",
            reason: "needs two values",
        }),
    }
}

/// A complex argument from its two parts `[re, im]`.
fn complex<T: Float>(parts: &[T]) -> Result<Complex<T>, Error> {
    let (re, im) = two(parts)?;
    Ok(Complex::new(re, im))
}

/// A point `[x, y]` from two arguments.
fn point<T: Float>(xy: &[T]) -> Result<[T; 2], Error> {
    let (x, y) = two(xy)?;
    Ok([x, y])
}

/// The part of a complex result that the column `variant` names (`re` or `im`).
fn part<T: Float>(variant: &str, z: Complex<T>) -> Result<T, Error> {
    match variant {
        "re" => Ok(z.re),
        "im" => Ok(z.im),
        _ => Err(Error::InvalidInput {
            name: "variant",
            reason: "not a part of a complex value",
        }),
    }
}

/// `tests/fixtures/<name>`.
fn fixture_path(name: &str) -> PathBuf {
    [env!("CARGO_MANIFEST_DIR"), "tests", "fixtures", name]
        .iter()
        .collect()
}

/// Reads `tests/fixtures/values.tsv` (f64) or `values_f32.tsv` (f32).
fn read_table<T: Float>() -> Result<Table, String> {
    let name = if T::MANTISSA_DIGITS == 53 {
        "values.tsv"
    } else {
        "values_f32.tsv"
    };
    let path = fixture_path(name);
    let text = fs::read_to_string(&path).map_err(|err| format!("{}: {err}", path.display()))?;
    parse_table(name, &text)
}

/// Splits a fixture file into columns and rows.
fn parse_table(name: &str, text: &str) -> Result<Table, String> {
    let mut lines = text.lines().filter(|line| !line.starts_with('#'));
    let header = lines
        .next()
        .ok_or_else(|| format!("{name}: no column line"))?;
    let columns: Vec<String> = header.split('\t').map(str::to_string).collect();
    let mut rows = Vec::new();
    for line in lines {
        let fields: Vec<String> = line.split('\t').map(str::to_string).collect();
        if fields.len() != columns.len() {
            return Err(format!("{name}: bad row {line:?}"));
        }
        rows.push(fields);
    }
    Ok(Table {
        name: name.to_string(),
        columns,
        rows,
    })
}

/// The index of column `name`.
fn column(columns: &[String], name: &str, file: &str) -> Result<usize, String> {
    columns
        .iter()
        .position(|title| title == name)
        .ok_or_else(|| format!("{file}: no column {name}"))
}

/// Field `index` of a row.
fn cell(row: &[String], index: usize) -> Result<&str, String> {
    row.get(index)
        .map(String::as_str)
        .ok_or_else(|| format!("short fixture row, column {index}"))
}

/// A number field (`nan`, `inf`, `-inf` and shortest round-trip decimal text).
fn num(field: &str) -> Result<f64, String> {
    field
        .parse::<f64>()
        .map_err(|err| format!("bad number {field:?}: {err}"))
}

/// An optional number field (`-` is none).
fn opt_num(field: &str) -> Result<Option<f64>, String> {
    if field == "-" {
        Ok(None)
    } else {
        num(field).map(Some)
    }
}

/// The numeric arguments of the field `args` (`;` between them, `-` for none), rounded to `T`.
fn args<T: Float>(field: &str) -> Result<Vec<T>, String> {
    if field == "-" {
        return Ok(Vec::new());
    }
    let mut values = Vec::new();
    for piece in field.split(';') {
        values.push(T::from_f64(num(piece)?));
    }
    Ok(values)
}

/// The machine epsilon of `T` as `f64`.
fn eps<T: Float>() -> f64 {
    T::EPSILON.to_f64()
}

/// `err <= bound` (false for NaN): the form of every bound check.
fn within(err: f64, bound: f64) -> bool {
    err <= bound
}

/// Whether `got` is the error the column `error` names.
fn error_matches<T>(error: &str, got: &Result<T, Error>) -> bool {
    match error.strip_prefix("InvalidInput:") {
        Some(want) => matches!(got, Err(Error::InvalidInput { name, .. }) if *name == want),
        None => matches!(got, Err(Error::NoValue { .. })),
    }
}

/// Route O and route X for one numeric row. The products stay in the helper's order.
fn score_value<T: Float>(
    at: &str,
    y: f64,
    oracle: f64,
    row: &[String],
    cols: &Cols,
    report: &mut Report,
    failures: &mut Vec<String>,
) -> Result<(), String> {
    let unit = eps::<T>() * num(cell(row, cols.scale)?)?;
    let bound = num(cell(row, cols.bound_k)?)? * unit;
    if unit > 0.0 {
        report.worst = report.worst.max((y - oracle).abs() / unit);
    }
    if !within((y - oracle).abs(), bound) {
        failures.push(format!(
            "{at}: route O: got {y:e}, oracle {oracle:e}, error {:e}, bound {bound:e}",
            (y - oracle).abs()
        ));
    }
    if let Some(x) = opt_num(cell(row, cols.route_x)?)? {
        report.x_rows += 1;
        if !within((y - x).abs(), bound + (x - oracle).abs()) {
            failures.push(format!("{at}: route X: got {y:e}, x {x:e}"));
        }
    }
    Ok(())
}

/// One fixture row of `function`.
fn check_row<T: Float, F: Fn(&str, &[T]) -> Result<T, Error>>(
    file: &str,
    function: &str,
    row: &[String],
    cols: &Cols,
    call: &F,
    report: &mut Report,
    failures: &mut Vec<String>,
) -> Result<(), String> {
    let variant = cell(row, cols.variant)?;
    let args_field = cell(row, cols.args)?;
    let at = format!("{file} {function} variant={variant} args={args_field}");
    let values = args::<T>(args_field)?;
    let got = call(variant, &values);
    let error = cell(row, cols.error)?;
    if error != "-" {
        report.error_rows += 1;
        if !error_matches(error, &got) {
            failures.push(format!("{at}: expected {error}, got {got:?}"));
        }
        return Ok(());
    }
    let oracle = num(cell(row, cols.oracle)?)?;
    let y = match got {
        Ok(y) => y.to_f64(),
        Err(err) => {
            failures.push(format!("{at}: expected {oracle:e}, got the error {err:?}"));
            return Ok(());
        }
    };
    score_value::<T>(&at, y, oracle, row, cols, report, failures)
}

/// Replays every row of `function` through `call(variant, args)`.
fn replay<T: Float, F: Fn(&str, &[T]) -> Result<T, Error>>(
    function: &str,
    call: &F,
) -> Result<Report, String> {
    let table = read_table::<T>()?;
    let cols = Cols::from_table(&table)?;
    let mut report = Report::default();
    let mut failures = Vec::new();
    for row in &table.rows {
        if cell(row, cols.function)? != function {
            continue;
        }
        report.rows += 1;
        check_row(
            &table.name,
            function,
            row,
            &cols,
            call,
            &mut report,
            &mut failures,
        )?;
    }
    if report.rows == 0 {
        return Err(format!("{}: no rows of {function}", table.name));
    }
    if !failures.is_empty() {
        return Err(format!(
            "{}: {} failed rows:\n{}",
            table.name,
            failures.len(),
            failures.join("\n")
        ));
    }
    let _ = writeln!(std::io::stderr(), "{} {function}: {report:?}", table.name);
    Ok(report)
}

/// The text of a panic caught around a replay.
fn panic_message(name: &str, payload: &(dyn core::any::Any + Send)) -> String {
    payload
        .downcast_ref::<String>()
        .cloned()
        .or_else(|| {
            payload
                .downcast_ref::<&str>()
                .map(|text| (*text).to_string())
        })
        .unwrap_or_else(|| format!("{name}: the replay failed"))
}

/// Runs `replay` and turns a panic into the same error text the example used to print.
fn caught_report<T: Float>(name: &str, call: &Call<T>) -> Result<Report, String> {
    match panic::catch_unwind(AssertUnwindSafe(|| replay(name, call))) {
        Ok(result) => result,
        Err(payload) => Err(panic_message(name, &*payload)),
    }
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
                let (l, c) = halves(a);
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
                    point(sl(a, 0, 2))?,
                    point(sl(a, 2, 4))?,
                    point(sl(a, 4, 6))?,
                )
            }),
        ),
        (
            "delany_bazley_impedance",
            Box::new(|v, a| delany_bazley_impedance(g(a, 0), g(a, 1)).and_then(|z| part(v, z))),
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
                plane_wave_reflection_coefficient(complex(sl(a, 0, 2))?, g(a, 2))
                    .and_then(|z| part(v, z))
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
                    complex(sl(a, 4, 6))?,
                )
            }),
        ),
    ]
}

/// The largest bound `k` of the rows of one function.
fn largest_k(table: &Table, name: &str) -> Result<f64, String> {
    let function = column(&table.columns, "function", &table.name)?;
    let k = column(&table.columns, "k", &table.name)?;
    Ok(table
        .rows
        .iter()
        .filter(|row| row.get(function).map(String::as_str) == Some(name))
        .filter_map(|row| row.get(k))
        .filter_map(|text| text.parse::<f64>().ok())
        .fold(0.0, f64::max))
}

/// The JSON object of one type; `Err` holds the text of the failed rows.
fn report<T: Float>(out: &mut String) -> Result<(), String> {
    use core::fmt::Write as _;
    let table = read_table::<T>()?;
    let list = functions::<T>();
    for (i, (name, call)) in list.iter().enumerate() {
        let r = caught_report(name, call)?;
        let k = largest_k(&table, name)?;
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
fn fixture_results<T: Float>(out: &mut String) -> Result<usize, String> {
    use core::fmt::Write as _;
    let table = read_table::<T>()?;
    let precision = if T::MANTISSA_DIGITS == 53 {
        "f64"
    } else {
        "f32"
    };
    let name_at = column(&table.columns, "function", &table.name)?;
    let variant_at = column(&table.columns, "variant", &table.name)?;
    let args_at = column(&table.columns, "args", &table.name)?;
    let list = functions::<T>();
    let mut count = 0;
    for row in &table.rows {
        let name = row.get(name_at).map_or("", String::as_str);
        let variant = row.get(variant_at).map_or("", String::as_str);
        let arguments = row.get(args_at).map_or("", String::as_str);
        let Some((_, call)) = list.iter().find(|(function, _)| *function == name) else {
            continue;
        };
        let values = args::<T>(arguments)?;
        let (bits, error) = match call(variant, &values) {
            Ok(y) => (format!("{:016x}", y.to_f64().to_bits()), "-".to_string()),
            Err(error) => ("-".to_string(), error.to_string()),
        };
        let _ = writeln!(
            out,
            "{precision}\t{name}\t{variant}\t{arguments}\t{bits}\t{error}"
        );
        count += 1;
    }
    Ok(count)
}

/// Prints the fixture-result lines and `END`.
fn emit_fixture_results() -> ExitCode {
    let mut lines = String::new();
    let Ok(n64) = fixture_results::<f64>(&mut lines) else {
        return ExitCode::FAILURE;
    };
    let Ok(n32) = fixture_results::<f32>(&mut lines) else {
        return ExitCode::FAILURE;
    };
    let count = n64 + n32;
    let _ = writeln!(lines, "END {count}");
    match std::io::stdout().write_all(lines.as_bytes()) {
        Ok(()) => ExitCode::SUCCESS,
        Err(_) => ExitCode::FAILURE,
    }
}

fn main() -> ExitCode {
    if std::env::args().nth(1).as_deref() == Some("--fixture-results") {
        return emit_fixture_results();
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
