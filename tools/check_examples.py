#!/usr/bin/env python3
"""Run each example of docs/pages/examples.md and compare code and output with the page.

Standard library only. Each example is marked `<!-- example: NAME -->`, followed by a rust block
(the file examples/NAME.rs without its `//!` lines) and, later, a text block with the output.
"""
import re
import subprocess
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
        run = subprocess.run(["cargo", "run", "-q", "--offline", "--example", name],
                             capture_output=True, text=True, check=False, cwd=ROOT)
        if run.returncode != 0:
            errors.append(f"{name}: example failed: {run.stderr.strip()}")
        elif run.stdout != expected:
            errors.append(f"{name}: output differs from the page: {run.stdout!r}")
    for error in errors:
        print(f"check_examples: {error}", file=sys.stderr)
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
