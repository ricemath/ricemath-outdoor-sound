#!/usr/bin/env python3
"""Write the Kotlin wrapper files and the function table of the Kotlin page.

The wrappers come from the public static methods of the Java class OutdoorSound.
Use no option to write the files. Use --check to fail on a difference.
"""
import argparse
import re
import sys
from pathlib import Path
from typing import NamedTuple

ROOT = Path(__file__).resolve().parents[1]
JAVA = ROOT / "java/src/main/java/com/ricemath/outdoorsound/OutdoorSound.java"
KOTLIN_DIR = ROOT / "kotlin/src/main/kotlin/com/ricemath/outdoorsound/kotlin"
PAGE = ROOT / "kotlin/README.md"
FUNCTIONS = ROOT / "docs/pages/functions.md"
WITHDRAWN = ROOT / "docs/withdrawn.txt"
BEGIN = "<!-- functions:begin -->"
END = "<!-- functions:end -->"
WITHDRAWN_LINK = (
    "https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md"
)
HEADER = (
    "// DO NOT EDIT. Written by tools/gen_kotlin.py from the Java sources.\n"
    "// Run: python3 tools/gen_kotlin.py\n"
    "\n"
)
TYPES = {
    "double": "Double",
    "float": "Float",
    "int": "Int",
    "String": "String",
    "double[]": "DoubleArray",
    "float[]": "FloatArray",
    "Measured": "Measured",
    "Measured[]": "Array<Measured>",
    "Complex": "Complex",
    "ComplexF32": "ComplexF32",
    "UncertainResult": "UncertainResult",
    "ComplexUncertainResult": "ComplexUncertainResult",
    "OutdoorSoundException.Kind": "ErrorKind",
}
ALIASES = (
    ("Measured", "com.ricemath.outdoorsound.Measured", "A measured input: a value and its standard deviation."),
    ("UncertainResult", "com.ricemath.outdoorsound.UncertainResult",
     "One output with its value, standard deviation, note and gradient."),
    ("ComplexUncertainResult", "com.ricemath.outdoorsound.ComplexUncertainResult",
     "A complex output: the parts re and im, each an UncertainResult."),
    ("OutdoorSoundException", "com.ricemath.outdoorsound.OutdoorSoundException",
     "The error of a rejected calculation."),
    ("ErrorKind", "com.ricemath.outdoorsound.OutdoorSoundException.Kind", "The kind of an error."),
    ("Complex", "com.ricemath.outdoorsound.OutdoorSound.Complex", "A double precision complex result."),
    ("ComplexF32", "com.ricemath.outdoorsound.OutdoorSound.ComplexF32",
     "A single precision complex result."),
)
OWN_ROWS = {"errorKind": "code", "errorKindName": "code", "version": ""}


class Param(NamedTuple):
    """One parameter of a Java method."""

    jtype: str
    name: str


class Method(NamedTuple):
    """One public static Java method with its comment."""

    name: str
    ret: str
    params: tuple[Param, ...]
    doc: str


def snake(name: str) -> str:
    """Return the snake case spelling of a camel case name."""
    return re.sub(r"(?<!^)(?=[A-Z])", "_", name).lower()


def camel(name: str) -> str:
    """Return the camel case spelling of a snake case name."""
    head, *tail = name.split("_")
    return head + "".join(part.capitalize() for part in tail)


def parse_java(text: str) -> list[Method]:
    """Read the public static methods and their comments."""
    pattern = re.compile(
        r"/\*\*((?:(?!\*/).)*)\*/\s*(?://[^\n]*\n\s*)*(?:@SuppressWarnings\([^)]*\)\s*)?"
        r"public static ([\w.\[\]]+) (\w+)\(([^)]*)\)\s*\{",
        re.DOTALL,
    )
    methods = []
    for doc, ret, name, args in pattern.findall(text):
        params = []
        for part in filter(None, (p.strip() for p in args.split(","))):
            jtype, pname = part.rsplit(" ", 1)
            params.append(Param(jtype, pname))
        methods.append(Method(name, ret, tuple(params), doc))
    return methods


