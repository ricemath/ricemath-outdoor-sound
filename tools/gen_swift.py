"""Write the Swift wrapper of the C library and the function table of its page.

Run without arguments to write the files. Run with --check to find a difference.
The tool uses the Python standard library only.
"""

import argparse
import re
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
HEADERS = (
    "capi/include/ricemath_outdoorsound.h",
    "capi/include/ricemath_outdoor_sound_uncertain.h",
)
LIB_DIR = "swift/Sources/RiceMathOutdoorSound"
TEST_DIR = "swift/tests/RiceMathOutdoorSoundTests"
PAGE = "swift/README.md"
BEGIN = "<!-- functions:begin -->"
END = "<!-- functions:end -->"
BANNER = "// DO NOT EDIT: written by tools/gen_swift.py from the C headers.\n"
CUSTOM = {
    "rm_outdoorsound_error_kind",
    "rm_outdoorsound_error_kind_name",
    "rm_outdoorsound_version",
    "rm_outdoor_sound_note_text",
}
REAL = {"double": "Double", "float": "Float"}
STRUCTS = {
    "rm_outdoorsound_complex": "Complex",
    "rm_outdoorsound_complex_f32": "ComplexF32",
    "rm_outdoorsound_measured": "Measured",
    "rm_outdoorsound_measured_f32": "MeasuredF32",
    "rm_outdoorsound_measured_complex": "MeasuredComplex",
    "rm_outdoorsound_measured_complex_f32": "MeasuredComplexF32",
    "rm_outdoorsound_uncertain": "Uncertain",
    "rm_outdoorsound_uncertain_f32": "UncertainF32",
    "rm_outdoorsound_uncertain_complex": "UncertainComplex",
    "rm_outdoorsound_uncertain_complex_f32": "UncertainComplexF32",
}
WORDS = (
    r"\*\*In plain words:\*\*[ \t]*\n?((?![ *#])[^\n]+(?:\n(?!\n|\*\*|#)[^\n]+)*)"
)
WITHDRAWN_LINK = "https://github.com/ricemath/ricemath-outdoor-sound/blob/main/docs/WITHDRAWN.md"


class GenError(Exception):
    """Report a header that the generator cannot map."""


@dataclass(frozen=True)
class Param:
    """Hold one parameter of a C function."""

    base: str
    pointer: bool
    name: str


@dataclass(frozen=True)
class CFunc:
    """Hold one C function of the headers."""

    name: str
    params: tuple[Param, ...]
    doc: str

    @property
    def kind(self) -> str:
        """Return plain, measured or propagate."""
        if "_propagate" in self.name:
            return "propagate"
        if re.search(r"_u$", self.name):
            return "measured"
        return "plain"

    @property
    def single(self) -> bool:
        """Return true for the float form."""
        return "_f32" in self.name

    @property
    def group(self) -> str:
        """Return the snake case name shared by the forms."""
        text = re.sub(r"^rm_outdoor_?sound_", "", self.name)
        return re.sub(r"(_propagate)?(_f32)?(_u)?$", "", text)


@dataclass(frozen=True)
class Reference:
    """Hold the page text of one function."""

    plain: str
    inputs: str
    result: str
    withdrawn: bool


@dataclass(frozen=True)
class Shape:
    """Hold the sizes of a propagate call."""

    inputs: int
    outputs: int


def camel(name: str, *, upper: bool = False) -> str:
    """Return the camel case form of a snake case name."""
    words = name.split("_")
    head = words[0].capitalize() if upper else words[0]
    return head + "".join(word.capitalize() for word in words[1:])


def parse_param(text: str) -> Param:
    """Read one C parameter."""
    match = re.fullmatch(r"(?:const\s+)?(\w+)\s*(\*)?\s*(\w+)", " ".join(text.split()))
    if match is None:
        message = f"cannot read the C parameter: {text}"
        raise GenError(message)
    return Param(match[1], match[2] is not None, match[3])


