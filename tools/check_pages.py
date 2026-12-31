#!/usr/bin/env python3
"""Check shared user-page text with the Python standard library."""
import argparse
import posixpath
import re
from pathlib import Path

LANGUAGES = (
    "**Languages:** [Rust](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/README.md)"
    " | [Go](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/go/README.md)"
    " | [Python](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/python/README.md)"
    " | [JavaScript and TypeScript](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/wasm/js/README.md)"
    " | [C](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/c-api.md)"
    " | [R](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/r/README.md)"
    " | [Perl](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/perl.md)"
    " | [Java](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/java/README.md)"
    " | [Ada](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/ada.md)"
    " | [Kotlin](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/kotlin/README.md)"
    " | [Fortran](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/fortran/README.md)"
    " | [MATLAB and Octave](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/matlab.md)"
    " | [C# and .NET](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/csharp/README.md)"
    " | [Excel](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/excel.md)"
    " | [PHP](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/php/README.md)"
    " | [Swift](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/swift/README.md)"
    " | [Visual Basic](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/vb/README.md)"
    " | [COBOL](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/cobol/README.md)"
)
FOOTER = (
    "---\n"
    "**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice, who makes "
    "this library.\n\n"
    "Copyright (c) 2026 Kevin J. Rice. Licensed under the [MIT licence](https://github.com/ricemath/ricemath-outdoor-sound/blob/main/LICENSE-MIT).\n\n"
    "<!-- user-page -->"
)
BANNED = ("factory-progress", "dev-0", "PLAN.md", "mutants", "lint standard", "fixture",
          "route O", "route X", "not yet published", "names no overlap")
# Pages that must carry the user-page marker, so that the checks below cannot be skipped.
PREPARING = "<!-- package: in preparation -->"
REQUIRED_MARKED = ("cobol/README.md",)
ROOT = Path(__file__).resolve().parents[1]


def public_names(root: Path) -> set[str]:
    """Read root exports and the callable methods of exported types."""
    source = (root / "src/lib.rs").read_text(encoding="utf-8")
    names = set(re.findall(r"^pub (?:const )?fn (\w+)", source, re.MULTILINE))
    for module, members in re.findall(r"pub use (\w+)::\{([^}]+)\};", source):
        body = (root / "src" / f"{module}.rs").read_text(encoding="utf-8")
        functions = set(re.findall(r"^pub fn (\w+)", body, re.MULTILINE))
        names.update(functions.intersection(re.findall(r"\w+", members)))
    for module, item in re.findall(r"pub use (\w+)::(\w+);", source):
        body = (root / "src" / f"{module}.rs").read_text(encoding="utf-8")
        if re.search(rf"^pub fn {item}\b", body, re.MULTILINE):
            names.add(item)
        if f"pub trait {item}" in body:
            body = body.split("macro_rules!", 1)[0]
            names.update(re.findall(r"^    fn (\w+)", body, re.MULTILINE))
        names.update(re.findall(r"^    pub (?:const )?fn (\w+)", body, re.MULTILINE))
    # Generated forms follow their plain function's documentation and language bindings.
    generated = {
        name
        for path in (root / "src/generated").glob("*.rs")
        for name in re.findall(r"^pub fn (\w+)", path.read_text(encoding="utf-8"), re.MULTILINE)
    }
    return names - generated


def normalize(name: str, *, go: bool = False) -> str:
    """Match Rust, Go and camel-case spellings of a callable name."""
    name = name.rsplit(".", 1)[-1].rsplit("::", 1)[-1]
    name = name.replace("_", "").lower().removeprefix("rmoutdoorsound")
    return name.removeprefix("new") if go and name != "new" else name


def sections(text: str) -> list[tuple[str, str]]:
    """Read callable headings and their following text."""
    parts = re.split(r"^### +`?([\w:.]+)`?[^\n]*\n", text, flags=re.MULTILINE)
    return list(zip(parts[1::2], parts[2::2], strict=True))


def plain_words(body: str) -> str:
    """Read one nonempty paragraph after the plain-words label."""
    match = re.search(
        r"\*\*In plain words:\*\*[ \t]*(?:\n)?((?![ *#])[^\n]+(?:\n(?!\n|\*\*|#)[^\n]+)*)", body)
    return " ".join(match[1].split()) if match else ""


