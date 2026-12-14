"""Generate the C99 declarations from the fixed Rust C boundary syntax."""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HEADER = Path("capi/include/ricemath_outdoorsound.h")
TYPES = {"i32": "int32_t", "u32": "uint32_t", "u64": "uint64_t", "i64": "int64_t",
         "usize": "size_t", "f64": "double", "f32": "float", "c_char": "char"}


def required(pattern: str, text: str, item: str) -> re.Match[str]:
    """Require the complete fixed syntax for an item."""
    match = re.fullmatch(pattern, text, re.DOTALL)
    if match is None:
        message = f"cannot read {item}: {text}"
        raise ValueError(message)
    return match


def c_name(name: str) -> str:
    """Convert a Rust mirror name to its C typedef name."""
    return re.sub(r"(?<!^)([A-Z])", r"_\1", name).lower()


def c_type(rust: str, mirrors: dict[str, bool], scalar: str = "f64") -> str:
    """Translate only supported Rust ABI types, rejecting all others."""
    rust = rust.strip()
    for prefix, qualifier in (("*mut ", ""), ("*const ", "const ")):
        if rust.startswith(prefix):
            return qualifier + c_type(rust[len(prefix):], mirrors, scalar) + " *"
    if rust in {"$t", "T"}:
        return TYPES[scalar]
    if rust in TYPES:
        return TYPES[rust]
    match = re.fullmatch(r"(\w+)(?:<([^>]+)>)?", rust)
    if match and match[1] in mirrors:
        generic = mirrors[match[1]]
        if generic == bool(match[2]):
            suffix = ""
            if generic:
                argument = scalar if match[2] in {"$t", "T"} else match[2]
                if argument not in {"f64", "f32"}:
                    message = f"unknown type {rust}"
                    raise ValueError(message)
                suffix = "_f32" if argument == "f32" else ""
            return c_name(match[1]) + suffix
    message = f"unknown type {rust}"
    raise ValueError(message)


def declaration(rust: str, name: str, mirrors: dict[str, bool], scalar: str = "f64") -> str:
    """Translate a named scalar, pointer, or fixed array."""
    array = re.fullmatch(r"\[(\w+); (\d+)\]", rust)
    if array:
        return f"{c_type(array[1], mirrors, scalar)} {name}[{array[2]}]"
    return f"{c_type(rust, mirrors, scalar)} {name}"


def structs(source: str) -> tuple[list[str], dict[str, bool]]:
    """Read every repr(C) struct, preserving field order."""
    blocks = re.findall(r"^#\[repr\(C\)\](.*?)(?=^})}", source, re.MULTILINE | re.DOTALL)
    if len(blocks) != len(re.findall(r"^#\[repr\(C\)\]", source, re.MULTILINE)):
        message = "cannot read repr(C) struct"
        raise ValueError(message)
    parsed = [required(r"\s*(?:#\[[^\n]+\]\s*)*pub struct (\w+)(<T>)? \{(.*)",
                       block, "repr(C) struct") for block in blocks]
    mirrors = {match[1]: bool(match[2]) for match in parsed}
    lines = []
    names = set()
    for match in parsed:
        for scalar in (["f64", "f32"] if match[2] else ["f64"]):
            name = c_name(match[1]) + ("_f32" if scalar == "f32" else "")
            if name in names:
                message = f"duplicate name {name}"
                raise ValueError(message)
            names.add(name)
            fields = []
            body = re.sub(r"(?m)^\s*///[^\n]*", "", match[3]).strip()
            for field in filter(str.strip, body.splitlines()):
                found = required(r"\s*pub (\w+): (.+),", field, match[1])
                fields.append(declaration(found[2], found[1], mirrors, scalar) + ";")
            if not fields:
                message = f"empty struct {match[1]}"
                raise ValueError(message)
            lines.append(f"typedef struct {{ {' '.join(fields)} }} {name};")
    return lines, mirrors


def export_params(text: str, name: str, arms: dict[str, str], mirrors: dict[str, bool],
                  scalar: str) -> list[str]:
    """Resolve every parameter kind using the ABI macro arms."""
    params = []
    for param in text.split(", "):
        part = required(r"(\w+): (\w+)", param, name)
        if part[2] not in arms:
            message = f"{name}: unknown kind {part[2]}"
            raise ValueError(message)
        params.append(declaration(arms[part[2]].strip(), part[1], mirrors, scalar))
    return params


