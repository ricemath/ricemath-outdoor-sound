//! Each in-scope `_propagate` row of `docs/uncertainty-scope.md` has a Java `...Propagate` method.

const DOC: &str = include_str!("../docs/uncertainty-scope.md");
const JAVA: &str =
    include_str!("../java/src/main/java/com/ricemath/outdoorsound/OutdoorSound.java");
const KINDS: &str =
    include_str!("../java/src/main/java/com/ricemath/outdoorsound/OutdoorSoundException.java");
const MEASURED: &str =
    include_str!("../java/src/main/java/com/ricemath/outdoorsound/Measured.java");
const POM: &str = include_str!("../java/pom.xml");

fn camel(name: &str) -> String {
    let mut out = String::new();
    let mut upper = false;
    for c in name.chars() {
        if c == '_' {
            upper = true;
        } else if upper {
            out.extend(c.to_uppercase());
            upper = false;
        } else {
            out.push(c);
        }
    }
    out
}

fn propagate_rows() -> Vec<String> {
    DOC.lines()
        .filter(|l| l.contains("_propagate` | in scope"))
        .filter_map(|l| l.split('`').nth(1))
        .map(|n| n.trim_end_matches("_propagate").to_string())
        .collect()
}

#[test]
fn each_in_scope_propagate_row_has_double_and_single_java_methods() {
    let rows = propagate_rows();
    assert!(rows.len() >= 23, "found {} rows", rows.len());
    for name in rows {
        let method = format!("{}Propagate(", camel(&name));
        for array in ["double", "float"] {
            let head =
                format!("{method}{array}[] values, {array}[] stdDevs, {array}[] correlation)");
            assert!(JAVA.contains(&head), "missing Java method: {head}");
        }
        let symbol = format!("rm_outdoorsound_{name}_propagate");
        assert!(JAVA.contains(&format!("\"{symbol}\"")), "{symbol}");
        assert!(JAVA.contains(&format!("\"{symbol}_f32\"")), "{symbol}_f32");
    }
}

#[test]
fn measured_and_exception_kinds_exist_and_the_pom_adds_no_dependency() {
    assert!(MEASURED.contains("record Measured(double value, double stdDev)"));
    assert!(MEASURED.contains("static Measured exact(double value)"));
    for kind in ["BAD_STD_DEV", "BAD_CORRELATION", "UNAVAILABLE"] {
        assert!(KINDS.contains(kind), "missing kind {kind}");
    }
    assert!(
        !POM.contains("<dependency>"),
        "the Java binding adds no dependency"
    );
}
