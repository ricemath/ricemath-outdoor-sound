"""Generate the PHP FFI declarations, the wrapper class and the function table of the page.

The generator reads the two C headers of the library, `docs/pages/functions.md` and
`php/not-in-this-package.tsv`. It writes `php/src/declarations.h`, `php/src/OutdoorSound.php`
and the part of `php/README.md` between the two marker comments. With `--check` it writes
nothing and exits with 1 when a file differs.
"""

from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from check_pages import plain_words

ROOT = Path(__file__).resolve().parents[1]
HEADERS = (
    "capi/include/ricemath_outdoorsound.h",
    "capi/include/ricemath_outdoor_sound_uncertain.h",
)
BEGIN = "<!-- generated: functions begin -->"
END = "<!-- generated: functions end -->"
GENERATED = "DO NOT EDIT: made by tools/gen_php.py from the C headers."
TOKEN = re.compile(
    r"(?P<comment>/\*.*?\*/)|(?P<pp>^#[^\n]*)"
    r"|(?P<typedef>typedef struct \{[^}]*\} \w+;)"
    r"|(?P<func>[^;{}#/]+?\brm_\w+\([^;]*\);)",
    re.DOTALL | re.MULTILINE,
)
DETAIL = "rm_outdoorsound_error_detail *"


@dataclass(frozen=True)
class Func:
    """One C function of the headers."""

    name: str
    ret: str
    params: tuple[tuple[str, str], ...]
    comment: str


@dataclass(frozen=True)
class Shape:
    """The PHP form of one C function: its base name, its form and its precision."""

    base: str
    form: str
    single: bool


@dataclass
class Method:
    """The pieces of one PHP wrapper method."""

    name: str
    ret: str
    params: list[str]
    setup: list[str]
    args: list[str]
    result: str


def camel(name: str) -> str:
    """Return the lower camel case spelling of a snake case name."""
    head, *tail = name.split("_")
    return head + "".join(part[:1].upper() + part[1:] for part in tail)


def parse_params(text: str) -> tuple[tuple[str, str], ...]:
    """Split a C parameter list into pairs of type and name."""
    if text.strip() in {"", "void"}:
        return ()
    pairs = []
    for item in text.split(","):
        match = re.match(r"^(.*?)(\w+)$", item.strip())
        if match is None:
            message = f"cannot read the parameter: {item}"
            raise ValueError(message)
        pairs.append((" ".join(match[1].split()), match[2]))
    return tuple(pairs)


def parse(text: str) -> tuple[list[str], list[Func]]:
    """Read the type definitions and the functions of a header text."""
    types: dict[str, str] = {}
    funcs: list[Func] = []
    comment = ""
    for found in TOKEN.finditer(text):
        kind = found.lastgroup
        body = found[0]
        if kind == "comment":
            comment = " ".join(body[2:-2].split())
        elif kind == "typedef":
            types.setdefault(body.rsplit(" ", 1)[1].rstrip(";"), " ".join(body.split()))
        elif kind == "func":
            match = re.match(r"^(.*?)\b(rm_\w+)\((.*)\);$", " ".join(body.split()))
            if match is not None:
                funcs.append(Func(match[2], match[1].strip(), parse_params(match[3]), comment))
    return list(types.values()), funcs


def declarations(types: list[str], funcs: list[Func]) -> str:
    """Return the text of the C declarations for `FFI::cdef`."""
    lines = [f"/* {GENERATED} */", *types]
    for func in funcs:
        params = ", ".join(f"{ctype} {name}" for ctype, name in func.params) or "void"
        lines.append(f"{func.ret} {func.name}({params});")
    return "\n".join(lines) + "\n"


def classify(func: Func) -> Shape | None:
    """Return the shape of a function that the generator can wrap, or None."""
    name = func.name
    single = False
    form = "plain"
    if name.startswith("rm_outdoor_sound_") and name.endswith("_u"):
        base, form = name.removeprefix("rm_outdoor_sound_")[:-2], "measured"
    elif name.startswith("rm_outdoorsound_") and name.endswith(("_propagate", "_propagate_f32")):
        base, form = name.removeprefix("rm_outdoorsound_"), "propagate"
        base = base.removesuffix("_f32").removesuffix("_propagate")
        single = name.endswith("_f32")
        return Shape(base, form, single)
    elif name.startswith("rm_outdoorsound_"):
        base = name.removeprefix("rm_outdoorsound_")
    else:
        return None
    if base.endswith("_f32"):
        base, single = base[:-4], True
    return Shape(base, form, single)


