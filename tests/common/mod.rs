//! The fixture reader and the replay helper, shared by every test file (`mod common;`).
//!
//! [`replay`] runs one function over all its rows of `tests/fixtures/values.tsv` (f64) or
//! `values_f32.tsv` (f32). The rules of the routes O and X are written in the header of each
//! fixture file and in the doc of [`replay`]. The helper collects every failed check and
//! panics at the end with the text `failed rows` and the list. `tests/replay_guard.rs` proves
//! that the helper rejects wrong results.
//!
//! A function under test is given as a closure `|variant, args|`: `variant` is the text of
//! the column `variant` and `args` holds the numeric arguments of the row in the order of the
//! signature, a slice spread out. Helpers turn them into the arguments: [`complex`] (a
//! complex argument from `re;im`), [`point`] (a point `[x, y]` from two arguments),
//! [`halves`] (two slices of equal length), and [`part`] (the part of a complex result that
//! the column `variant` names, `re` or `im`). Examples:
//! `|_, a| attenuation_coefficient(a[0], a[1], a[2], a[3])`,
//! `|v, a| delany_bazley_impedance(a[0], a[1]).map(|z| common::part(v, z))`,
//! `|_, a| barrier_path_difference(common::point(&a[0..2]), common::point(&a[2..4]),
//! common::point(&a[4..6]))`.
//!
//! Each test file includes this module with `#[cfg(test)] mod common;`. The test
//! `common_helpers_are_used` below names every helper, so no helper is dead code in a test
//! file that uses only some of them.

use std::fs;
use std::path::PathBuf;

use ricemath_outdoor_sound::{Complex, Error, Float};

/// One fixture file: the column names and the data rows (the header lines `#` are skipped).
pub(crate) struct Table {
    pub(crate) name: String,
    pub(crate) columns: Vec<String>,
    pub(crate) rows: Vec<Vec<String>>,
}

impl Table {
    /// Reads `tests/fixtures/values.tsv` (f64) or `values_f32.tsv` (f32).
    pub(crate) fn read<T: Float>() -> Self {
        if T::MANTISSA_DIGITS == 53 {
            Self::read_file("values.tsv")
        } else {
            Self::read_file("values_f32.tsv")
        }
    }

    /// Reads `tests/fixtures/<name>`.
    pub(crate) fn read_file(name: &str) -> Self {
        // `cargo test` sets CARGO_MANIFEST_DIR at run time. The run-time value is read first, so a
        // test binary cached from an earlier folder (the package test unpacks into a new one) still
        // finds the fixtures of the folder it runs in; the compile-time value is the fallback.
        let manifest = std::env::var("CARGO_MANIFEST_DIR")
            .unwrap_or_else(|_| env!("CARGO_MANIFEST_DIR").to_string());
        let path: PathBuf = [manifest.as_str(), "tests", "fixtures", name].iter().collect();
        let text = fs::read_to_string(&path).unwrap_or_else(|e| panic!("{}: {e}", path.display()));
        let mut lines = text.lines().filter(|l| !l.starts_with('#'));
        let columns: Vec<String> = lines
            .next()
            .unwrap_or_else(|| panic!("{name}: no column line"))
            .split('\t')
            .map(str::to_string)
            .collect();
        let rows: Vec<Vec<String>> = lines
            .map(|l| {
                let f: Vec<String> = l.split('\t').map(str::to_string).collect();
                assert_eq!(f.len(), columns.len(), "{name}: bad row {l:?}");
                f
            })
            .collect();
        Self {
            name: name.to_string(),
            columns,
            rows,
        }
    }

    /// The index of a column.
    pub(crate) fn col(&self, column: &str) -> usize {
        self.columns
            .iter()
            .position(|c| c == column)
            .unwrap_or_else(|| panic!("{}: no column {column}", self.name))
    }
}

/// A number field (`nan`, `inf`, `-inf` and shortest round-trip decimal text).
pub(crate) fn num(field: &str) -> f64 {
    field
        .parse()
        .unwrap_or_else(|e| panic!("bad number {field:?}: {e}"))
}

/// An optional number field (`-` is none).
pub(crate) fn opt(field: &str) -> Option<f64> {
    (field != "-").then(|| num(field))
}

/// The numeric arguments of the field `args` (`;` between them, `-` for none), rounded to
/// `T` (exact: the f32 file holds f32 values).
pub(crate) fn args<T: Float>(field: &str) -> Vec<T> {
    if field == "-" {
        return Vec::new();
    }
    field.split(';').map(|v| T::from_f64(num(v))).collect()
}

/// `err <= bound` (false for NaN): the form of every bound check of the helper.
pub(crate) fn within(err: f64, bound: f64) -> bool {
    err <= bound
}

/// The machine epsilon of `T` as `f64`.
pub(crate) fn eps<T: Float>() -> f64 {
    T::EPSILON.to_f64()
}

/// A complex argument from its two parts `[re, im]`.
pub(crate) fn complex<T: Float>(parts: &[T]) -> Complex<T> {
    Complex::new(parts[0], parts[1])
}

/// A point `[x, y]` from two arguments.
pub(crate) fn point<T: Float>(xy: &[T]) -> [T; 2] {
    [xy[0], xy[1]]
}

/// Two slices of equal length from the spread-out arguments (band levels, then corrections).
pub(crate) fn halves<T: Float>(a: &[T]) -> (&[T], &[T]) {
    a.split_at(a.len() / 2)
}