def parse_headers(root: Path) -> tuple[list[CFunc], dict[str, Shape]]:
    """Read the functions of both headers and the sizes of the propagate calls."""
    text = "\n".join((root / name).read_text(encoding="utf-8") for name in HEADERS)
    shapes = {
        match[1]: Shape(int(match[2]), int(match[3]))
        for match in re.finditer(r"through `(\w+)`: (\d+) inputs, (\d+) outputs?", text)
    }
    pattern = re.compile(
        r"(?:/\*([^*]*(?:\*(?!/)[^*]*)*)\*/\s*)?"
        r"(?:int32_t|const char \*)\s*(rm_outdoor_?sound_\w+)\(([^)]*)\);",
    )
    funcs = []
    for match in pattern.finditer(text):
        raw = match[3].strip()
        params = () if raw == "void" else tuple(parse_param(p) for p in raw.split(","))
        funcs.append(CFunc(match[2], params, " ".join((match[1] or "").split())))
    if not funcs:
        message = "no function found in the headers"
        raise GenError(message)
    return funcs, shapes


def swift_type(param: Param) -> str:
    """Return the Swift type of an input parameter."""
    if param.base in REAL and not param.pointer:
        return REAL[param.base]
    if param.base in REAL:
        return "[" + REAL[param.base] + "]"
    if param.base in STRUCTS:
        return STRUCTS[param.base]
    message = f"no Swift type for {param.base} {param.name}"
    raise GenError(message)


def split_params(func: CFunc) -> tuple[list[Param], Param]:
    """Return the input parameters and the output parameter."""
    inputs = [p for p in func.params if p.name not in {"out", "detail"}]
    outs = [p for p in func.params if p.name == "out"]
    if len(outs) != 1:
        message = f"{func.name}: expected one out parameter"
        raise GenError(message)
    return inputs, outs[0]


def real_name(func: CFunc) -> str:
    """Return the Swift scalar type of a function."""
    return "Float" if func.single else "Double"


def suffix(func: CFunc) -> str:
    """Return the type suffix of a function."""
    return "F32" if func.single else ""


def input_lines(func: CFunc) -> tuple[list[str], list[str], list[str]]:
    """Return the Swift parameters, the check lines and the C arguments."""
    inputs, _ = split_params(func)
    swift, checks, args = [], [], []
    for index, param in enumerate(inputs):
        name = camel(param.name)
        if param.base == "size_t":
            continue
        swift.append(f"{name}: {swift_type(param)}")
        nxt = inputs[index + 1] if index + 1 < len(inputs) else None
        if param.base in STRUCTS and param.pointer:
            args.append(f"[{name}.c]")
        elif param.base in STRUCTS:
            args.append(f"{name}.c")
        elif param.pointer and nxt is not None and nxt.base == "size_t":
            args.extend([name, f"{name}.count"])
        elif param.pointer:
            checks.append(f'        try requireCount({name}, 2, "{param.name}")')
            args.append(name)
        else:
            args.append(name)
    return swift, checks, args


def out_decl(func: CFunc) -> tuple[str, str]:
    """Return the Swift declaration of the output and its result expression."""
    _, out = split_params(func)
    if out.base in REAL:
        return f"var out: {REAL[out.base]} = 0", "out"
    if out.base in STRUCTS:
        return f"var out = {out.base}()", f"{STRUCTS[out.base]}(out)"
    message = f"{func.name}: no output type {out.base}"
    raise GenError(message)


def disfavour(func: CFunc) -> list[str]:
    """Return the attribute that makes Double win for integer literals."""
    return ["    @_disfavoredOverload"] if func.single and func.kind != "measured" else []


