"""Check docs/withdrawn.txt against src/ with the Python standard library.

Each name in docs/withdrawn.txt must be a public function in src/, its rustdoc must start with
"Withdrawn:" and the rustdoc must link to docs/WITHDRAWN.md.
"""

import re
import sys
from pathlib import Path


def names(text: str) -> list[str]:
    """Return the function names of withdrawn.txt; raise ValueError for a bad line."""
    out = []
    for line in text.splitlines():
        if not line.strip():
            continue
        if "\t" not in line:
            message = f"withdrawn.txt: no TAB in line: {line!r}"
            raise ValueError(message)
        name, reason = line.split("\t", 1)
        if not name or not reason.strip():
            message = f"withdrawn.txt: empty name or reason: {line!r}"
            raise ValueError(message)
        out.append(name)
    return out


def rustdoc(source: str, name: str) -> str | None:
    """Return the rustdoc text of a public function, or None when it is missing."""
    lines = source.split("\n")
    for k, line in enumerate(lines):
        if re.match(rf"pub fn {re.escape(name)}\b", line):
            doc = []
            j = k - 1
            while j >= 0 and lines[j].lstrip().startswith(("///", "//", "#[")):
                if lines[j].startswith("///"):
                    doc.append(lines[j][3:].strip())
                j -= 1
            return "\n".join(reversed(doc))
    return None


def check(root: Path) -> list[str]:
    """Return the error lines for the repository at root."""
    errors = []
    try:
        listed = names((root / "docs/withdrawn.txt").read_text())
    except (OSError, ValueError) as e:
        return [str(e)]
    if not (root / "docs/WITHDRAWN.md").is_file():
        errors.append("docs/WITHDRAWN.md is missing")
    source = "\n".join(p.read_text() for p in sorted((root / "src").rglob("*.rs")))
    for name in listed:
        doc = rustdoc(source, name)
        if doc is None:
            errors.append(f"{name}: no public function in src/")
        elif not doc.startswith("Withdrawn:"):
            errors.append(f"{name}: rustdoc does not start with 'Withdrawn:'")
        elif "docs/WITHDRAWN.md" not in doc:
            errors.append(f"{name}: rustdoc has no link to docs/WITHDRAWN.md")
    return errors


def self_test() -> None:
    """Run the checks of the checker on small inputs."""
    good = "/// Withdrawn: r; see docs/WITHDRAWN.md.\n///\n/// x\n// note\npub fn f() {}\n"
    first = rustdoc(good, "f")
    assert first is not None
    assert first.startswith("Withdrawn:")
    assert rustdoc("pub fn g() {}", "f") is None
    plain = rustdoc("/// Finds.\npub fn f() {}", "f")
    assert plain is not None
    assert not plain.startswith("Withdrawn:")
    assert names("a\tb\n") == ["a"]
    try:
        names("a b\n")
    except ValueError:
        return
    message = "a line without TAB passed"
    raise AssertionError(message)


def main() -> int:
    """Run the self-test, then the check of the repository."""
    self_test()
    if "--self-test" in sys.argv:
        print("check_withdrawn: self-test ok")
        return 0
    errors = check(Path(__file__).resolve().parent.parent)
    for e in errors:
        print(f"check_withdrawn: {e}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
