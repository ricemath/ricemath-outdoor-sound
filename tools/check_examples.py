"""Compare the code and the output of each example of docs/pages/examples.md with the page.

Usage: check_examples.py OUTPUT_DIR. The gate runs each example and saves its output as
OUTPUT_DIR/NAME.txt. Standard library only.
Each example is marked `<!-- example: NAME -->`, followed by a rust block
(the file examples/NAME.rs without its `//!` lines) and, later, a text block with the output.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BLOCK = re.compile(
    r"<!-- example: (\w+) -->\n```rust\n(.*?)\n```\n.*?\nOutput:\n\n```text\n(.*?)```", re.DOTALL)


def main() -> int:
    """Return 0 when at least three examples match the page."""
    text = (ROOT / "docs/pages/examples.md").read_text(encoding="utf-8")
    found = BLOCK.findall(text)
    errors = [] if len(found) >= 3 else [f"want at least 3 examples, found {len(found)}"]
    for name, code, expected in found:
        lines = (ROOT / f"examples/{name}.rs").read_text(encoding="utf-8").split("\n")
        want = "\n".join(line for line in lines if not line.startswith("//!")).strip("\n")
        if code != want:
            errors.append(f"{name}: page code differs from examples/{name}.rs")
        saved = Path(sys.argv[1]) / f"{name}.txt"
        if not saved.is_file() or saved.read_text(encoding="utf-8") != expected:
            errors.append(f"{name}: output differs from the page")
    for error in errors:
        print(f"check_examples: {error}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