def emit_call(func: CFunc, shapes: dict[str, Shape]) -> str:
    """Return the Swift method of one C function."""
    if func.kind == "propagate":
        return emit_propagate(func, shapes)
    swift, checks, args = input_lines(func)
    decl, result = out_decl(func)
    inputs, out = split_params(func)
    ret = swift_type(out) if out.base not in STRUCTS else STRUCTS[out.base]
    if out.base in REAL:
        ret = REAL[out.base]
    name = camel(func.group)
    lines = [f"    /// {func.doc}"] if func.doc and func.kind == "plain" else []
    if func.kind == "measured":
        lines = [f"    /// Measured form of `{func.group}`: standard deviation and note."]
    lines.extend(disfavour(func))
    lines.append(f"    public static func {name}({', '.join(swift)}) throws -> {ret} {{")
    lines.extend(checks)
    lines.extend(
        [
            f"        {decl}",
            "        var detail = rm_outdoorsound_error_detail()",
            f"        let code = {func.name}({', '.join([*args, '&out', '&detail'])})",
            "        try check(code, detail)",
            f"        return {result}",
            "    }",
            "",
        ],
    )
    if not inputs:
        message = f"{func.name}: no inputs"
        raise GenError(message)
    return "\n".join(lines)


def emit_propagate(func: CFunc, shapes: dict[str, Shape]) -> str:
    """Return the Swift method of one propagate call."""
    shape = shapes.get(func.group)
    if shape is None:
        message = f"{func.name}: no size comment in the header"
        raise GenError(message)
    real, tag = real_name(func), suffix(func)
    n_in, n_out = shape.inputs, shape.outputs
    lines = [
        f"    /// Propagate standard deviations through `{func.group}`: {n_in} inputs.",
        *disfavour(func),
        f"    public static func {camel(func.group)}Propagate(values: [{real}],",
        f"        stdDevs: [{real}], correlation: [{real}]? = nil) throws -> Propagated{tag} {{",
        f'        try requireCount(values, {n_in}, "values")',
        f'        try requireCount(stdDevs, {n_in}, "std_devs")',
        "        if let matrix = correlation {",
        f'            try requireCount(matrix, {n_in * n_in}, "correlation")',
        "        }",
        (
            f"        var out = [rm_outdoorsound_uncertain{'_f32' if tag else ''}]("
            f"repeating: .init(), count: {n_out})"
        ),
        f"        var gradient = [{real}](repeating: 0, count: {n_out * n_in})",
        "        var detail = rm_outdoorsound_error_detail()",
        f"        let code = {func.name}(values, stdDevs, correlation, &out, &gradient, &detail)",
        "        try check(code, detail)",
        f"        return Propagated{tag}(values: out.map(Uncertain{tag}.init), gradient: gradient)",
        "    }",
        "",
    ]
    return "\n".join(lines)


STRUCT_TEMPLATE = """
public struct Complex@S@: Sendable, Equatable {
    public var re: @R@
    public var im: @R@
    public init(re: @R@, im: @R@) { self.re = re; self.im = im }
    init(_ c: rm_outdoorsound_complex@F@) { re = c.re; im = c.im }
}

/// A value with its standard deviation.
public struct Measured@S@: Sendable, Equatable {
    public var value: @R@
    public var stdDev: @R@
    public init(value: @R@, stdDev: @R@ = 0) { self.value = value; self.stdDev = stdDev }
    var c: rm_outdoorsound_measured@F@ { .init(value: value, std_dev: stdDev) }
}

/// A complex input, or a point (x, y), of measured parts.
public struct MeasuredComplex@S@: Sendable, Equatable {
    public var re: Measured@S@
    public var im: Measured@S@
    public init(re: Measured@S@, im: Measured@S@) { self.re = re; self.im = im }
    var c: rm_outdoorsound_measured_complex@F@ { .init(re: re.c, im: im.c) }
}

/// A result with its standard deviation and note.
public struct Uncertain@S@: Sendable, Equatable {
    public let value: @R@
    public let stdDev: @R@
    /// The note code: zero, near limit or unavailable. Read it with `noteText`.
    public let note: UInt32
    init(_ c: rm_outdoorsound_uncertain@F@) { value = c.value; stdDev = c.std_dev; note = c.note }
    /// The text of the note.
    public var noteText: String { OutdoorSound.noteText(note) }
    /// True when the note is not zero.
    public var hasNote: Bool { note != 0 }
}

public struct UncertainComplex@S@: Sendable, Equatable {
    public let re: Uncertain@S@
    public let im: Uncertain@S@
    init(_ c: rm_outdoorsound_uncertain_complex@F@) { re = .init(c.re); im = .init(c.im) }
}

/// The result of a propagate call: the outputs and the gradient (output, input; row-major).
public struct Propagated@S@: Sendable, Equatable {
    public let values: [Uncertain@S@]
    public let gradient: [@R@]
}
"""

