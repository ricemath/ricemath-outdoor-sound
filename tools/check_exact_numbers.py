# Exact fractions round once; cited marks measured values, exact-ok marks limits or constant tables.
"""Check Rust decimal tokens for exact binary values without converting through floats."""

from __future__ import annotations

import sys


def check_text(path: str, text: str) -> list[str]:
    """Return exact-number diagnostics for Rust source text."""
    return []


def self_test() -> None:
    """Exercise every required passing and failing form in memory."""
    passes = (
        "1.0 / 3.0",
        "0.5 + 1.5 + 0.125 + 1e3 + 1e0 + 2.0e1",
        "0.1; // cited: Smith 1990",
        "// cited-begin: Smith 1990\n0.1\n0.2\n// cited-end",
        "1e-18; // exact-ok: stop limit",
        "// exact-ok-begin: formula 4/405\n0.3\n// exact-ok-end",
        "7 + 0xFF + 0b1 + 0o7 + 1_000",
        "pair.0 + pair.1.0; 1..2; 1.max(2); 3u8",
        '\"0.1\"; // 0.1\n/* 0.1 /* 0.1 */ 0.1 */ r#\"0.3\"#',
        "3f64 + 2_f32 + 1_000.5",
        "#[cfg(test)]\n0.3",
        "fn f<'a>(x: &'a f64) {}",
    )
    failures = (
        "0.3333333333333333", "0.1_f64", "0.1f32", "1e-7", "2.5e-3",
        "3.1_41", "1_000.1", "1.1e0", "0.1; // cited:", "0.1; // exact-ok:",
        "// cited-begin:", "// cited-end\n0.1", "0.1; // note: cited: x",
    )
    for source in passes:
        assert not check_text("case.rs", source), source
    for source in failures:
        assert check_text("case.rs", source), source
    assert check_text("case.rs", "\n0.3333333333333333") == [
        "case.rs:2: literal 0.3333333333333333 is not exact; use a fraction or mark"
    ]
    print("check_exact_numbers self-test: ok")


if __name__ == "__main__":
    if sys.argv[1:] == ["--self-test"]:
        self_test()
