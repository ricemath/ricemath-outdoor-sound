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


SKIP_DIRS = {".git", "target", "vendor", "node_modules"}


def spellings(name: str) -> list[str]:
    """Return the spellings of a snake_case name in the languages of the repository."""
    parts = name.split("_")
    camel = parts[0] + "".join(p.capitalize() for p in parts[1:])
    pascal = "".join(p.capitalize() for p in parts)
    ada = "_".join(p.capitalize() for p in parts)
    upper = name.upper()
    return [name, camel, pascal, ada, upper]


def name_pattern(names: list[str]) -> re.Pattern[str]:
    """Return one pattern that matches any withdrawn name in any spelling, with its form suffix."""
    alternatives = []
    for name in names:
        for spelled in spellings(name):
            if spelled == name:
                prefix = r"(?:\w*_)?"
                suffix = r"(?:_u|_propagate|_f32)?"
            else:
                prefix = r"(?:\w*\.)?"
                suffix = r"(?:U|Propagate|_U|_PROPAGATE)?"
            alternatives.append(prefix + re.escape(spelled) + suffix)
    return re.compile(r"(?<![A-Za-z0-9])(?:" + "|".join(alternatives) + r")(?![A-Za-z0-9])")


def page_sections(text: str) -> list[tuple[str, bool]]:
    """Split a page into parts (heading to heading).

    Return each part's code text and whether the part says withdrawn.
    """
    parts: list[tuple[str, bool]] = []
    code: list[str] = []
    prose: list[str] = []
    in_code = False
    for line in text.split("\n"):
        if line.lstrip().startswith("```"):
            in_code = not in_code
            continue
        if in_code:
            code.append(line)
        elif line.startswith("#") and not in_code:
            parts.append(("\n".join(code), "withdrawn" in "\n".join(prose).lower()))
            code, prose = [], []
        else:
            prose.append(line)
    parts.append(("\n".join(code), "withdrawn" in "\n".join(prose).lower()))
    return parts


def page_errors(text: str, names: list[str], label: str) -> list[str]:
    """Return one error line for each code block that calls a withdrawn name unannounced.

    A part that says "withdrawn" in its prose is exempt.
    """
    pattern = name_pattern(names)
    errors: list[str] = []
    for code, says in page_sections(text):
        if says:
            continue
        errors.extend(
            f"{label}: code block calls withdrawn name {match.group(0)!r}"
            for match in pattern.finditer(code)
        )
    return errors


def page_check(root: Path, names: list[str]) -> list[str]:
    """Return the error lines of every Markdown page of the repository."""
    errors = []
    for page in sorted(root.rglob("*.md")):
        if SKIP_DIRS & set(page.relative_to(root).parts):
            continue
        errors += page_errors(page.read_text(encoding="utf-8"), names, str(page.relative_to(root)))
    return errors


def page_self_test() -> None:
    """Check one bad page and one good page of the page check."""
    names = ["saturation_pressure_ratio", "attenuation_coefficient"]
    bad = "# Ex\n\n```go\nr, _ := outdoorsound.SaturationPressureRatio(1.0)\n```\n"
    good = (
        "# Ex\n\nWithdrawn: this function gives an error and no value.\n\n"
        "```go\nr, _ := outdoorsound.SaturationPressureRatio(1.0)\n```\n"
    )
    other = "# Ex\n\n```go\nr, _ := outdoorsound.PointSourceLevel(1.0)\n```\n"
    assert page_errors(bad, names, "bad.md"), "bad page passed"
    assert not page_errors(good, names, "good.md"), "good page failed"
    assert not page_errors(other, names, "other.md"), "page of a live function failed"
    assert page_errors("```rust\nlet x = attenuation_coefficient_u(1.0);\n```\n", names, "bad2.md")
    assert not page_errors("Use attenuation_coefficient in prose.\n", names, "prose.md")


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
    page_self_test()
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
    root = Path(__file__).resolve().parent.parent
    errors = check(root)
    errors += page_check(root, names((root / "docs/withdrawn.txt").read_text()))
    for e in errors:
        print(f"check_withdrawn: {e}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
