//! Number-form inventories and the public exact-input contract.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound as r;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

fn tool(root: &Path, args: &[&str]) -> (bool, String) {
    let run = Command::new("python3")
        .arg("-I")
        .arg(root.join("tools/gen_number_forms.py"))
        .args(args)
        .output()
        .unwrap();
    let text = [run.stdout, run.stderr].concat();
    (run.status.success(), String::from_utf8(text).unwrap())
}

#[test]
fn generator_check_names_new_functions_and_open_cells() {
    let here = Path::new(env!("CARGO_MANIFEST_DIR"));
    if Command::new("python3").arg("--version").output().is_err() || !here.join("tools").is_dir() {
        return;
    }
    let root = PathBuf::from(env!("CARGO_TARGET_TMPDIR")).join("number-forms");
    let _ = fs::remove_dir_all(&root);
    fs::create_dir_all(root.join("src")).unwrap();
    fs::create_dir_all(root.join("tools")).unwrap();
    fs::copy(
        here.join("tools/gen_number_forms.py"),
        root.join("tools/gen_number_forms.py"),
    )
    .unwrap();
    let source = root.join("src/a.rs");
    fs::write(
        &source,
        "/// `half(1.0)`\npub fn half(x: f64) -> Result<f64, Error> {}\n\npub fn half_u() {}\n",
    )
    .unwrap();
    assert!(tool(&root, &["--write", "a"]).0);
    assert!(tool(&root, &["--check", "--complete"]).0);

    let text = fs::read_to_string(&source).unwrap();
    fs::write(
        &source,
        format!("{text}\npub fn twice(x: f64) -> f64 {{}}\n"),
    )
    .unwrap();
    let (ok, message) = tool(&root, &["--check", "--complete"]);
    assert!(!ok && message.contains("a.tsv: is old"), "{message}");
    assert!(tool(&root, &["--write", "a"]).0);
    let (ok, message) = tool(&root, &["--check", "--complete"]);
    assert!(
        !ok && message.contains("twice: replace the `?`"),
        "{message}"
    );
    let (ok, message) = tool(&root, &["--check"]);
    assert!(!ok && message.contains("without a list: none"), "{message}");
    fs::remove_dir_all(&root).unwrap();
}

#[test]
fn assigned_lists_have_all_forms_or_reasons() {
    let folder = Path::new(env!("CARGO_MANIFEST_DIR")).join("docs/number-forms");
    if !folder.is_dir() {
        eprintln!("number-form lists are absent from the crate package");
        return;
    }
    for module in [
        "absorption",
        "batch",
        "batch/kernel",
        "barrier",
        "budget",
        "ground",
        "reflection",
        "refraction",
        "spreading",
    ] {
        let text = std::fs::read_to_string(folder.join(format!("{module}.tsv"))).unwrap();
        let mut count = 0;
        for line in text.lines().skip(1).filter(|line| !line.starts_with('#')) {
            let cells: Vec<_> = line.split('\t').collect();
            assert_eq!(cells.len(), 9, "{module}: {line}");
            assert!(!cells.contains(&"?"), "{module}: {line}");
            for cell in &cells[1..6] {
                assert!(!cell.is_empty(), "{module}: {line}");
                if *cell == "-" {
                    assert!(!cells[8].is_empty(), "{module}: {line}");
                }
            }
            if cells[4] != "-" {
                assert!(!cells[7].is_empty(), "{module}: {line}");
            }
            count += 1;
        }
        assert!(count > 0, "{module}: empty list");
    }
}

#[test]
fn root_ratio_forms_accept_mixed_integer_widths_and_exact_fractions() {
    let fraction = r::Fraction::new(2, 3).unwrap();
    assert_eq!(
        r::fresnel_number_ratio(fraction, (4, 9)).unwrap(),
        r::Fraction::from_int(3)
    );
    assert_eq!(
        r::fresnel_number_ratio(-3_i32, 2_u64).unwrap(),
        r::Fraction::from_int(-3)
    );
    assert_eq!(
        r::fresnel_number_ratio(3_u32, 2_i64).unwrap(),
        r::Fraction::from_int(3)
    );
    let exact = 9_007_199_254_740_993_i64;
    assert_eq!(
        r::fresnel_number_ratio(exact, 2_i32).unwrap(),
        r::Fraction::from_int(i128::from(exact))
    );
    let rounded = r::point_source_level_ratio(90_i32, 1_u32, (3, 2)).unwrap();
    assert_eq!(
        rounded.to_bits(),
        r::point_source_level(90.0_f64, 1.0, 1.5).unwrap().to_bits()
    );
}

#[test]
fn ratios_preserve_domain_and_work_memory_errors() {
    for result in [
        r::fresnel_number_ratio(1, (1, 0)),
        r::fresnel_number_ratio(1, 0),
        r::fresnel_number_ratio(1, -1),
    ] {
        assert!(matches!(
            result,
            Err(r::Error::InvalidInput {
                name: "wavelength",
                ..
            })
        ));
    }
    assert!(matches!(
        r::point_source_level_ratio(90, 1, 9_007_199_254_740_993_i64),
        Err(r::Error::InvalidInput {
            name: "distance",
            ..
        })
    ));
    assert!(r::receiver_level_ratio(100, 3, &[20_i32, 5], &mut [0.0; 1]).is_err());
    let result = r::receiver_level_ratio(100_i64, 3_u64, &[(1, 2), (1, 4)], &mut [0.0; 2]).unwrap();
    assert_eq!(result.to_bits(), 102.25_f64.to_bits());
}
