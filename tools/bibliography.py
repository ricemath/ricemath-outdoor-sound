"""The bibliography register: --check tests it, --write makes the files that come from it.

Standard library only. Run `python3 -I tools/bibliography.py --check` (the gate does) or `--write`.
Form of the register: docs/bibliography/README.md.
"""

from __future__ import annotations

import pathlib
import re
import sys
import tomllib

ROOT = pathlib.Path(__file__).resolve().parent.parent
MODULES = [
    "absorption",
    "barrier",
    "batch/kernel",
    "budget",
    "ground",
    "reflection",
    "refraction",
    "spreading",
    "types",
    "uncertain",
]
READS = {"direct", "via", "none"}
ROLES = {"formula", "algorithm", "constants", "range", "see-also"}
METHOD_KINDS = ("definition", "derived", "published", "textbook", "algorithm", "constants")
KINDS = {"published", "textbook", "derived", "definition", "algorithm", "constants", "same-as"}
RANK = {"none": 0, "via": 1, "direct": 2}
WORDS = {"direct": "read directly", "via": "taken from a work that was read", "none": "not read"}
B, E = "<!-- bibliography:begin -->", "<!-- bibliography:end -->"


def public_items(root: pathlib.Path) -> dict[str, str]:
    """Return {name: source file} for the public functions; `Type::method` inside an impl."""
    found: dict[str, str] = {}
    for mod in MODULES:
        path = root / "src" / f"{mod}.rs"
        if not path.is_file():
            continue
        text = path.read_text(encoding="utf-8").split("macro_rules!")[0].split("mod tests {")[0]
        owner = None
        for line in text.splitlines():
            m = re.match(r"impl(?:<[^>]*>)?\s+(?:[\w:]+\s+for\s+)?(\w+)", line)
            if m and not line.startswith(" "):
                owner = None if " for " in line else m.group(1)
            elif line.startswith("}"):
                owner = None
            m = re.match(r"pub (?:const )?fn (\w+)", line)
            if m:
                found[m.group(1)] = mod
            m = re.match(r"    pub (?:const )?fn (\w+)", line)
            if m and owner:
                found[f"{owner}::{m.group(1)}"] = mod
    return found


def load(root: pathlib.Path) -> tuple[dict, dict]:
    """Load."""
    b = root / "docs" / "bibliography"
    return (
        tomllib.loads((b / "works.toml").read_text(encoding="utf-8")),
        tomllib.loads((b / "functions.toml").read_text(encoding="utf-8")),
    )


def table(path: pathlib.Path) -> dict[str, str]:
    """Table."""
    out: dict[str, str] = {}
    if path.is_file():
        for line in path.read_text(encoding="utf-8").splitlines():
            if line.strip() and not line.startswith("#"):
                name, _, why = line.partition("\t")
                out[name.strip()] = why.strip()
    return out


def slug(heading: str) -> str:
    """Slug."""
    return re.sub(r"[^\w\- ]", "", heading.strip().lower()).replace(" ", "-")


def has_heading(root: pathlib.Path, method: str) -> bool:
    """Has heading."""
    if not method.startswith("docs/methods/") or "#" not in method:
        return False
    file, _, anchor = method.partition("#")
    path = root / file
    if not path.is_file():
        return False
    text = path.read_text("utf-8")
    heads = [slug(m.group(1)) for m in re.finditer(r"^#+\s+(.*)$", text, re.MULTILINE)]
    return anchor in heads


def covering(name: str, funcs: dict) -> str | None:
    """Covering."""
    if name in funcs:
        return name
    if "::" in name and f"{name.split('::', maxsplit=1)[0]}::*" in funcs:
        return f"{name.split('::', maxsplit=1)[0]}::*"
    return None


def is_complete(name: str, funcs: dict, root: pathlib.Path, seen: tuple = ()) -> bool:
    """Is complete."""
    e = funcs.get(name)
    if e is None or name in seen:
        return False
    kind = e.get("kind")
    if kind == "same-as":
        return is_complete(e.get("of", ""), funcs, root, (*seen, name))
    if kind in ("definition", "derived"):
        return has_heading(root, e.get("method", ""))
    for r in e.get("refs", []):
        if (
            r.get("read") in ("direct", "via")
            and r.get("locator") not in (None, "", "missing")
            and r.get("role") != "see-also"
        ):
            return True
    return False


