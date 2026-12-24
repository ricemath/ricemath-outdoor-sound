"""Point the C# and .NET entry of the Languages line at csharp/README.md.

The tool edits every tracked-style text file under the current folder.

Run from the repository root: python3 -I csharp/tools/links.py
"""
import pathlib

BASE = "https://github.com/ricemath/ricemath-outdoor-sound/blob/main/"
OLD = "[C# and .NET (under construction)](" + BASE + "docs/pages/under-construction.md#csharp)"
NEW = "[C# and .NET](" + BASE + "csharp/README.md)"
SKIP = {".git", "target", "node_modules"}
names = [
    str(p)
    for p in pathlib.Path().rglob("*")
    if p.is_file() and not SKIP.intersection(p.parts)
]
for name in names:
    path = pathlib.Path(name)
    if not name or path.suffix not in {".md", ".py", ".mjs", ".sh"}:
        continue
    text = path.read_text(encoding="utf-8")
    if OLD in text:
        path.write_text(text.replace(OLD, NEW), encoding="utf-8")
        print("changed", name)
