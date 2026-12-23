"""Point the C# and .NET entry of the Languages line at csharp/README.md in every page and in check_pages.py.

Run from the repository root: python3 -I csharp/tools/links.py
"""
import pathlib
import subprocess

BASE = "https://github.com/ricemath/ricemath-outdoor-sound/blob/main/"
OLD = "[C# and .NET (under construction)](" + BASE + "docs/pages/under-construction.md#csharp)"
NEW = "[C# and .NET](" + BASE + "csharp/README.md)"
names = subprocess.run(["git", "ls-files"], capture_output=True, text=True, check=True).stdout.split("\n")
for name in names:
    path = pathlib.Path(name)
    if not name or path.suffix not in {".md", ".py", ".mjs", ".sh"}:
        continue
    text = path.read_text(encoding="utf-8")
    if OLD in text:
        path.write_text(text.replace(OLD, NEW), encoding="utf-8")
        print("changed", name)