def check_gaps(gaps: dict, first: set, items: dict, funcs: dict) -> list[str]:
    """Check gaps."""
    errs: list[str] = []
    for g, why in gaps.items():
        if g not in first:
            errs.append(
                f"gap {g} is not in docs/bibliography/first-gaps.txt: the list only gets shorter"
            )
        if g not in items and g not in funcs:
            errs.append(f"gap {g} does not exist in src/")
        if not why:
            errs.append(f"gap {g} needs a reason after a tab")
    return errs


def check_item(name: str, ctx: dict) -> list[str]:
    """Check item."""
    funcs, gaps, withdrawn = ctx["funcs"], ctx["gaps"], ctx["withdrawn"]
    key = covering(name, funcs)
    if key is None:
        if name in gaps:
            return []
        msg = f"{name} has no entry in docs/bibliography/functions.toml: write one"
        return [msg + " or put the name and a reason in docs/missing-citations.txt"]
    if name in withdrawn:
        errs = []
        e = funcs[key]
        if e.get("kind") != "definition" or e.get("note") != "withdrawn" or e.get("refs"):
            errs.append(f'{name} is withdrawn: write kind "definition", note "withdrawn", no refs')
        if name in gaps:
            errs.append(f"{name} is withdrawn: remove it from docs/missing-citations.txt")
        return errs
    done = is_complete(key, funcs, ctx["root"])
    if done and name in gaps:
        return [f"{name} is complete: remove it from docs/missing-citations.txt"]
    if not done and name not in gaps:
        return [f"{name} is not complete: add it to docs/missing-citations.txt with a reason"]
    return []


def check_ref(key: str, r: dict, works: dict) -> list[str]:
    """Check ref."""
    errs = []
    w = r.get("work")
    if w not in works:
        errs.append(f"{key}: the ref names the work {w!r}, which is not in works.toml")
    if r.get("read") not in READS:
        errs.append(f"{key}: ref read must be direct, via or none")
    if r.get("role") not in ROLES:
        errs.append(f"{key}: ref role must be one of {sorted(ROLES)}")
    if r.get("read") == "via" and r.get("via") not in works:
        errs.append(f"{key}: a via ref needs `via` = the key of the work that was read")
    if r.get("read") in ("direct", "via") and r.get("locator") in (None, "", "missing"):
        errs.append(f"{key}: a {r.get('read')} ref needs a locator (page, equation, section)")
    return errs


def check_entry(key: str, e: dict, items: dict, ctx: dict) -> list[str]:
    """Check entry."""
    errs: list[str] = []
    funcs, root = ctx["funcs"], ctx["root"]
    base = key.split("::", maxsplit=1)[0]
    if key not in items and not (
        key.endswith("::*") and any(i.startswith(base + "::") for i in items)
    ):
        errs.append(f"{key} is in functions.toml but not in src/")
    if e.get("kind") not in KINDS:
        errs.append(f"{key}: kind must be one of {sorted(KINDS)}")
    if e.get("kind") == "same-as":
        if e.get("of") not in funcs:
            errs.append(f"{key}: same-as needs `of` = a function with an entry")
        return errs
    if key not in ctx["withdrawn"] and e.get("kind") in METHOD_KINDS:
        if "method" in e and not has_heading(root, e["method"]):
            errs.append(f"{key}: the heading {e['method']} is missing: write the section")
        if "method" not in e and key not in ctx["gaps"]:
            errs.append(f"{key}: write `method` = docs/methods/<module>.md#<heading>")
    for r in e.get("refs", []):
        errs.extend(check_ref(key, r, ctx["works"]))
    return errs


def check(root: pathlib.Path) -> list[str]:
    """Check."""
    works, funcs = load(root)
    items = public_items(root)
    ctx = {
        "root": root,
        "works": works,
        "funcs": funcs,
        "gaps": table(root / "docs" / "missing-citations.txt"),
        "withdrawn": set(table(root / "docs" / "withdrawn.txt")),
    }
    first = set(table(root / "docs" / "bibliography" / "first-gaps.txt"))
    errs = check_gaps(ctx["gaps"], first, items, funcs)
    for name in items:
        errs.extend(check_item(name, ctx))
    for key, e in funcs.items():
        errs.extend(check_entry(key, e, items, ctx))
    errs.extend(spec_errors(root, works, funcs))
    for path, text in generated(root, works, funcs).items():
        f = root / path
        if not f.is_file() or f.read_text("utf-8") != text:
            errs.append(f"{path} differs from what --write gives: run bibliography.py --write")
    return errs


