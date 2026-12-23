//! Checks that public calls explain their use and connect to related calls and reading aids.

#[cfg(test)]
mod common;

const SOURCES: [(&str, &str); 11] = [
    ("absorption", include_str!("../src/absorption.rs")),
    ("barrier", include_str!("../src/barrier.rs")),
    ("budget", include_str!("../src/budget.rs")),
    ("ground", include_str!("../src/ground.rs")),
    ("reflection", include_str!("../src/reflection.rs")),
    ("refraction", include_str!("../src/refraction.rs")),
    ("spreading", include_str!("../src/spreading.rs")),
    ("types", include_str!("../src/types.rs")),
    ("float", include_str!("../src/float.rs")),
    ("batch", include_str!("../src/batch.rs")),
    ("kernel", include_str!("../src/batch/kernel.rs")),
];

#[test]
fn public_calls_explain_use_and_link_related_calls() {
    let mut count = 0;
    for (module, source) in SOURCES {
        let source = source.split("macro_rules!").next().unwrap_or(source);
        let mut docs = String::new();
        for line in source.lines().map(str::trim) {
            if let Some(doc) = line.strip_prefix("///") {
                docs.push_str(doc.trim_start());
                docs.push('\n');
            } else if line.starts_with("#[") {
                continue;
            } else {
                if line.starts_with("pub fn ")
                    || line.starts_with("pub const fn ")
                    || (module == "float" && line.starts_with("fn "))
                {
                    let intro = docs.split("\n\n").next().unwrap_or("");
                    assert!(intro.contains("Use "), "{module}: {line}: no use case");
                    let fit = docs.split("# How it fits\n").nth(1).unwrap_or("");
                    let fit = fit.split("\n\n").next().unwrap_or("");
                    assert!(fit.contains("[`"), "{module}: {line}: no related call");
                    assert!(
                        fit.contains("https://en.wikipedia.org/wiki/"),
                        "{module}: {line}: no reading aid"
                    );
                    count += 1;
                }
                docs.clear();
            }
        }
    }
    assert_eq!(count, 51);
}
