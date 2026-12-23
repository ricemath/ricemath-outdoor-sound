//! Each public function of `src/` is a row of `docs/uncertainty-scope.md`, with in scope or a reason.

const DOC: &str = include_str!("../docs/uncertainty-scope.md");
const SOURCES: [&str; 9] = [
    include_str!("../src/absorption.rs"),
    include_str!("../src/barrier.rs"),
    include_str!("../src/budget.rs"),
    include_str!("../src/ground.rs"),
    include_str!("../src/reflection.rs"),
    include_str!("../src/refraction.rs"),
    include_str!("../src/spreading.rs"),
    include_str!("../src/batch.rs"),
    include_str!("../src/types.rs"),
];

fn public_functions() -> Vec<String> {
    let mut names = Vec::new();
    for source in SOURCES {
        for line in source.lines() {
            let rest = line
                .trim_start()
                .strip_prefix("pub fn ")
                .or_else(|| line.trim_start().strip_prefix("pub const fn "));
            if let Some(rest) = rest {
                let name: String = rest
                    .chars()
                    .take_while(|c| c.is_alphanumeric() || *c == '_')
                    .collect();
                names.push(name);
            }
        }
    }
    names
}

#[test]
fn each_public_function_is_a_row_with_scope_or_reason() {
    let names = public_functions();
    let table = DOC
        .split("## Table of functions")
        .nth(1)
        .unwrap_or_default();
    assert!(names.len() >= 29, "found only {} functions", names.len());
    for name in names {
        let prefix = format!("| `{name}` | ");
        let row = table.lines().find(|l| l.starts_with(&prefix));
        let Some(row) = row else {
            panic!("no row for {name}");
        };
        let cells: Vec<&str> = row.split('|').map(str::trim).collect();
        let scope = cells.get(2).copied().unwrap_or_default();
        let reason = cells.get(3).copied().unwrap_or_default();
        assert!(
            scope == "in scope" || scope == "not in scope",
            "{name}: {scope}"
        );
        assert!(!reason.is_empty(), "{name}: no reason or limits");
    }
}