def check_page(path: str, text: str, reference: dict[str, str]) -> list[str]:
    """Return page-specific faults; unmarked pages wait for their own editing row."""
    if "<!-- user-page -->" not in text.splitlines():
        return []
    errors = []
    if LANGUAGES not in text.splitlines():
        errors.append("missing Languages line")
    if not text.rstrip().endswith(FOOTER):
        errors.append("missing or changed footer")
    guide = path.startswith("docs/guide/")
    special = guide or Path(path).name in {"functions.md", "under-construction.md", "examples.md"}
    if not special and "## Release notes" not in text.splitlines():
        errors.append("missing Release notes section")
    main = re.split(r"^## Technical notes\s*$", text, maxsplit=1, flags=re.MULTILINE)
    checked = main[0] if len(main) == 2 and not re.search(r"^## ", main[1], re.MULTILINE) else text
    errors.extend(f"banned text: {word}" for word in BANNED if word.lower() in checked.lower())
    # A page that says the package is in preparation has no function text to check yet.
    preparing = PREPARING in text.splitlines()
    own_text = {"under-construction.md", "examples.md"}
    if not guide and not preparing and Path(path).name not in own_text:
        errors.extend(check_functions(path, text, reference))
    return [f"{path}: {error}" for error in errors]


def check_functions(path: str, text: str, reference: dict[str, str]) -> list[str]:
    """Check function coverage and shared prose, including explicit omissions."""
    errors = []
    go = path.startswith("go/")
    found = {}
    for name, body in sections(text):
        key = normalize(name, go=go)
        if key in found:
            errors.append(f"duplicate function: {name}")
        found[key] = plain_words(body)
    omitted = {normalize(name, go=go) for line in text.splitlines()
               if line.startswith("Not in this language: ")
               for name in re.findall(r"[\w:]+", line.split(": ", 1)[1])}
    for name, paragraph in reference.items():
        key = normalize(name)
        if key not in found and key not in omitted:
            errors.append(f"missing function: {name}")
        elif key in found and (not paragraph or found[key] != paragraph):
            errors.append(f"missing or changed plain words: {name}")
    return errors


# A user page must not say that a package is absent from a registry: the text would be untrue
# once the package is published, and a registry keeps its page for ever. Use the install command.
ABSENT_REGISTRY = re.compile(
    r"\bnot (?:yet )?(?:on|in) (?:the )?(?:NuGet|Maven Central|npm|CPAN|PyPI|crates\.io)\b",
    re.IGNORECASE)
REPO_PREFIX = "https://github.com/ricemath/ricemath-outdoor-sound/blob/main/"
TEMPLATE_MARK = re.compile(r"@@[A-Z][A-Z0-9_]*@@")
LINK = re.compile(r"\[[^\]\n]*\]\(\s*<?([^)\s>]+)>?(?:\s+\"[^\"\n]*\")?\s*\)")
INLINE_CODE = re.compile(r"`[^`\n]*`")
FENCE = re.compile(r"\s*(```|~~~)")


def visible_lines(text: str) -> list[tuple[int, str]]:
    """Return numbered lines outside fenced code blocks, without inline code."""
    lines = []
    fenced = False
    for number, line in enumerate(text.splitlines(), 1):
        if FENCE.match(line):
            fenced = not fenced
        elif not fenced:
            lines.append((number, INLINE_CODE.sub("", line)))
    return lines


def own_path(path: str, target: str) -> str | None:
    """Return the repository path that a link names, or None for an outside link."""
    target = target.split("#", 1)[0].split("?", 1)[0]
    if not target:
        return None
    if target.startswith(REPO_PREFIX):
        return target[len(REPO_PREFIX):]
    if re.match(r"[a-z][a-z0-9+.-]*:", target) or target.startswith("/"):
        return None
    return posixpath.normpath(posixpath.join(Path(path).parent.as_posix(), target))