SUPPORT_HEAD = """import CRiceMathOutdoorSound

/// The kind of an error of the C library.
public enum OutdoorSoundErrorKind: Int32, Sendable, CaseIterable {
    case invalidInput = 1
    case noValue = 2
    case nullPointer = 3
    case panic = 4
    case unknownError = 5
    case badStdDev = 6
    case badCorrelation = 7
    case unavailable = 8
}

/// An error that the C library reported.
public struct OutdoorSoundError: Error, Sendable, CustomStringConvertible {
    public let kind: OutdoorSoundErrorKind
    public let code: Int32
    /// The one-based C position of the input, or zero when unknown.
    public let parameterPosition: Int
    public let field: String
    public let reason: String
    /// The numeric detail that the core sets; nil when absent.
    public let expected: UInt64?
    public let found: UInt64?
    public let index: UInt64?
    public let expectedValue: Double?
    public let foundValue: Double?

    public var description: String { "\\(kind): \\(field): \\(reason)" }

    init(kind: OutdoorSoundErrorKind, field: String, reason: String) {
        self.kind = kind
        code = kind.rawValue
        parameterPosition = 0
        self.field = field
        self.reason = reason
        expected = nil
        found = nil
        index = nil
        expectedValue = nil
        foundValue = nil
    }

    init(code: Int32, detail: rm_outdoorsound_error_detail) {
        self.code = code
        kind = OutdoorSoundErrorKind(rawValue: code & 0xff) ?? .unknownError
        parameterPosition = Int(code >> 8)
        field = readText(detail.field)
        reason = readText(detail.reason)
        expected = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_EXPECTED) != 0 ? detail.expected : nil
        found = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_FOUND) != 0 ? detail.found : nil
        index = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_INDEX) != 0 ? detail.index : nil
        expectedValue = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_EXPECTED_VALUE) != 0
            ? detail.expected_value : nil
        foundValue = detail.set & UInt32(RM_OUTDOORSOUND_DETAIL_FOUND_VALUE) != 0
            ? detail.found_value : nil
    }
}

func readText<T>(_ chars: T) -> String {
    withUnsafeBytes(of: chars) { raw in String(decoding: raw.prefix { $0 != 0 }, as: UTF8.self) }
}

func check(_ code: Int32, _ detail: rm_outdoorsound_error_detail) throws {
    if code != 0 { throw OutdoorSoundError(code: code, detail: detail) }
}

func requireCount<T>(_ values: [T], _ count: Int, _ name: String) throws {
    if values.count != count {
        throw OutdoorSoundError(
            kind: .invalidInput, field: name,
            reason: "expected \\(count) values, found \\(values.count)")
    }
}

/// The calculations. Each one throws `OutdoorSoundError` when the C library refuses the input.
public enum OutdoorSound {
    /// The kind of a C return code; nil for success, `unknownError` for an unknown number.
    public static func errorKind(_ code: Int32) -> OutdoorSoundErrorKind? {
        let kind = rm_outdoorsound_error_kind(code)
        return kind == 0 ? nil : OutdoorSoundErrorKind(rawValue: kind) ?? .unknownError
    }

    /// The static name of the kind of a C return code.
    public static func errorKindName(_ code: Int32) -> String {
        String(cString: rm_outdoorsound_error_kind_name(code))
    }

    /// The version of the core library.
    public static func version() -> String {
        String(cString: rm_outdoorsound_version())
    }

    /// The text of a note code of an uncertain result.
    public static func noteText(_ note: UInt32) -> String {
        String(cString: rm_outdoor_sound_note_text(note))
    }
}

/// A complex number.
"""