def withdrawn_bases() -> set[str]:
    """Return the names of the withdrawn functions, without any suffix."""
    names = set()
    for line in WITHDRAWN.read_text(encoding="utf-8").splitlines():
        if line.strip():
            names.add(line.split("\t", 1)[0].removesuffix("_propagate").removesuffix("_u"))
    return names


def base_name(method: Method) -> str:
    """Return the name of the plain function that a method belongs to."""
    return method.name.removesuffix("Propagate")


def kdoc(method: Method, indent: str = "") -> list[str]:
    """Return the KDoc lines of a method."""
    lines = []
    for raw in method.doc.strip().splitlines():
        line = raw.strip().removeprefix("*").strip()
        line = re.sub(r"\{@code ([^}]*)\}", r"`\1`", line)
        line = re.sub(r"\{@link #?([^}]*?)(?:\(\))?\}", r"\1", line)
        lines.append(line)
    lines = [*lines, "", f"C function: `{c_name(method)}`"]
    return [f"{indent}/**"] + [f"{indent} * {line}".rstrip() for line in lines] + [f"{indent} */"]


def c_name(method: Method) -> str:
    """Return the C function that a method calls."""
    special = {"errorKind": "rm_outdoorsound_error_kind",
               "errorKindName": "rm_outdoorsound_error_kind_name",
               "version": "rm_outdoorsound_version"}
    if method.name in special:
        return special[method.name]
    types = {p.jtype for p in method.params}
    single = bool(types & {"float", "float[]"})
    suffix = "_f32" if single else ""
    if method.name.endswith("Propagate"):
        return f"rm_outdoorsound_{snake(base_name(method))}_propagate{suffix}"
    if "Measured" in types or "Measured[]" in types:
        return f"rm_outdoorsound_{snake(method.name)}_propagate"
    return f"rm_outdoorsound_{snake(method.name)}{suffix}"


def kotlin_function(method: Method) -> list[str]:
    """Return the Kotlin lines of one wrapper."""
    params = []
    for param in method.params:
        ktype = TYPES[param.jtype]
        if method.name.endswith("Propagate") and param.name == "correlation":
            params.append(f"    {param.name}: {ktype}? = null,")
        else:
            params.append(f"    {param.name}: {ktype},")
    args = ", ".join(p.name for p in method.params)
    ret = TYPES[method.ret]
    out = kdoc(method)
    if params:
        out.append(f"fun {method.name}(")
        out.extend(params)
        out.append(f"): {ret} = Java.{method.name}({args})")
    else:
        out.append(f"fun {method.name}(): {ret} = Java.{method.name}()")
    return [*out, ""]


def selected(methods: list[Method]) -> list[Method]:
    """Return the methods that the Kotlin package wraps."""
    gone = {camel(name) for name in withdrawn_bases()}
    return [m for m in methods if base_name(m) not in gone]


def functions_file(methods: list[Method]) -> str:
    """Return the text of the wrapper file."""
    lines = [HEADER.rstrip("\n"), "package com.ricemath.outdoorsound.kotlin", "",
             "import com.ricemath.outdoorsound.OutdoorSound as Java", ""]
    for method in selected(methods):
        lines.extend(kotlin_function(method))
    return "\n".join(lines).rstrip("\n") + "\n"


def types_file() -> str:
    """Return the text of the file with the type names."""
    lines = [HEADER.rstrip("\n"), "package com.ricemath.outdoorsound.kotlin", ""]
    for name, target, text in ALIASES:
        lines.extend([f"/** {text} */", f"typealias {name} = {target}", ""])
    return "\n".join(lines).rstrip("\n") + "\n"


def plain_words(body: str) -> str:
    """Return the plain words paragraph of a function section."""
    match = re.search(
        r"\*\*In plain words:\*\*[ \t]*(?:\n)?((?![ *#])[^\n]+(?:\n(?!\n|\*\*|#)[^\n]+)*)", body)
    return " ".join(match[1].split()) if match else ""


