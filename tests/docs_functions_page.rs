//! Checks the function page: each section explains its method and links on, and the drawings are safe.

#[cfg(test)]
mod common;

const PAGE: &str = include_str!("../docs/pages/functions.md");
const SVGS: [(&str, &str); 2] = [
    (
        "ground-reflection.svg",
        include_str!("../docs/images/ground-reflection.svg"),
    ),
    (
        "barrier-path.svg",
        include_str!("../docs/images/barrier-path.svg"),
    ),
];

#[test]
fn every_function_section_has_detail_then_fit() {
    let mut count = 0;
    for sec in PAGE.split("\n### ").skip(1) {
        let name = sec.lines().next().unwrap_or("");
        let plain = sec.find("**In plain words:**").unwrap_or(usize::MAX);
        let detail = sec.find("\n\n**More detail:**").unwrap_or(0);
        let fit = sec.find("\n\n**How it fits:**").unwrap_or(0);
        assert!(plain < detail && detail < fit, "order in {name}");
        assert!(sec[fit..].contains("](#"), "no function link in {name}");
        count += 1;
    }
    assert_eq!(count, 46);
}

#[test]
fn drawings_are_small_and_self_contained() {
    for (name, svg) in SVGS {
        assert!(svg.len() <= 40_000, "{name} size");
        assert!(
            svg.contains("<title") && svg.contains("<desc"),
            "{name} title"
        );
        assert!(!svg.contains("<script"), "{name} script");
        assert!(
            !svg.contains(" onload=") && !svg.contains(" onclick="),
            "{name} handler"
        );
        assert!(
            !svg.contains("href") && !svg.contains("url(") && !svg.contains("@font-face"),
            "{name} external"
        );
        assert!(
            PAGE.contains(&format!("](../images/{name})")),
            "{name} not used"
        );
        assert!(svg.contains("font-size=\"14\""), "{name} text size");
    }
}

#[test]
fn detail_blocks_have_reading_links_and_sentence_bounds() {
    for section in PAGE.split("\n### ").skip(1) {
        let name = section.lines().next().unwrap_or("");
        let detail = section
            .split("**More detail:** ")
            .nth(1)
            .unwrap_or("")
            .split("\n\n")
            .next()
            .unwrap_or("");
        let sentences = detail.split(". ").count();
        assert!(
            (2..=6).contains(&sentences),
            "{name}: {sentences} detail sentences"
        );
        assert!(
            detail.contains("https://en.wikipedia.org/wiki/"),
            "{name}: no reading link"
        );
    }
}

#[test]
fn fit_blocks_link_to_existing_other_functions() {
    let names: Vec<_> = PAGE
        .split("\n### ")
        .skip(1)
        .filter_map(|section| section.lines().next())
        .collect();
    for section in PAGE.split("\n### ").skip(1) {
        let name = section.lines().next().unwrap_or("");
        let fit = section
            .split("**How it fits:** ")
            .nth(1)
            .unwrap_or("")
            .split("\n\n")
            .next()
            .unwrap_or("");
        assert!(
            (1..=3).contains(&fit.split(". ").count()),
            "{name}: fit sentences"
        );
        let mut links = 0;
        for link in fit.split("](#").skip(1) {
            let target = link.split(')').next().unwrap_or("");
            assert!(names.contains(&target), "{name}: missing target {target}");
            assert_ne!(target, name, "{name}: link to itself");
            links += 1;
        }
        assert!(links > 0, "{name}: no related function");
    }
}
