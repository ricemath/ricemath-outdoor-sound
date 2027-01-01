//! The budget function has a resolved uncertainty mark in the number-form list.
#![cfg(test)]

#[cfg(test)]
mod common;

#[test]
fn named_functions_have_no_pending_uncertainty_reason() {
    let root = std::path::Path::new(env!("CARGO_MANIFEST_DIR"));
    let lists = root.join("docs/number-forms");
    if !lists.is_dir() {
        eprintln!("number-form lists are absent from the unpacked package");
        return;
    }
    for (module, name) in [("budget", "a_weighted_level")] {
        let text = std::fs::read_to_string(lists.join(format!("{module}.tsv"))).unwrap();
        let mut lines = text.lines();
        let header: Vec<_> = lines.next().unwrap().split('\t').collect();
        let reason = header.iter().position(|cell| *cell == "reason").unwrap();
        let row = lines
            .map(|line| line.split('\t').collect::<Vec<_>>())
            .find(|cells| cells.first().copied() == Some(name))
            .unwrap_or_else(|| panic!("{module}::{name}: absent row"));
        let reason = row.get(reason).expect("reason column");
        assert!(!reason.contains("to do"), "{module}::{name}: {reason}");
    }
}
