"""One-off: in reference sections of withdrawn functions, drop the code blocks and state the withdrawal."""
import sys
from pathlib import Path

sys.path.insert(0, "tools")
from check_withdrawn import name_pattern, names  # noqa: E402

SENTENCE = "Withdrawn: this function gives an error and no value. See docs/WITHDRAWN.md."
root = Path(".")
listed = names((root / "docs/withdrawn.txt").read_text())
heading_pattern = name_pattern(listed)

for page in sys.argv[1:]:
    path = Path(page)
    lines = path.read_text(encoding="utf-8").split("\n")
    out = []
    i = 0
    in_code = False
    section_withdrawn = False
    while i < len(lines):
        line = lines[i]
        if line.startswith("#"):
            section_withdrawn = bool(heading_pattern.search(line))
            out.append(line)
            if section_withdrawn:
                out.append("")
                out.append(SENTENCE)
            i += 1
            continue
        if line.lstrip().startswith("```"):
            if section_withdrawn:
                # skip the whole fenced block
                i += 1
                while i < len(lines) and not lines[i].lstrip().startswith("```"):
                    i += 1
                i += 1
                continue
        out.append(line)
        i += 1
    path.write_text("\n".join(out), encoding="utf-8")
    print("done", page)