def php_name(shape: Shape) -> str:
    """Return the PHP method name of a shape."""
    if shape.form == "info":
        return INFO[shape.base][0]
    suffix = {"plain": "", "measured": "Measured", "propagate": "Propagate"}[shape.form]
    return camel(shape.base) + suffix + ("F32" if shape.single else "")


def plain_in(
    ctype: str, ct: str, following: tuple[str, str] | None,
) -> tuple[str, str, bool] | None:
    """Return the PHP type, the C array length code and a flag for a plain input."""
    if ctype == ct:
        return "float", "", False
    if ctype == f"const {ct} *":
        counted = following is not None and following[0] == "size_t"
        return "array", "" if counted else "2", counted
    return None


def plain_inputs(ins: tuple[tuple[str, str], ...], ct: str, method: Method) -> bool:
    """Add the inputs of a plain function to a method; return False for an unknown input."""
    skip = False
    for index, (ctype, cname) in enumerate(ins):
        if skip:
            skip = False
            continue
        following = ins[index + 1] if index + 1 < len(ins) else None
        kind = plain_in(ctype, ct, following)
        if kind is None:
            return False
        var = camel(cname)
        method.params.append(f"{kind[0]} ${var}")
        if kind[0] == "float":
            method.args.append(f"${var}")
            continue
        count = f", {kind[1]}" if kind[1] else ""
        method.setup.append(f"${var}C = Native::array($ffi, '{ct}', ${var}{count});")
        method.args.append(f"${var}C")
        if kind[2]:
            method.args.append(f"count(${var})")
            skip = True
    return True


def plain_out(ctype: str, ct: str, method: Method) -> bool:
    """Set the output of a plain method; return False for an unknown output type."""
    if ctype == f"{ct} *":
        method.setup.append(f"$out = $ffi->new('{ct}');")
        method.ret, method.result = "float", "$out->cdata"
    elif ctype in {"rm_outdoorsound_complex *", "rm_outdoorsound_complex_f32 *"}:
        method.setup.append(f"$out = $ffi->new('{ctype[:-2]}');")
        method.ret, method.result = "Complex", "new Complex($out->re, $out->im)"
    else:
        return False
    method.args.append("FFI::addr($out)")
    return True


def measured_in(ctype: str, cname: str, method: Method) -> bool:
    """Add one measured input to a method; return False for an unknown input."""
    var = camel(cname)
    pointer = ctype.startswith("const ") and ctype.endswith(" *")
    ctype = ctype.removeprefix("const ").removesuffix(" *")
    if ctype in {"rm_outdoorsound_measured", "rm_outdoorsound_measured_f32"}:
        php, arg = "Measured", f"${var}C"
    elif ctype in {"rm_outdoorsound_measured_complex", "rm_outdoorsound_measured_complex_f32"}:
        php, arg = "MeasuredComplex", f"FFI::addr(${var}C)"
    else:
        return False
    if php == "Measured" and pointer:
        return False
    method.params.append(f"{php} ${var}")
    method.setup.append(f"${var}C = ${var}->toNative($ffi, '{ctype}');")
    method.args.append(arg)
    return True


def measured_out(ctype: str, method: Method) -> bool:
    """Set the output of a measured method; return False for an unknown output type."""
    base = ctype.removesuffix(" *")
    if base in {"rm_outdoorsound_uncertain", "rm_outdoorsound_uncertain_f32"}:
        method.ret, method.result = "UncertainResult", "UncertainResult::fromNative($out)"
    elif base in {"rm_outdoorsound_uncertain_complex", "rm_outdoorsound_uncertain_complex_f32"}:
        method.ret = "ComplexUncertainResult"
        method.result = "ComplexUncertainResult::fromNative($out)"
    else:
        return False
    method.setup.append(f"$out = $ffi->new('{base}');")
    method.args.append("FFI::addr($out)")
    return True


def simple_method(func: Func, shape: Shape) -> Method | None:
    """Build a plain or measured method, or return None when the shape is unknown."""
    ct = "float" if shape.single else "double"
    ins, out, detail = func.params[:-2], func.params[-2], func.params[-1]
    if len(func.params) < 2 or detail != (DETAIL, "detail") or out[1] != "out":
        return None
    method = Method(php_name(shape), "", [], [], [], "")
    if shape.form == "plain":
        ok = plain_inputs(ins, ct, method) and plain_out(out[0], ct, method)
    else:
        ok = all(measured_in(t, n, method) for t, n in ins) and measured_out(out[0], method)
    return method if ok else None