def fill(template: str, *, single: bool = False) -> str:
    """Fill the precision marks of a template."""
    return (
        template.replace("@S@", "F32" if single else "")
        .replace("@F@", "_f32" if single else "")
        .replace("@R@", "Float" if single else "Double")
    )


def emit_support() -> str:
    """Return the support file."""
    return (
        BANNER
        + SUPPORT_HEAD
        + fill(STRUCT_TEMPLATE)
        + fill(STRUCT_TEMPLATE, single=True)
    )


def emit_extension(title: str, bodies: list[str]) -> str:
    """Return a file that extends OutdoorSound."""
    head = BANNER + f"// {title}\nimport CRiceMathOutdoorSound\n\nextension OutdoorSound {{\n"
    return head + "\n".join(bodies) + "}\n"


def replay_unpack(func: CFunc) -> tuple[list[str], list[str]]:
    """Return the statements and the Swift arguments that read the flat replay values."""
    inputs, _ = split_params(func)
    real = real_name(func)
    lines, args = [], []
    offset = 0
    lengths = [p for p in inputs if p.base == "size_t"]
    slices = len(lengths)
    taken = 0
    for param in inputs:
        if param.base == "size_t":
            continue
        name = camel(param.name)
        if param.pointer and param.base in REAL and any(
            q.name == param.name + "_len" for q in lengths
        ):
            if slices == 1:
                rng = f"{offset}..<v.count"
            elif taken == 0:
                rng = "0..<v.count / 2"
            else:
                rng = "v.count / 2..<v.count"
            taken += 1
            lines.append(f"    let {name} = v[{rng}].map {{ {real}($0) }}")
            args.append(f"{name}: {name}")
        elif param.pointer:
            lines.append(f"    let {name} = [{real}(v[{offset}]), {real}(v[{offset + 1}])]")
            args.append(f"{name}: {name}")
            offset += 2
        else:
            args.append(f"{name}: {real}(v[{offset}])")
            offset += 1
    return lines, args


def replay_entry(func: CFunc) -> str:
    """Return the dictionary entry that calls one plain function."""
    lines, args = replay_unpack(func)
    _, out = split_params(func)
    call = f"try OutdoorSound.{camel(func.group)}({', '.join(args)})"
    if out.base in STRUCTS:
        tail = [f"    let z = {call}", "    return [Double(z.re), Double(z.im)]"]
    else:
        tail = [f"    return [Double({call})]"]
    body = [f'    "{func.group}": {{ (v: [Double]) throws -> [Double] in', *lines, *tail]
    return "\n".join(body[:1] + ["    " + x for x in body[1:]]) + "\n    },"


def emit_replay(plain: list[CFunc]) -> str:
    """Return the test file that maps fixture names to calls."""
    parts = [
        BANNER + "// Maps the function names of the replay data to Swift calls.\n",
        "import RiceMathOutdoorSound\n",
    ]
    for single, label in ((False, "Double"), (True, "Float")):
        name = "replayTableF32" if single else "replayTable"
        parts.extend(
            (
                f"/// Calls with {label} arguments; each returns re and im.",
                f"let {name}: [String: @Sendable ([Double]) throws -> [Double]] = [",
            )
        )
        parts.extend(replay_entry(f) for f in plain if f.single == single)
        parts.append("]\n")
    return "\n".join(parts)


def load_reference(root: Path) -> dict[str, Reference]:
    """Read the page text of each function of docs/pages/functions.md."""
    text = (root / "docs/pages/functions.md").read_text(encoding="utf-8")
    parts = re.split(r"^### +`?([\w:.]+)`?[^\n]*\n", text, flags=re.MULTILINE)
    found = {}
    for name, body in zip(parts[1::2], parts[2::2], strict=True):
        words = re.search(WORDS, body)
        result = re.search(r"\*\*Result:\*\*\s*([^\n]+)", body)
        inputs = re.findall(r"^- `(\w+)`(?: \(([^)]*)\))?", body, flags=re.MULTILINE)
        shown = ", ".join(f"{camel(n)} ({u})" if u else camel(n) for n, u in inputs)
        first = result[1].split(". ")[0].rstrip(".") if result else ""
        found[name] = Reference(
            " ".join(words[1].split()) if words else "",
            shown,
            first,
            "Withdrawn: see" in body,
        )
    return found


