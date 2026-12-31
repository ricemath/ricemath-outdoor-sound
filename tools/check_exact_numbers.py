# Exact fractions round once; cited marks measured values, exact-ok marks limits or constant tables.
"""Check Rust decimal tokens for exact binary values without converting through floats."""

from __future__ import annotations

import re
import sys
from fractions import Fraction
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LEXEME = re.compile(
    r"(?P<block>/\*)|(?P<comment>//[^\n]*)"
    r'|(?P<raw>(?:br|cr|r)(?P<hashes>\#*)"[\s\S]*?"(?P=hashes))'
    r'|(?P<string>(?:b|c)?"(?:\\[\s\S]|[^"\\])*")'
    r"|(?P<char>b?'(?:\\(?:u\{[0-9a-fA-F_]+\}|x[0-9a-fA-F]{2}|[^\n])|[^'\\\n])')"
    r"|(?P<word>[^\W\d]\w*)|(?P<other>[\s\S])"
)
TOKENS = re.compile(
    r"(?P<number>0[xob][0-9a-fA-F_]+(?:[iu](?:8|16|32|64|128|size))?"
    r"|[0-9][0-9_]*(?:\.[0-9][0-9_]*|\.(?![.\w]))?"
    r"(?:[eE][+-]?[0-9][0-9_]*)?(?:[a-zA-Z][a-zA-Z0-9_]*)?)"
    r"|[^\W\d]\w*|\.\.=|\.\.|[^\s]"
)


def block_end(text: str, start: int) -> int:
    """Find the end of a Rust block comment, including nested comments."""
    depth = 1
    for match in re.finditer(r"/\*|\*/", text[start:]):
        depth += 1 if match[0] == "/*" else -1
        if not depth:
            return start + match.end()
    return len(text)


def mask_rust(text: str) -> tuple[str, dict[int, str]]:
    """Blank non-code while preserving line positions and real line comments."""
    pieces: list[str] = []
    comments: dict[int, str] = {}
    offset, line = 0, 1
    while offset < len(text):
        match = LEXEME.match(text, offset)
        assert match is not None
        end = (
            block_end(text, match.end()) if match.lastgroup == "block" else match.end()
        )
        value = text[offset:end]
        if match.lastgroup == "comment":
            comments[line] = value[2:].strip()
        if match.lastgroup in {"word", "other"}:
            pieces.append(value)
        else:
            pieces.append(re.sub(r"[^\n]", " ", value))
        line += value.count("\n")
        offset = end
    return "".join(pieces), comments


def mark_line(comment: str, active: set[str]) -> tuple[bool, str | None]:
    """Apply a recognized line mark and reject an empty reason or citation."""
    for kind in ("cited", "exact-ok"):
        if comment == f"{kind}-end":
            active.discard(kind)
    match = re.fullmatch(r"(cited|exact-ok)(-begin)?:\s*(.*)", comment)
    if match is None:
        return bool(active), None
    if not match[3].strip():
        return bool(active), "mark needs text after the colon"
    if match[2]:
        active.add(match[1])
    return True, None


def is_decimal(literal: str) -> bool:
    """Distinguish Rust decimal float tokens from integer and based literals."""
    if literal.startswith(("0x", "0o", "0b")) or re.search(
        r"[iu](?:8|16|32|64|128|size)$", literal
    ):
        return False
    return "." in literal or "e" in literal.lower() or literal.endswith(("f32", "f64"))


def is_exact(literal: str) -> bool:
    """Test the decimal's reduced denominator using only exact rational arithmetic."""
    value = re.sub(r"f(?:32|64)$", "", literal).replace("_", "")
    denominator = Fraction(value).denominator
    return denominator & (denominator - 1) == 0