def propagate_method(func: Func, shape: Shape) -> Method | None:
    """Build a propagate method, or return None when the shape is unknown."""
    sizes = re.search(r"(\d+) inputs?, (\d+) outputs?", func.comment)
    ct = "float" if shape.single else "double"
    unc = "rm_outdoorsound_uncertain" + ("_f32" if shape.single else "")
    want = [f"const {ct} *"] * 3 + [f"{unc} *", f"{ct} *", DETAIL]
    if sizes is None or [t for t, _ in func.params] != want:
        return None
    n, m = int(sizes[1]), int(sizes[2])
    method = Method(php_name(shape), "UncertainResult" if m == 1 else "ComplexUncertainResult",
                    ["array $values", "array $stdDevs", "?array $correlation = null"], [], [], "")
    method.setup = [
        f"Native::checkLength('values', $values, {n});",
        f"Native::checkLength('stdDevs', $stdDevs, {n});",
        f"Native::checkLength('correlation', $correlation, {n * n});",
        f"$valuesC = Native::array($ffi, '{ct}', $values);",
        f"$stdDevsC = Native::array($ffi, '{ct}', $stdDevs);",
        f"$correlationC = $correlation === null ? null : Native::array($ffi, '{ct}', $correlation);"
        .replace(" ? null : ", "\n            ? null\n            : "),
        f"$out = $ffi->new('{unc}[{m}]');",
        f"$gradient = $ffi->new('{ct}[{m * n}]');",
    ]
    method.args = ["$valuesC", "$stdDevsC", "$correlationC", "$out", "$gradient"]
    rows = [f"UncertainResult::fromNative($out[{i}], Native::list($gradient, {i * n}, {n}))"
            for i in range(m)]
    method.result = rows[0] if m == 1 else f"new ComplexUncertainResult({', '.join(rows)})"
    method.setup[2] = (
        "if ($correlation !== null) {\n"
        f"            Native::checkLength('correlation', $correlation, {n * n});\n        }}"
    )
    return method


INFO = {
    "rm_outdoorsound_error_kind": (
        "errorKind", "ErrorKind", "int $code",
        "return ErrorKind::fromCode($ffi->rm_outdoorsound_error_kind($code));"),
    "rm_outdoorsound_error_kind_name": (
        "errorKindName", "string", "int $code",
        "return Native::text($ffi->rm_outdoorsound_error_kind_name($code));"),
    "rm_outdoorsound_version": (
        "version", "string", "",
        "return Native::text($ffi->rm_outdoorsound_version());"),
    "rm_outdoor_sound_note_text": (
        "noteText", "string", "int $note",
        "return Native::text($ffi->rm_outdoor_sound_note_text($note));"),
}


def render(func: Func, method: Method) -> str:
    """Return the PHP text of one wrapper method."""
    lines = [f"    /** Call `{func.name}`. */",
             f"    public static function {method.name}({', '.join(method.params)}): {method.ret}",
             "    {", "        $ffi = Native::ffi();"]
    lines += [f"        {text}" for text in method.setup]
    args = ", ".join([*method.args, "FFI::addr($detail)"])
    lines += ["        $detail = $ffi->new('rm_outdoorsound_error_detail');",
              f"        $code = $ffi->{func.name}({args});",
              "        if ($code !== 0) {",
              "            throw OutdoorSoundException::fromDetail($code, $detail);",
              "        }",
              f"        return {method.result};", "    }"]
    return "\n".join(lines)


def render_info(func: Func) -> str:
    """Return the PHP text of a method with no error detail."""
    name, ret, params, body = INFO[func.name]
    return (f"    /** Call `{func.name}`. */\n"
            f"    public static function {name}({params}): {ret}\n    {{\n"
            f"        $ffi = Native::ffi();\n        {body}\n    }}")


def build_methods(funcs: list[Func]) -> tuple[list[tuple[Func, Shape, str]], list[Func]]:
    """Return the wrapped functions with their PHP text and the functions left out."""
    done: list[tuple[Func, Shape, str]] = []
    left: list[Func] = []
    names = {f.name for f in funcs}
    for func in funcs:
        # The forms of this language come with its own task.
        if func.name.endswith(("_ratio", "_i64")) and func.name.rsplit("_", 1)[0] in names:
            left.append(func)
            continue
        shape = classify(func)
        method = None
        if func.name in INFO:
            done.append((func, Shape(func.name, "info", single=False), render_info(func)))
            continue
        if shape is not None:
            build = propagate_method if shape.form == "propagate" else simple_method
            method = build(func, shape)
        if method is None or shape is None:
            left.append(func)
        else:
            done.append((func, shape, render(func, method)))
    return done, left


def wrapper_source(done: list[tuple[Func, Shape, str]]) -> str:
    """Return the text of the generated wrapper class."""
    head = ["<?php", f"// {GENERATED}", "declare(strict_types=1);", "",
            "namespace RiceMath\\OutdoorSound;", "", "use FFI;", "",
            "/** Static calls of the C library. */", "final class OutdoorSound", "{",
            "    private function __construct()", "    {", "    }", ""]
    return "\n".join(head) + "\n" + "\n\n".join(text for _, _, text in done) + "\n}\n"