/// The part of a complex result that the column `variant` names (`re` or `im`).
pub(crate) fn part<T: Float>(variant: &str, z: Complex<T>) -> T {
    match variant {
        "re" => z.re,
        "im" => z.im,
        other => panic!("not a part of a complex value: {other}"),
    }
}

/// Panics with the list of failures, if there is one.
pub(crate) fn finish(file: &str, failures: &[String]) {
    assert!(
        failures.is_empty(),
        "{file}: {} failed rows:\n{}",
        failures.len(),
        failures.join("\n")
    );
}

/// What a replay did. A test compares the counts with the numbers of the fixture.
#[derive(Clone, Copy, Debug, Default, PartialEq)]
pub(crate) struct Report {
    /// The rows of the function.
    pub(crate) rows: usize,
    /// The rows that must give an error (`NoValue` or `InvalidInput`).
    pub(crate) error_rows: usize,
    /// The rows with a route X value.
    pub(crate) x_rows: usize,
    /// The largest error of route O, in units of `eps * scale` of its row (the bound is `k`).
    pub(crate) worst: f64,
}

/// Replays every row of `function` through `f(variant, args)`.
///
/// - Column `error`: `NoValue` must give `Error::NoValue`; `InvalidInput:<name>` must give
///   `Error::InvalidInput` with that name.
/// - Route O, other rows: `|y - o| <= k * eps * scale` (a row with scale 0 must give
///   exactly `o`).
/// - Route X: `|y - x| <= k * eps * scale + |x - o|` where the row has an `x`.
pub(crate) fn replay<T: Float, F: Fn(&str, &[T]) -> Result<T, Error>>(
    function: &str,
    f: F,
) -> Report {
    let t = Table::read::<T>();
    let (cf, cv, ca) = (t.col("function"), t.col("variant"), t.col("args"));
    let (ce, co, cs, ck, cx) = (
        t.col("error"),
        t.col("o"),
        t.col("scale"),
        t.col("k"),
        t.col("x"),
    );
    let mut report = Report::default();
    let mut failures = Vec::new();
    for r in t.rows.iter().filter(|r| r[cf] == function) {
        report.rows += 1;
        let a = args::<T>(&r[ca]);
        let at = format!("{} {function} variant={} args={}", t.name, r[cv], r[ca]);
        let got = f(&r[cv], &a);
        let error = r[ce].as_str();
        if error != "-" {
            report.error_rows += 1;
            let ok = match error.strip_prefix("InvalidInput:") {
                Some(want) => matches!(got, Err(Error::InvalidInput { name, .. }) if name == want),
                None => matches!(got, Err(Error::NoValue { .. })),
            };
            if !ok {
                failures.push(format!("{at}: expected {error}, got {got:?}"));
            }
            continue;
        }
        let o = num(&r[co]);
        let y = match got {
            Ok(y) => y.to_f64(),
            Err(err) => {
                failures.push(format!("{at}: expected {o:e}, got the error {err:?}"));
                continue;
            }
        };
        let unit = eps::<T>() * num(&r[cs]);
        let bound = num(&r[ck]) * unit;
        if unit > 0.0 {
            report.worst = report.worst.max((y - o).abs() / unit);
        }
        if !within((y - o).abs(), bound) {
            failures.push(format!(
                "{at}: route O: got {y:e}, oracle {o:e}, error {:e}, bound {bound:e}",
                (y - o).abs()
            ));
        }
        if let Some(x) = opt(&r[cx]) {
            report.x_rows += 1;
            if !within((y - x).abs(), bound + (x - o).abs()) {
                failures.push(format!("{at}: route X: got {y:e}, x {x:e}"));
            }
        }
    }
    assert!(report.rows > 0, "{}: no rows of {function}", t.name);
    finish(&t.name, &failures);
    eprintln!("{} {function}: {report:?}", t.name);
    report
}

/// `|a - b| <= k * eps * |b|` in the type `T` (a helper for the route P tests).
pub(crate) fn close<T: Float>(a: T, b: T, k: f64) -> bool {
    within(
        (a.to_f64() - b.to_f64()).abs(),
        k * eps::<T>() * b.to_f64().abs(),
    )
}

/// Names every helper, so that none is dead code in a test file that uses only some.
#[test]
fn common_helpers_are_used() {
    let t = Table::read::<f64>();
    assert!(t.rows.len() > 100);
    assert!(Table::read::<f32>().rows.len() > 100);
    assert!(opt("-").is_none() && within(num("1.5"), 2.0) && eps::<f32>() > eps::<f64>());
    assert_eq!(args::<f64>("1;2.5").len(), 2);
    assert_eq!(complex(&[1.0_f64, -2.0]), Complex::new(1.0, -2.0));
    assert_eq!(point(&[3.0_f32, 4.0]).len(), 2);
    assert_eq!(halves(&[1.0_f64, 2.0, 3.0, 4.0]).0.len(), 2);
    assert!(close(part("im", Complex::new(1.0_f64, 2.0)), 2.0, 0.0));
    assert!(close(part("re", Complex::new(1.0_f32, 2.0)), 1.0, 0.0));
    finish("none", &[]);
    let r = replay::<f64, _>("molar_concentration_water_vapour", |_, a| {
        ricemath_outdoor_sound::molar_concentration_water_vapour(a[0], a[1], a[2])
    });
    assert!(r.rows > 0);
    assert_eq!(Report::default().rows, 0);
}