def check_text(path: str, text: str) -> list[str]:
    """Return exact-number diagnostics for Rust source text."""
    code, comments = mask_rust(text)
    errors: list[str] = []
    active: set[str] = set()
    previous = ""
    for line, content in enumerate(code.splitlines(), 1):
        if content.strip() == "#[cfg(test)]":
            break
        allowed, error = mark_line(comments.get(line, ""), active)
        if error:
            errors.append(f"{path}:{line}: {error}")
        for match in TOKENS.finditer(content):
            literal = match[0]
            if (
                match.lastgroup == "number"
                and previous != "."
                and is_decimal(literal)
                and not allowed
                and not is_exact(literal)
            ):
                errors.append(
                    f"{path}:{line}: literal {literal} is not exact; use a fraction or mark"
                )
            previous = literal
    return errors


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
        "1usize + 2isize + 3_u64 + 4i128 + 0xff_u8",
        "pair.0 + pair.1.0; 1..2; 1.max(2); 3u8",
        '"0.1"; // 0.1\n/* 0.1 /* 0.1 */ 0.1 */ r#"0.3"#',
        "3f64 + 2_f32 + 1_000.5",
        "#[cfg(test)]\n0.3",
        "fn f<'a>(x: &'a f64) {}",
        "'x'; '\\n'; '\\u{31}'; '\\x31'; b'x'; r\"0.1\"; br##\"0.2\"##",
        'r###"0.1 "# 0.2"###; c"0.3"; cr#"0.3"#',
        "1..=2; 2.; 2.f64_method(); item_0_1; 0xdead_beefusize",
        "// exact-ok-begin: generator sqrt(2)\n1.4142135623730951\n// exact-ok-end",
        "// cited-begin: source\n0.1; // an ordinary comment\n// cited-end",
        '"#[cfg(test)]"; /* #[cfg(test)] */ 0.5',
    )
    failures = (
        "0.3333333333333333",
        "0.1_f64",
        "0.1f32",
        "1e-7",
        "2.5e-3",
        "3.1_41",
        "1_000.1",
        "1.1e0",
        "0.1; // cited:",
        "0.1; // exact-ok:",
        "// cited-begin:",
        "// cited-end\n0.1",
        "0.1; // note: cited: x",
        "// exact-ok-begin:",
        "// exact-ok-begin: \t",
        "// cited: \t",
        "// exact-ok-begin: generator\n0.3\n// exact-ok-end\n0.3",
        '"// cited: source"; 0.1',
        "/* // cited: source */ 0.1",
        'r#"#[cfg(test)]"#; 0.1',
        "// #[cfg(test)]\n0.1",
        "/* outer /* nested */ end */\n0.1",
        "'x'; 0.1; fn f<'a>(x: &'a f64) {}",
        "1usize; 0.1; 2isize",
        "value.0 + 0.1",
        "1..2; 0.1",
        "// cited-begin: source\n0.1\n// cited-end\n0.2",
        "0.1; // exact-ok-begin:",
    )
    for source in passes:
        assert not check_text("case.rs", source), source
    for source in failures:
        assert check_text("case.rs", source), source
    assert check_text("case.rs", "\n0.3333333333333333") == [
        "case.rs:2: literal 0.3333333333333333 is not exact; use a fraction or mark"
    ]
    print("check_exact_numbers self-test: ok")


def check_scope(root: Path) -> list[str]:
    """Check every listed file and report missing files as failures."""
    errors: list[str] = []
    for entry in (
        (root / "tools/exact_scope.txt").read_text(encoding="utf-8").splitlines()
    ):
        if not entry.strip():
            continue
        path = root / entry
        if not path.is_file():
            errors.append(f"{entry}: not a file")
            continue
        errors.extend(check_text(entry, path.read_text(encoding="utf-8")))
    return errors


def main() -> int:
    """Run the in-memory tests or the repository scope check."""
    if sys.argv[1:] == ["--self-test"]:
        self_test()
        return 0
    if sys.argv[1:]:
        print("usage: check_exact_numbers.py [--self-test]", file=sys.stderr)
        return 1
    try:
        errors = check_scope(ROOT)
    except OSError as error:
        print(f"check_exact_numbers: {error}", file=sys.stderr)
        return 1
    if errors:
        print("\n".join(errors), file=sys.stderr)
        return 1
    print("check_exact_numbers: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main())
