//! Checks the table format of docs/benchmarks.md and the `simd` lines of README.md.

const DOC: &str = include_str!("../docs/benchmarks.md");
const README: &str = include_str!("../README.md");
const FUNCTIONS: [&str; 3] = [
    "path_length_difference",
    "specular_cos_angle",
    "fresnel_number",
];
const SIZES: [&str; 3] = ["64", "1000", "100000"];

#[test]
fn table_has_three_sizes_for_each_function() {
    let header = "| function | n | scalar loop ns | batch scalar ns | batch simd ns |";
    assert!(DOC.lines().any(|l| l == header));
    for f in FUNCTIONS {
        for n in SIZES {
            let prefix = ["| ", f, " | ", n, " | "].concat();
            let row = DOC
                .lines()
                .find(|l| l.starts_with(&prefix))
                .unwrap_or_default();
            let cells: Vec<&str> = row.split('|').map(str::trim).collect();
            assert_eq!(cells.len(), 7, "row {f} {n}");
            for c in cells.iter().skip(3).take(3) {
                assert!(
                    c.parse::<f64>().is_ok_and(|v| v > 0.0),
                    "cell {c} of {f} {n}"
                );
            }
        }
    }
}

#[test]
fn doc_names_the_command() {
    assert!(DOC.contains("cargo bench --features simd --bench batch"));
}

#[test]
fn readme_shows_feature_and_same_bits() {
    assert!(README.contains("--features simd"));
    assert!(README.contains("same bits"));
}
