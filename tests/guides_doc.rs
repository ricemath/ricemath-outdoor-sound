//! Runs the Rust example of each task guide in docs/guide/ and compares its printed result with the text block after it.

use std::path::PathBuf;

use ricemath_outdoor_sound::barrier::{
    barrier_path_difference, fresnel_number, kurze_anderson_attenuation,
};
use ricemath_outdoor_sound::budget::receiver_level;
use ricemath_outdoor_sound::spreading::{divergence_between, point_source_level};

fn guide_dir() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("docs/guide")
}

fn run_point() -> String {
    format!(
        "{:.2} dB",
        point_source_level(100.0_f64, 1.0, 50.0).unwrap()
    )
}

fn run_change() -> String {
    format!("{:.2} dB", divergence_between(10.0_f64, 40.0).unwrap())
}

fn run_listener() -> String {
    format!(
        "{:.2} dB",
        receiver_level(100.0_f64, 3.0, &[20.0, 5.0]).unwrap()
    )
}

fn run_barrier() -> String {
    let z = barrier_path_difference([0.0_f64, 1.0], [20.0, 4.0], [50.0, 1.5]).unwrap();
    let n = fresnel_number(z, 0.343).unwrap();
    let loss = kurze_anderson_attenuation(n).unwrap();
    format!("{z:.4} m, N {n:.4}, {loss:.2} dB")
}

/// A guide file, the call text its Rust block must contain, and the function that runs the call.
type Case = (&'static str, &'static str, fn() -> String);

const CASES: [Case; 4] = [
    (
        "level-at-a-distance-from-a-point-source.md",
        "point_source_level(100.0_f64, 1.0, 50.0)",
        run_point,
    ),
    (
        "level-change-with-distance.md",
        "divergence_between(10.0_f64, 40.0)",
        run_change,
    ),
    (
        "level-at-a-listener.md",
        "receiver_level(100.0_f64, 3.0, &[20.0, 5.0])",
        run_listener,
    ),
    (
        "loss-of-a-barrier.md",
        "barrier_path_difference([0.0_f64, 1.0], [20.0, 4.0], [50.0, 1.5])",
        run_barrier,
    ),
];

/// The body of each fenced block with its language, in page order.
fn fences(text: &str) -> Vec<(String, String)> {
    let mut out = Vec::new();
    let mut lines = text.lines();
    while let Some(line) = lines.next() {
        if let Some(lang) = line.trim_end().strip_prefix("```") {
            let body: Vec<&str> = lines
                .by_ref()
                .take_while(|l| l.trim_end() != "```")
                .collect();
            out.push((lang.to_string(), body.join("\n")));
        }
    }
    out
}

#[test]
fn each_task_guide_prints_the_result_of_its_call() {
    let dir = guide_dir();
    if !dir.is_dir() {
        println!("docs/guide is not in this tree: skipped");
        return;
    }
    for (file, call, run) in CASES {
        let text = std::fs::read_to_string(dir.join(file)).expect("guide file is missing");
        let blocks = fences(&text);
        let at = blocks
            .iter()
            .position(|b| b.0 == "rust")
            .expect("no rust block");
        assert!(blocks[at].1.contains(call), "{file}: the call differs");
        assert_eq!(blocks[at + 1].0, "text", "{file}: no result block");
        assert_eq!(blocks[at + 1].1, run(), "{file}: wrong result");
        assert!(
            blocks.iter().any(|b| b.0 == "python"),
            "{file}: no Python block"
        );
    }
}

#[test]
fn the_index_links_each_guide_and_has_the_question_section() {
    let dir = guide_dir();
    if !dir.is_dir() {
        println!("docs/guide is not in this tree: skipped");
        return;
    }
    let index = std::fs::read_to_string(dir.join("index.md")).expect("index is missing");
    assert!(index.contains("## Which function do I need?"));
    assert!(index.contains("numbers-with-an-uncertainty.md"));
    for (file, _, _) in CASES {
        assert!(index.contains(&format!("]({file})")), "index lacks {file}");
        let text = std::fs::read_to_string(dir.join(file)).expect("guide file is missing");
        assert!(text.lines().count() <= 80, "{file}: too long");
    }
}
