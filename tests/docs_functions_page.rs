//! Checks the function page: each section explains its method and links on, and the drawings are safe.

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
