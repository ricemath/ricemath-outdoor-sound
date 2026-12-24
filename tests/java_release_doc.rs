//! The Java user page shows plain calls first, then side-by-side measured calls; the scope is complete.

const README: &str = include_str!("../java/README.md");
const DOC: &str = include_str!("../docs/uncertainty-scope.md");
const JAVA: &str =
    include_str!("../java/src/main/java/com/ricemath/outdoorsound/OutdoorSound.java");
const EXAMPLE: &str =
    include_str!("../java/src/test/java/com/ricemath/outdoorsound/MeasuredExample.java");
const GATE: &str = include_str!("../tools/gate.sh");

fn section<'a>(text: &'a str, head: &str) -> &'a str {
    let start = text.find(head).expect("section exists");
    let rest = &text[start + head.len()..];
    &rest[..rest.find("\n## ").unwrap_or(rest.len())]
}

fn camel(name: &str) -> String {
    let mut out = String::new();
    let mut up = false;
    for c in name.chars() {
        if c == '_' {
            up = true;
        } else if up {
            out.extend(c.to_uppercase());
            up = false;
        } else {
            out.push(c);
        }
    }
    out
}

#[test]
fn plain_example_comes_first_and_has_no_uncertainty_words() {
    let example = section(README, "\n## Example\n");
    for word in ["Measured", "uncertain", "stdDev", "standard deviation"] {
        assert!(!example.contains(word), "opening example names {word}");
    }
    let plain = README.find("\n## Example\n").unwrap();
    let later = README.find("\n## Uncertainty\n").unwrap();
    assert!(plain < later);
}

#[test]
fn uncertainty_section_has_side_by_side_calls_and_plain_unchanged_note() {
    let text = section(README, "\n## Uncertainty\n");
    assert!(text.contains("Plain calls do not change"));
    assert!(text.contains("| Plain call | Measured call |"));
    assert!(text.contains("OutdoorSound.pointSourceLevel(100.0, 1.0, 50.0)"));
    assert!(text.contains("OutdoorSound.pointSourceLevel(new Measured(100.0, 1.0)"));
    assert!(text.contains("near_limit"));
    assert!(text.contains("Measured: 55.029 dB, standard deviation 1.004 dB"));
}

#[test]
fn measured_example_compares_bits_and_prints_the_standard_deviation() {
    assert!(EXAMPLE.contains("doubleToRawLongBits(plain)"));
    assert!(EXAMPLE.contains("measured.stdDev()"));
    assert!(GATE.contains("com.ricemath.outdoorsound.MeasuredExample"));
}

#[test]
fn every_in_scope_method_has_a_same_name_measured_overload() {
    let mut count = 0;
    for line in DOC.lines().filter(|l| l.contains("_propagate` | in scope")) {
        let name = line
            .split('`')
            .nth(1)
            .unwrap()
            .trim_end_matches("_propagate");
        let method = camel(name);
        assert!(
            JAVA.contains(&format!("public static UncertainResult {method}(Measured"))
                || JAVA.contains(&format!(
                    "public static ComplexUncertainResult {method}(Measured"
                )),
            "missing Measured overload: {method}"
        );
        count += 1;
    }
    assert!(count >= 23, "found {count} rows");
}