def read_exclusions(root: Path) -> dict[str, str]:
    """Read the functions that this package does not wrap, with their reasons."""
    path = root / "php/not-in-this-package.tsv"
    result = {}
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.strip() and not line.startswith("#"):
            name, _, reason = line.partition("\t")
            result[name] = reason.strip()
    return result


def read_reference(root: Path) -> dict[str, dict[str, str]]:
    """Read the function sections of `docs/pages/functions.md`."""
    text = (root / "docs/pages/functions.md").read_text(encoding="utf-8")
    parts = re.split(r"^### +`?(\w+)`?[^\n]*\n", text, flags=re.MULTILINE)
    entries = {}
    for name, body in zip(parts[1::2], parts[2::2], strict=True):
        inputs = re.findall(r"^- `(\w+)` \(([^)]*)\)", body, re.MULTILINE)
        result = re.search(r"\*\*Result:\*\*[ \t]*([^\n]+)", body)
        entries[name] = {
            "words": plain_words(body),
            "inputs": ", ".join(f"`{camel(n)}` ({u})" for n, u in inputs).replace("|", "/"),
            "result": result[1].replace("|", "/") if result else "",
        }
    return entries


def table_rows(done: list[tuple[Func, Shape, str]], left: list[Func],
               root: Path) -> tuple[list[str], list[str]]:
    """Return the table lines of the page and the base names that the table lists."""
    reference = read_reference(root)
    reasons = read_exclusions(root)
    groups: dict[str, list[tuple[Func, str]]] = {}
    for func, shape, _ in done:
        groups.setdefault(shape.base, []).append((func, php_name(shape)))
    for func in left:
        groups.setdefault(func.name, []).append((func, ""))
    rows = ["| Calls | Inputs | Result |", "| --- | --- | --- |"]
    for base, members in groups.items():
        info = reference.get(base, {})
        calls = ", ".join(f"`{name}`" for _, name in members if name)
        first = members[0][0]
        inputs = info.get("inputs") or ", ".join(f"`{camel(n)}`" for _, n in first.params[:-2])
        result = info.get("result") or first.comment
        if not calls:
            calls = f"`{first.name}`"
            result = "Not in this package: " + reasons.get(first.name, "no reason is written")
        rows.append(f"| {calls} | {inputs or 'none'} | {result} |")
    return rows, list(groups)


def page_region(done: list[tuple[Func, Shape, str]], left: list[Func], root: Path) -> str:
    """Return the generated part of the page: the table and the function sections."""
    rows, bases = table_rows(done, left, root)
    reference = read_reference(root)
    wrapped = {shape.base for _, shape, _ in done}
    lines = [*rows, ""]
    omitted = [name for name in reference if name not in wrapped]
    for name, info in reference.items():
        if name in wrapped and name in bases:
            lines += [f"### {camel(name)}", "", f"**In plain words:** {info['words']}", ""]
    if omitted:
        lines.append("Not in this language: " + " ".join(omitted))
    return "\n".join(lines).rstrip() + "\n"


def with_region(page: str, region: str) -> str:
    """Return the page text with the generated part replaced."""
    start, stop = page.index(BEGIN) + len(BEGIN), page.index(END)
    return page[:start] + "\n" + region + page[stop:]


def outputs(root: Path) -> dict[Path, str]:
    """Return the text of every file that the generator owns."""
    types: list[str] = []
    funcs: list[Func] = []
    for header in HEADERS:
        found_types, found = parse((root / header).read_text(encoding="utf-8"))
        types += [t for t in found_types if t not in types]
        funcs += found
    done, left = build_methods(funcs)
    page_path = root / "php/README.md"
    page = page_path.read_text(encoding="utf-8")
    result = {
        root / "php/src/declarations.h": declarations(types, funcs),
        root / "php/src/OutdoorSound.php": wrapper_source(done),
    }
    if BEGIN in page and END in page:
        result[page_path] = with_region(page, page_region(done, left, root))
    return result


def main() -> int:
    """Write the generated files, or check them with `--check`."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    check = parser.parse_args().check
    stale = []
    for path, text in outputs(ROOT).items():
        if not path.is_file() or path.read_text(encoding="utf-8") != text:
            stale.append(path.relative_to(ROOT).as_posix())
            if not check:
                path.write_text(text, encoding="utf-8")
    if check and stale:
        sys.stderr.write("out of date, run python3 tools/gen_php.py: " + ", ".join(stale) + "\n")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