def reference() -> dict[str, tuple[str, str, str]]:
    """Return plain words, inputs and result of each function of the canonical page."""
    text = FUNCTIONS.read_text(encoding="utf-8")
    parts = re.split(r"^### +`?([\w:.]+)`?[^\n]*\n", text, flags=re.MULTILINE)
    found = {}
    for name, body in zip(parts[1::2], parts[2::2], strict=True):
        inputs = re.findall(r"^- `(\w+)` \(([^)]*)\)", body, flags=re.MULTILINE)
        shown = ", ".join(f"`{n}` ({u})" for n, u in inputs) or "none"
        result = re.search(r"\*\*Result:\*\*\s*([^\n]+)", body)
        found[name] = (plain_words(body), shown, result[1] if result else "")
    return found


def table_rows(methods: list[Method], ref: dict[str, tuple[str, str, str]]) -> list[str]:
    """Return one table line for each wrapped function."""
    rows = []
    done = set()
    for method in selected(methods):
        base = base_name(method)
        if base in done:
            continue
        done.add(base)
        forms = {m.name: m for m in selected(methods) if base_name(m) == base}
        kinds = ["Double"]
        if any(p.jtype.startswith("float") for m in forms.values() for p in m.params):
            kinds.append("Float")
        if any("Measured" in p.jtype for m in forms.values() for p in m.params):
            kinds.append("Measured")
        if f"{base}Propagate" in forms:
            kinds.append("Propagate")
        _, shown, result = ref.get(snake(base), ("", "", ""))
        if base in OWN_ROWS:
            shown = f"`{OWN_ROWS[base]}`" if OWN_ROWS[base] else "none"
            result = {"errorKind": "The error kind.", "errorKindName": "The kind name.",
                      "version": "The version text of the C library."}[base]
            kinds = ["Plain"]
        rows.append(f"| `{base}` | {', '.join(kinds)} | {shown} | {result.replace('|', '/')} |")
    return rows


def sections(methods: list[Method], ref: dict[str, tuple[str, str, str]]) -> list[str]:
    """Return the function sections and the line of omitted names."""
    wrapped = {snake(base_name(m)) for m in selected(methods)}
    gone = withdrawn_bases()
    lines = []
    omitted = []
    for name, (words, _, _) in ref.items():
        if name in wrapped:
            lines.extend([f"### {camel(name)}", "", f"**In plain words:** {words}", ""])
        elif name in gone:
            lines.extend([f"### {camel(name)}", "",
                          f"Withdrawn: see [WITHDRAWN.md]({WITHDRAWN_LINK}).", "",
                          f"**In plain words:** {words}", ""])
        else:
            omitted.append(name)
    return [*lines, "Not in this language: " + ", ".join(omitted), ""]


def page_block(methods: list[Method]) -> str:
    """Return the generated text between the two markers of the page."""
    ref = reference()
    head = ["", "| Function | Forms | Inputs | Result |", "| --- | --- | --- | --- |"]
    return "\n".join([*head, *table_rows(methods, ref), "", *sections(methods, ref)])


def new_page(methods: list[Method]) -> str:
    """Return the page with the generated block in place."""
    text = PAGE.read_text(encoding="utf-8")
    start = text.find(BEGIN)
    stop = text.find(END)
    if start < 0 or stop < start:
        message = f"the page has no pair of markers {BEGIN} and {END}"
        raise SystemExit(message)
    return text[: start + len(BEGIN)] + "\n" + page_block(methods) + "\n" + text[stop:]


def outputs() -> dict[Path, str]:
    """Return each generated file and its text."""
    methods = parse_java(JAVA.read_text(encoding="utf-8"))
    if not methods:
        message = "no public static method found in the Java source"
        raise SystemExit(message)
    return {
        KOTLIN_DIR / "Functions.kt": functions_file(methods),
        KOTLIN_DIR / "Types.kt": types_file(),
        PAGE: new_page(methods),
    }


def main() -> int:
    """Write the files, or with --check compare them."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="fail on a difference")
    options = parser.parse_args()
    bad = 0
    for path, text in outputs().items():
        current = path.read_text(encoding="utf-8") if path.is_file() else None
        if options.check:
            if current != text:
                sys.stderr.write(f"gen_kotlin: {path.relative_to(ROOT)} is not up to date\n")
                bad = 1
        elif current != text:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
    return bad


if __name__ == "__main__":
    sys.exit(main())
