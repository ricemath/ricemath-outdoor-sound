//! Number-form inventories and the public exact-input contract.

#[cfg(test)]
mod common;

use ricemath_outdoor_sound as r;
use std::path::Path;

#[test]
fn assigned_lists_have_all_forms_or_reasons() {
    let folder = Path::new(env!("CARGO_MANIFEST_DIR")).join("docs/number-forms");
    if !folder.is_dir() {
        eprintln!("number-form lists are absent from the crate package");
        return;
    }
    for module in [
        "absorption",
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
