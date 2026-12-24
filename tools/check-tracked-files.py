"""Fail when a tracked file is a scratch, build or compiled leftover.

Run from the repository root: python3 -I tools/check-tracked-files.py [root]
With git, the file list is `git ls-files`. In a copy without git, the list is every
file under the root, leaving out target/ and the .git folder.
"""

import fnmatch
import os
import shutil
import subprocess
import sys
from pathlib import Path

PATTERNS: tuple[str, ...] = (
    "*.orig",
    "*.tmp",
    ".grok-write-*",
    ".scratch*/*",
    "perl/blib/*",
    "perl/pm_to_blib",
    "perl/MYMETA.*",
    "python/build/*",
    "obj/*",
    "*/obj/*",
)
SUFFIXES: tuple[str, ...] = (".o", ".so", ".a", ".dll", ".exe", ".class", ".pyc")


def listed_files(root: Path) -> list[str]:
    """Return the tracked files under root, from git when it is there, else by walking the copy."""
    git = shutil.which("git")
    if git is not None:
        try:
            result = subprocess.run(
                [git, "-C", str(root), "ls-files", "-z"],
                check=True,
                capture_output=True,
            )
            return [p for p in result.stdout.decode("utf-8", "surrogateescape").split("\0") if p]
        except subprocess.CalledProcessError:
            pass
    files: list[str] = []
    for dirpath, dirnames, filenames in os.walk(root):
        dirnames[:] = [d for d in dirnames if d not in (".git", "target")]
        for name in filenames:
            rel = (Path(dirpath) / name).relative_to(root)
            files.append(rel.as_posix())
    return files


def offending(path: str) -> bool:
    """Return True when a repository path is a scratch, build or compiled leftover."""
    if path.endswith(SUFFIXES):
        return True
    base = path.rsplit("/", 1)[-1]
    return any(
        fnmatch.fnmatch(path, pattern) or fnmatch.fnmatch(base, pattern) for pattern in PATTERNS
    )


def main() -> int:
    """Print each offending tracked file; return 1 when there is any."""
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path()
    bad = sorted(p for p in listed_files(root) if offending(p))
    for p in bad:
        print("tracked scratch or build file: " + p, file=sys.stderr)
    if bad:
        return 1
    print("no tracked scratch or build file")
    return 0


if __name__ == "__main__":
    sys.exit(main())
