"""List the functions with a `_u` or `_propagate` form in C and no Measured overload in Ada.

Usage: ada_uncertainty_coverage.py [--all] [HEADER_DIR] [ADA_DIR]
Prints one missing base name per line, alphabetical. With --all it prints every base name that has
an uncertainty form in the C header. Nothing is saved.
"""

import pathlib
import re
import sys

C_FORM = re.compile(
    r"\brm_outdoor_?sound_([a-z0-9_]+?)(?:_f32)?_(?:u|propagate)(?:_f32)?\s*\("
)
ADA_FUNC = re.compile(r"\bfunction\s+([A-Za-z0-9_]+)\b([^;]*);", re.DOTALL)


def c_names(header_dir: str) -> set[str]:
    """Return the base names with an uncertainty form in the C headers."""
    names = set()
    for path in sorted(pathlib.Path(header_dir).glob("*.h")):
        text = path.read_text(encoding="utf-8", errors="replace")
        names.update(m.group(1) for m in C_FORM.finditer(text))
    return names


def ada_names(ada_dir: str) -> set[str]:
    """Return the lower-case names of Ada functions that take a Measured."""
    names = set()
    for path in sorted(pathlib.Path(ada_dir).rglob("*.ads")):
        text = re.sub(
            r"--[^\n]*", "", path.read_text(encoding="utf-8", errors="replace")
        )
        # A C name is the Ada package name (the file suffix) plus the
        # function name, or the function name alone.
        package = path.stem.rsplit("-", 1)[-1].lower()
        for m in ADA_FUNC.finditer(text):
            if "Measured" in m.group(2):
                names.add(m.group(1).lower())
                names.add(f"{package}_{m.group(1).lower()}")
    return names


def missing(header_dir: str, ada_dir: str) -> list[str]:
    """Return the sorted base names that Ada does not have."""
    return sorted(c_names(header_dir) - ada_names(ada_dir))


def main(argv: list[str]) -> int:
    """Print the missing names."""
    args = [a for a in argv[1:] if a != "--all"]
    header_dir = args[0] if len(args) > 0 else "capi/include"
    ada_dir = args[1] if len(args) > 1 else "ada"
    names = (
        sorted(c_names(header_dir)) if "--all" in argv else missing(header_dir, ada_dir)
    )
    for name in names:
        print(name)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
