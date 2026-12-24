"""Point the C# and .NET entry of the Languages line at csharp/README.md.

The tool edits every page and check_pages.py.

Run from the repository root: python3 -I csharp/tools/links.py
"""
import pathlib
import shutil
import subprocess

BASE = "https://github.com/ricemath/ricemath-outdoor-sound/blob/main/"
OLD = "[C# and .NET (under construction)](" + BASE + "docs/pages/under-construction.md#csharp)"
NEW = "[C# and .NET](" + BASE + "csharp/README.md)"
GIT = shutil.which("git") or "git"
names = subprocess.run(  # noqa: S603
    [GIT, "ls-files"], capture_output=True, text=True, check=True
).stdout.split("\n")
for name in names:
    path = pathlib.Path(name)
    if not name or path.suffix not in {".md", ".py", ".mjs", ".sh"}:
        continue
    text = path.read_text(encoding="utf-8")
    if OLD in text:
        path.write_text(text.replace(OLD, NEW), encoding="utf-8")
        print("changed", name)