def register_read(work: str, funcs: dict) -> str:
    """Register read."""
    best = "none"
    for e in funcs.values():
        for r in e.get("refs", []):
            if r.get("work") == work and RANK.get(r.get("read"), 0) > RANK[best]:
                best = r["read"]
    return best


def spec_errors(root: pathlib.Path, works: dict, funcs: dict) -> list[str]:
    """Spec errors."""
    errs = []
    for spec in sorted((root / "spec").glob("*.yaml")):
        blocks = re.split(r"^  - source:", spec.read_text("utf-8"), flags=re.MULTILINE)[1:]
        for b in blocks:
            w = re.search(r"^\s+work:\s*(\S+)", b, re.MULTILINE)
            r = re.search(r"^\s+read:\s*(\S+)", b, re.MULTILINE)
            if w and w.group(1) not in works:
                errs.append(f"{spec.name}: work {w.group(1)} is not in works.toml")
            elif w and r and RANK.get(r.group(1), 0) > RANK[register_read(w.group(1), funcs)]:
                errs.append(
                    f"{spec.name}: read {r.group(1)} of {w.group(1)} says more than the register"
                )
    return errs


def short(w: dict) -> str:
    """Short."""
    a = w.get("authors", ["?"])
    more = {1: "", 2: f" and {a[-1]}"}.get(len(a), " and others")
    return f"{a[0]}{more} {w.get('year', '')}"


def ref_text(funcs: dict, works: dict, key: str) -> list[str]:
    """Ref text."""
    e = funcs[key]
    if e.get("kind") == "same-as":
        return [f"Same method as `{e['of']}`."]
    if e.get("note") == "withdrawn":
        return ["Withdrawn: closed by the owner, see `docs/withdrawn.txt`. No source is named."]
    out = []
    for r in e.get("refs", []):
        w = works.get(r["work"], {})
        via = f" (through {r['via']})" if r.get("via") else ""
        head = re.sub(r"\b\w*[a-z][A-Z]\w*\b", r"`\g<0>`", f"{short(w)}, {w.get('title', '')}")
        out.append(
            f"{head}, {r['locator']}: {r['role']}, {WORDS[r['read']]}{via}."
        )
    if e.get("kind") in ("derived", "definition") and e.get("method"):
        what = "Definition" if e["kind"] == "definition" else "Derived in this repository"
        out.append(f"{what}: see `{e['method']}`.")
    elif e.get("method"):
        out.append(f"Method: `{e['method']}`.")
    return out


def generated(_root: pathlib.Path, works: dict, funcs: dict) -> dict[str, str]:
    """Build the generated files."""
    files: dict[str, str] = {}
    bib = []
    for k, w in sorted(works.items()):
        kind = {"paper": "article", "book": "book"}.get(w.get("kind"), "misc")
        f = [
            f"  author = {{{' and '.join(w['authors'])}}}",
            f"  title = {{{w['title']}}}",
            f"  year = {{{w['year']}}}",
        ]
        for field, bk in (
            ("container", "journal"),
            ("volume", "volume"),
            ("pages", "pages"),
            ("publisher", "publisher"),
            ("doi", "doi"),
            ("url", "url"),
        ):
            if field in w:
                f.append(f"  {bk} = {{{w[field]}}}")
        bib.append(f"@{kind}{{{k},\n" + ",\n".join(f) + "\n}\n")
    files["docs/bibliography/works.bib"] = "\n".join(bib)
    page = [
        "# Bibliography",
        "",
        ("Each work of the register, the functions that use it and whether the"
        " authors read it. A work that was not read stays in the list so that the gap is visible."),
        "",
    ]
    for k, w in sorted(works.items()):
        page += [f"## {short(w)}", "", f"{w['title']} ({w.get('kind', '')}). Key `{k}`."]
        if "doi" in w:
            page.append(f"DOI {w['doi']}.")
        if "url" in w:
            page.append(f"<{w['url']}>")
        page.extend((f"Data checked: {w.get('checked', 'no')}.", ""))
        for fk, e in sorted(funcs.items()):
            for r in e.get("refs", []):
                if r.get("work") == k:
                    page.append(f"- `{fk}`: {r['role']}, {r['locator']}, {WORDS[r['read']]}.")
        page.append("")
    files["docs/pages/bibliography.md"] = "\n".join(page)
    return files