def link_faults(path: str, text: str, root: Path) -> list[str]:
    """Return template marks and links to own files that are not in the work tree."""
    faults = [f"{path}:{number}: template mark {mark}"
              for number, line in visible_lines(text)
              for mark in TEMPLATE_MARK.findall(line)]
    for number, line in visible_lines(text):
        for target in LINK.findall(line):
            own = own_path(path, target)
            if own is not None and (own.startswith("..") or not (root / own).exists()):
                faults.append(f"{path}:{number}: link to missing file {target}")
    return faults


def link_pages(root: Path) -> list[Path]:
    """Read the pages whose marks and own-file links the gate checks."""
    pages = [root / "README.md", *sorted((root / "docs").rglob("*.md"))]
    for pattern in ("*/README.md", "*/*/README.md"):
        pages += sorted(path for path in root.glob(pattern)
                        if path.parts[len(root.parts)] not in {"vendor", "target", ".git"})
    return pages


def link_errors(root: Path) -> list[str]:
    """Check template marks and own-file links on every page the gate reads."""
    errors = []
    for path in link_pages(root):
        if path.is_file():
            errors.extend(link_faults(path.relative_to(root).as_posix(),
                                      path.read_text(encoding="utf-8"), root))
    return errors


def check(root: Path) -> list[str]:
    """Check the canonical page and every marked page in the assigned locations."""
    canonical = root / "docs/pages/functions.md"
    text = canonical.read_text(encoding="utf-8")
    entries = sections(text)
    reference = {name: plain_words(body) for name, body in entries}
    errors = []
    for name in sorted(public_names(root)):
        matches = [body for heading, body in entries if heading == name]
        if len(matches) != 1:
            errors.append(f"docs/pages/functions.md: expected one function section: {name}")
        elif not plain_words(matches[0]):
            errors.append(f"docs/pages/functions.md: missing plain words: {name}")
        else:
            errors.extend(f"docs/pages/functions.md: {name}: missing {label}"
                          for label in ("Inputs", "Result", "It fails when", "Method")
                          if f"**{label}:**" not in matches[0])
    paths = {root / name for name in ("README.md", "python/README.md", "wasm/js/README.md",
                                     "go/README.md", "fortran/README.md", "java/README.md",
                                     "r/README.md", "kotlin/README.md", "php/README.md",
                                     "swift/README.md", "vb/README.md")}
    # The legacy XLL page has its own format; excel-xll/tests/docs.h checks
    # its function coverage and executable examples in the gate's C harness.
    paths.update(path for path in (root / "docs").glob("*.md")
                 if path.name != "excel-xll.md")
    paths.update((root / "docs/pages").glob("*.md"))
    paths.update((root / "docs/guide").glob("*.md"))
    for name in ("docs/guide/index.md", "docs/pages/functions.md", "README.md",
                 "python/README.md", "wasm/js/README.md", "java/README.md"):
        linked = (root / name).read_text(encoding="utf-8")
        if "numbers-with-an-uncertainty.md" not in linked:
            errors.append(f"{name}: missing link to the uncertainty guide")
    for name in REQUIRED_MARKED:
        required = root / name
        if not required.is_file() or "<!-- user-page -->" not in required.read_text(
                encoding="utf-8").splitlines():
            errors.append(f"{name}: page must carry the user-page marker")
        paths.add(required)
    for path in sorted(paths):
        if path.is_file():
            errors.extend(check_page(path.relative_to(root).as_posix(),
                                     path.read_text(encoding="utf-8"), reference))
    return errors + absent_errors(root, paths) + link_errors(root)


def absent_text(page: str, text: str) -> list[str]:
    """Name each line of a page that says a package is absent from a registry."""
    return [f"{page}:{text.count(chr(10), 0, match.start()) + 1}: "
            f"says the package is absent from a registry: {match[0]}"
            for match in ABSENT_REGISTRY.finditer(text)]


def absent_errors(root: Path, paths: set[Path]) -> list[str]:
    """Check the absent-from-registry sentence on every page of the check."""
    errors = []
    for path in sorted(paths):
        if path.is_file():
            errors.extend(absent_text(path.relative_to(root).as_posix(),
                                      path.read_text(encoding="utf-8")))
    return errors