def forms(group: str, funcs: list[CFunc]) -> str:
    """Return the list of forms of one function."""
    kinds = {(f.kind, f.single) for f in funcs if f.group == group}
    names = [
        ("Double", ("plain", False)),
        ("Float", ("plain", True)),
        ("Measured", ("measured", False)),
        ("Propagate", ("propagate", False)),
    ]
    return ", ".join(label for label, key in names if key in kinds)


def emit_page(root: Path, funcs: list[CFunc]) -> str:
    """Return the function table and the function sections of the page."""
    reference = load_reference(root)
    groups = list(dict.fromkeys(f.group for f in funcs if f.name not in CUSTOM))
    rows = ["| Function | Inputs | Result | Forms |", "| --- | --- | --- | --- |"]
    sections = []
    for group in groups:
        ref = reference.get(group)
        plain = next((f for f in funcs if f.group == group and f.kind == "plain"), None)
        names = ref.inputs if ref else ""
        if not names and plain is not None:
            names = ", ".join(camel(p.name) for p in split_params(plain)[0] if p.base != "size_t")
        result = ref.result if ref else ""
        note = " (withdrawn)" if ref and ref.withdrawn else ""
        rows.append(f"| `{camel(group)}`{note} | {names} | {result} | {forms(group, funcs)} |")
        if ref and ref.plain:
            sections.append(f"### {camel(group)}\n")
            if ref.withdrawn:
                sections.append(f"Withdrawn: see [WITHDRAWN.md]({WITHDRAWN_LINK}).\n")
            sections.append(f"**In plain words:** {ref.plain}\n")
    return "\n".join([BEGIN, "", *rows, "", *sections, END])


def splice(page: str, block: str) -> str:
    """Put the block between the markers of the page."""
    start, stop = page.find(BEGIN), page.find(END)
    if start < 0 or stop < start:
        message = f"{PAGE}: the markers {BEGIN} and {END} are missing"
        raise GenError(message)
    return page[:start] + block + page[stop + len(END):]


def build(root: Path) -> dict[str, str]:
    """Return every generated file, by path."""
    funcs, shapes = parse_headers(root)
    missing = CUSTOM - {f.name for f in funcs}
    if missing:
        message = f"the header lost: {sorted(missing)}"
        raise GenError(message)
    # The forms of this language come with its own task; keep other unknown types visible.
    names = {f.name for f in funcs}
    generic = [f for f in funcs if f.name not in CUSTOM and not (
        f.name.endswith(("_ratio", "_i64")) and f.name.rsplit("_", 1)[0] in names
    )]
    files = {f"{LIB_DIR}/Support.swift": emit_support()}
    for kind, title, file in (
        ("plain", "Plain calls with numbers.", "Plain"),
        ("measured", "Calls with measured inputs.", "Measured"),
        ("propagate", "Propagate calls with a correlation matrix.", "Propagate"),
    ):
        bodies = [emit_call(f, shapes) for f in generic if f.kind == kind]
        files[f"{LIB_DIR}/{file}.swift"] = emit_extension(title, bodies)
    files[f"{TEST_DIR}/ReplayTable.swift"] = emit_replay([f for f in generic if f.kind == "plain"])
    page = (root / PAGE).read_text(encoding="utf-8")
    files[PAGE] = splice(page, emit_page(root, generic))
    return files


def main() -> int:
    """Write the files, or with --check report each file that differs."""
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    check = parser.parse_args().check
    try:
        files = build(ROOT)
    except (GenError, OSError) as error:
        sys.stderr.write(f"gen_swift: {error}\n")
        return 1
    bad = 0
    for name, text in files.items():
        path = ROOT / name
        if check:
            if not path.is_file() or path.read_text(encoding="utf-8") != text:
                sys.stderr.write(f"gen_swift: {name} differs from the generated text\n")
                bad = 1
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
    return bad


if __name__ == "__main__":
    raise SystemExit(main())
