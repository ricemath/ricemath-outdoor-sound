"""Generate the Python type stub with a plain overload first.

The stub is python/pyrmathoutdoorsound/__init__.pyi. After each plain signature comes an overload
for uncertain numbers. The tool reads the plain signatures from the stub itself (the first
definition of each name), so running it twice gives the same file.

Run: python3 -I tools/gen_python_stubs.py
"""

from __future__ import annotations

import ast
import subprocess
import sys
from pathlib import Path

STUB = (
    Path(__file__).resolve().parents[1]
    / "python"
    / "pyrmathoutdoorsound"
    / "__init__.pyi"
)
ARRAYS = {"attenuations", "band_levels", "a_corrections"}
POINTS = {"_Point", "_PlainPoint"}


def _format(source: str) -> str:
    """Format the stub text like `ruff format`."""
    done = subprocess.run(  # noqa: S603
        ["ruff", "format", "--stdin-filename", str(STUB), "-"],  # noqa: S607
        input=source,
        capture_output=True,
        text=True,
        check=True,
    )
    return done.stdout


def _uncertain_annotation(arg: str, ann: str) -> str:
    """Return the parameter text of the uncertain overload."""
    if ann in POINTS:
        return f"{arg}: _Point"
    if ann == "float":
        return f"{arg}: _Number"
    return f"{arg}: {ann.replace('complex', '_Number | complex')}"


def main() -> None:
    """Rewrite the stub."""
    text = STUB.read_text(encoding="utf-8")
    tree = ast.parse(text)
    lines = text.splitlines()
    functions: dict[str, ast.FunctionDef] = {}
    for node in tree.body:
        if isinstance(node, ast.FunctionDef) and node.name not in functions:
            functions[node.name] = node
    first = min(
        min([d.lineno for d in n.decorator_list] + [n.lineno])
        for n in functions.values()
    )
    head = list(lines[: first - 1])
    head_text = "\n".join(head)
    if "overload" not in head_text:
        head_text = head_text.replace(
            "from typing import TypeAlias",
            "from typing import Any, NoReturn, Protocol, TypeAlias, overload",
        )
        head_text = head_text.replace(
            "_Point: TypeAlias = Iterable[float]",
            "_Value: TypeAlias = Any\n\nclass _Uncertain(Protocol):\n"
            "    @property\n    def nominal(self) -> _Value: ...\n"
            "    @property\n    def std_dev(self) -> _Value: ...\n\n"
            "_Number: TypeAlias = float | _Uncertain\n"
            "_Point: TypeAlias = Iterable[_Number]\n"
            "_PlainPoint: TypeAlias = Iterable[float]",
        )
        head_text = head_text.replace(
            "__all__ = [\n",
            '__all__ = [\n    "NearLimitWarning",\n    "UncertainInputError",\n',
            1,
        )
        head_text = head_text.replace(
            "class OutdoorSoundError",
            "class OutdoorSoundError",
        )
    out = [head_text.rstrip(), ""]
    out += (
        [
            "class NearLimitWarning(UserWarning):",
            "    input: str",
            "class UncertainInputError(TypeError): ...",
            "",
        ]
        if "class NearLimitWarning" not in head_text
        else [""]
    )
    for name, node in functions.items():
        args = [a.arg for a in node.args.args]
        ann = {
            a.arg: ast.unparse(a.annotation or ast.Name("object"))
            for a in node.args.args
        }
        plain = ", ".join(
            f"{a}: {'_PlainPoint' if ann[a] in POINTS else ann[a]}" for a in args
        )
        ret = ast.unparse(node.returns or ast.Name("object"))
        out.extend(("@overload", f"def {name}({plain}) -> {ret}: ..."))
        out.append("@overload")
        if any(a in ARRAYS for a in args):
            unc = ", ".join(
                f"{a}: Iterable[_Uncertain]" if a in ARRAYS else f"{a}: _Number"
                for a in args
            )
            out.append(f"def {name}({unc}) -> NoReturn: ...")
        else:
            unc = ", ".join(_uncertain_annotation(a, ann[a]) for a in args)
            out.append(f"def {name}({unc}) -> _Value: ...")
    new = "\n".join(out) + "\n"
    if "--check" in sys.argv:
        raise SystemExit(0 if _format(new) == text else "stub is not generated")
    STUB.write_text(_format(new), encoding="utf-8")


if __name__ == "__main__":
    main()