def self_test() -> None:
    """Given marked pages, when a required part changes, then name its fault."""
    reference = {"sound_level": "Tells you how much sound reaches a listener."}
    page = ("# Sample\n" + LANGUAGES + "\n## Release notes\n"
            "### SoundLevel\n**In plain words:** " + reference["sound_level"] + "\n\n" + FOOTER)
    assert not check_page("sample.md", page, reference)
    cases = [
        (page.replace("### SoundLevel", "### Other"), "missing function"),
        (page.replace("reaches a listener", "reaches a house"), "plain words"),
        (page.replace(FOOTER, "<!-- user-page -->"), "footer"),
        (page.replace("# Sample", "# Sample fixture"), "banned text"),
        (page.replace(LANGUAGES, ""), "Languages"),
        (page.replace("## Release notes", "## Changes"), "Release notes"),
    ]
    for changed, fault in cases:
        errors = check_page("sample.md", changed, reference)
        assert any("sample.md:" in error and fault in error for error in errors), errors
    for spelling in ("sound_level", "SoundLevel", "soundLevel", "OUTDOORSOUND.SOUND_LEVEL"):
        assert not check_page("sample.md", page.replace("SoundLevel", spelling), reference)
    assert not check_page("go/README.md", page.replace("SoundLevel", "NewSoundLevel"), reference)
    missing = page.replace("### SoundLevel", "Not in this language: sound_level\n### Other")
    assert not check_page("sample.md", missing, reference)
    wrong = page.replace("### SoundLevel", "Not in this language: other_name\n### Other")
    assert any("missing function" in e for e in check_page("sample.md", wrong, reference))
    assert not check_page("sample.md", "unmarked page", reference)
    nofunctions = page.replace("### SoundLevel\n**In plain words:** " + reference["sound_level"],
                               "No function text.")
    for lang_page in ("kotlin", "php", "swift", "vb"):
        name = lang_page + "/README.md"
        assert any("missing function" in e for e in check_page(name, nofunctions, reference))
        preparing = nofunctions.replace("\n## Release", "\n" + PREPARING + "\n## Release")
        assert not check_page(name, preparing, reference)
    technical = page.replace("\n\n" + FOOTER, "\n## Technical notes\nfixture\n\n" + FOOTER)
    assert not check_page("sample.md", technical, reference)
    assert check_page("sample.md", technical.replace("fixture", "fixture\n## More"), reference)
    assert check_page("sample.md", page.replace("**In plain words:**", "**Inputs:**"), reference)
    duplicate = page.replace("### SoundLevel", "### sound_level\n### SoundLevel")
    assert check_page("sample.md", duplicate, reference)
    assert not link_faults("docs/sample.md", "[ok](c-api.md) and `f(x)[n](y)`\n"
                           "```\n[bad](no-such.md) @@NAME@@\n```\n"
                           f"[repo]({REPO_PREFIX}README.md)\n", ROOT)
    mark = link_faults("docs/sample.md", "Text @@NAME@@ here.\n", ROOT)
    assert any("template mark @@NAME@@" in error for error in mark), mark
    gone = link_faults("docs/sample.md", "See [it](no-such.md) and [x](" + REPO_PREFIX
                       + "no-such.md).\n", ROOT)
    assert len(gone) == 2, gone
    assert all("link to missing file" in error for error in gone), gone
    absent = absent_text("docs/nuget.md", "# Title\nThe package is not on NuGet yet\n")
    assert len(absent) == 1, absent
    assert absent[0].startswith("docs/nuget.md:2: "), absent
    assert not absent_text("docs/nuget.md", "Install: dotnet add package RiceMath.OutdoorSound\n")
    assert absent_text("docs/npm.md", "It is NOT YET ON npm.\n")
    assert {"attenuation_coefficient", "new", "ln_1p"} <= public_names(ROOT)
    assert not check(ROOT)
    print("page check: self-test passed")


def main() -> int:
    """Run the page check or its fast regression tests."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--self-test", action="store_true")
    if parser.parse_args().self_test:
        self_test()
        return 0
    try:
        errors = check(ROOT)
    except (OSError, ValueError) as error:
        errors = [f"page check: {error}"]
    for error in errors:
        print(error)
    if not errors:
        print("page check: passed")
    return int(bool(errors))


if __name__ == "__main__":
    raise SystemExit(main())
