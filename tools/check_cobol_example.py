#!/usr/bin/env python3
"""Check that the output blocks of the Examples section of cobol/README.md equal the program output."""
import re
import sys
from pathlib import Path


def readme_output(text: str) -> list[str]:
    """Join the text blocks of the Examples section."""
    section = re.split(r"^## Examples\s*$", text, maxsplit=1, flags=re.MULTILINE)[1]
    section = re.split(r"^## ", section, maxsplit=1, flags=re.MULTILINE)[0]
    lines: list[str] = []
    for block in re.findall(r"```text\n(.*?)```", section, re.DOTALL):
        lines.extend(block.splitlines())
    return lines


def main() -> int:
    """Compare the output file named by the first argument with the page."""
    actual = Path(sys.argv[1]).read_text(encoding="utf-8").splitlines()
    expected = readme_output(Path("cobol/README.md").read_text(encoding="utf-8"))
    if actual != expected or not actual:
        print("cobol/README.md: the example output differs from the page")
        return 1
    print(f"cobol example: {len(actual)} lines equal the page")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
