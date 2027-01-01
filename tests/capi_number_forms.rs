//! C forms cover the shared index, including explicit reasons for omitted forms.
#[cfg(test)]
mod common;

use std::{fs, path::Path};

#[test]
fn every_index_form_has_a_c_declaration_or_a_page_reason() {
    let root = Path::new(env!("CARGO_MANIFEST_DIR"));
    if !root.join("capi").is_dir() {
        return;
    }
    let index = fs::read_to_string(root.join("docs/number-forms.tsv")).unwrap();
    let header = fs::read_to_string(root.join("capi/include/ricemath_outdoorsound.h")).unwrap();
    let pages = ["docs/c-api.md", "capi/README.md"]
        .map(|name| fs::read_to_string(root.join(name)).unwrap());
    for line in index.lines().skip(1) {
        let cells: Vec<_> = line.split('\t').collect();
        for (column, ending) in [(3, "f32"), (5, "ratio"), (6, "i64")] {
            if cells[column] == "-" {
                continue;
            }
            let name = format!("rm_outdoorsound_{}_{ending}", cells[1]);
            assert!(
                header.contains(&format!(" {name}("))
                    || pages
                        .iter()
                        .all(|page| page.contains(&format!("`{name}`: "))),
                "{name} has neither a declaration nor a reason on the C page"
            );
        }
    }
}