def counts(root: pathlib.Path, funcs: dict) -> tuple[int, int, int]:
    """Count live, complete and gap functions."""
    items = public_items(root)
    gaps = table(root / "docs" / "missing-citations.txt")
    withdrawn = set(table(root / "docs" / "withdrawn.txt"))
    live = [n for n in items if n not in withdrawn and covering(n, funcs)]
    return len(live), len([n for n in live if n not in gaps]), len(gaps)


def strip_blocks(lines: list[str]) -> list[str]:
    """Strip blocks."""
    out: list[str] = []
    i = 0
    while i < len(lines):
        if lines[i].strip() == f"/// {B}":
            while lines[i].strip() != f"/// {E}":
                i += 1
            if out and out[-1] == "/// # References":
                out.pop()
            i += 1
            continue
        out.append(lines[i])
        i += 1
    return out


def write_rust(root: pathlib.Path, works: dict, funcs: dict) -> None:
    """Write rust."""
    items = public_items(root)
    for mod in MODULES:
        path = root / "src" / f"{mod}.rs"
        if not path.exists():
            continue
        out: list[str] = []
        for line in strip_blocks(path.read_text("utf-8").split("\n")):
            m = re.match(r"pub fn (\w+)", line)
            if m and m.group(1) in funcs and items.get(m.group(1)) == mod:
                j = len(out)
                while j > 0 and out[j - 1].lstrip().startswith("#["):
                    j -= 1
                block = (
                    ["/// # References", f"/// {B}"]
                    + [f"/// - {t}" for t in ref_text(funcs, works, m.group(1))]
                    + [f"/// {E}"]
                )
                out[j:j] = block
            out.append(line)
        path.write_text("\n".join(out), encoding="utf-8")


def write_page(root: pathlib.Path, works: dict, funcs: dict) -> None:
    """Write page."""
    page = root / "docs" / "pages" / "functions.md"
    if not page.is_file():
        return
    lines = page.read_text("utf-8").split("\n")
    out: list[str] = []
    i = 0
    while i < len(lines):
        line = lines[i]
        if line.startswith("**Sources:**") and line.endswith(B):
            i += 1
            if i < len(lines) and lines[i] == "" and out and out[-1] == "":
                i += 1
            continue
        out.append(line)
        m = re.match(r"### (\w+)$", line)
        if m and m.group(1) in funcs:
            src = " ".join(ref_text(funcs, works, m.group(1)))
            out += ["", f"**Sources:** {src} {B}"]
        i += 1
    page.write_text("\n".join(out), encoding="utf-8")


def write_readme(root: pathlib.Path, funcs: dict) -> None:
    """Write readme."""
    total, done, gaps = counts(root, funcs)
    readme = root / "README.md"
    text = readme.read_text("utf-8")
    line = (
        f"{B} Sources: {done} of {total} public functions show a complete source and method;"
        f" {gaps} are in the gap list. See [the bibliography](docs/pages/bibliography.md). {E}"
    )
    if B in text:
        text = re.sub(re.escape(B) + r".*?" + re.escape(E), lambda _: line, text, flags=re.DOTALL)
    else:
        at = text.rfind("\n---\n**[justanyone")
        at = at if at >= 0 else len(text.rstrip("\n"))
        text = text[:at].rstrip("\n") + "\n\n" + line + "\n" + text[at:]
    readme.write_text(text, encoding="utf-8")


def write(root: pathlib.Path) -> None:
    """Write."""
    works, funcs = load(root)
    for path, text in generated(root, works, funcs).items():
        (root / path).write_text(text, encoding="utf-8")
    write_rust(root, works, funcs)
    write_page(root, works, funcs)
    write_readme(root, funcs)


def main(argv: list[str]) -> int:
    """Run the command line."""
    root = ROOT
    args = [a for a in argv if not a.startswith("--root=")]
    for a in argv:
        if a.startswith("--root="):
            root = pathlib.Path(a[7:])
    if args == ["--write"]:
        write(root)
        return 0
    if args == ["--check"]:
        errs = check(root)
        for e in errs:
            print(f"bibliography: {e}", file=sys.stderr)
        if not errs:
            print("bibliography: ok")
        return 1 if errs else 0
    print("usage: bibliography.py --check | --write [--root=DIR]", file=sys.stderr)
    return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