def fixed_functions(source: str, mirrors: dict[str, bool]) -> list[tuple[str, str, list[str], str]]:
    """Read the signatures and documentation of fixed C utilities."""
    fixed = re.findall(r'(?m)^/// ([^\n]+)\n(?:#\[[^\n]+\]\n)*'
                       r'pub (?:unsafe )?extern "C" fn (rm_outdoorsound_\w+)([^\n]*)', source)
    if len(fixed) != len(re.findall(r'^pub (?:unsafe )?extern "C" fn ', source, re.MULTILINE)):
        message = "cannot read fixed C function"
        raise ValueError(message)
    entries = []
    for doc, name, tail in fixed:
        match = required(r"\(([^)]*)\) -> ([^{]+) \{", tail, name)
        params = []
        if match[1]:
            for param in match[1].split(", "):
                part = required(r"(\w+): (.+)", param, name)
                params.append(declaration(part[2], part[1], mirrors))
        entries.append((name, c_type(match[2].strip(), mirrors), params, doc))
    return entries


def functions(source: str, mirrors: dict[str, bool]) -> list[str]:
    """Read ABI type arms, export invocations, and fixed C functions."""
    arms = dict(re.findall(r"\(\$t:ty, (\w+)\) => \{ ([^}]+) };", source))
    for rust in arms.values():
        c_type(rust.strip(), mirrors)
    lines = []
    names = set()

    def emit(name: str, result: str, params: list[str], doc: str) -> None:
        if name in names:
            message = f"duplicate name {name}"
            raise ValueError(message)
        names.add(name)
        if "*/" in doc:
            message = f"invalid comment for {name}"
            raise ValueError(message)
        lines.extend((f"/* {doc} */", f"{result} {name}({', '.join(params) or 'void'});"))

    for line in source.splitlines():
        if line.startswith("export!("):
            match = required(r'export!\("([^"\n]+)", (\w+), (\w+), \(([^)]*)\), .+\);',
                             line, "export")
            for name, scalar in ((match[2], "f64"), (match[3], "f32")):
                params = export_params(match[4], name, arms, mirrors, scalar)
                params.append("rm_outdoorsound_error_detail * detail")
                emit(name, "int32_t", params, match[1])
    for name, result, params, doc in fixed_functions(source, mirrors):
        emit(name, result, params, doc)
    return lines


def generate(source: str) -> str:
    """Produce a deterministic header from all boundary declarations."""
    source = source.split("#[cfg(test)]", 1)[0]
    records, mirrors = structs(source)
    constants = []
    names = set()
    for line in source.splitlines():
        if line.startswith("pub const RM_OUTDOORSOUND_"):
            match = required(r"pub const (RM_OUTDOORSOUND_\w+): (\w+) = (\d+);", line,
                             "constant")
            c_type(match[2], mirrors)
            if match[1] in names:
                message = f"duplicate name {match[1]}"
                raise ValueError(message)
            names.add(match[1])
            constants.append(f"#define {match[1]} {match[3]}")
    return "\n".join([
        "/* Generated by python3 -I tools/gen_capi.py. Do not edit by hand. */",
        "#ifndef RICEMATH_OUTDOORSOUND_H", "#define RICEMATH_OUTDOORSOUND_H",
        "#include <stddef.h>", "#include <stdint.h>", "#ifdef __cplusplus", 'extern "C" {',
        "#endif", "/* Return code: low byte is the kind; upper bits encode the 1-based",
        " * C parameter position when known (code = kind + 256 * position).",
        " * Kinds: OK, INVALID_INPUT, NO_VALUE, NULL_POINTER, PANIC, UNKNOWN_ERROR.",
        " * Optional detail receives the full code, numeric presence bits, field and reason.",
        " * Success clears all detail fields. Outputs are written only on success.",
        " * Error texts cross only through detail; kind names and version are static text.",
        " * Pointers must be aligned and valid; outputs and detail must not overlap.",
        " * Slices must be non-null even when empty; points address two floats. */",
        *constants, *records, *functions(source, mirrors),
        "#ifdef __cplusplus", "}", "#endif", "#endif", "",
    ])


def main() -> int:
    """Write the header, or check it without writing anything."""
    if sys.argv[1:] not in ([], ["--check"]):
        print("usage: python3 -I tools/gen_capi.py [--check]", file=sys.stderr)
        return 2
    try:
        header = generate((ROOT / "capi/src/lib.rs").read_text(encoding="utf-8"))
        path = ROOT / HEADER
        if sys.argv[1:]:
            if not path.is_file() or path.read_text(encoding="utf-8") != header:
                print(f"not current: {HEADER}", file=sys.stderr)
                return 1
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(header, encoding="utf-8")
    except (OSError, ValueError) as error:
        print(f"C header: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
