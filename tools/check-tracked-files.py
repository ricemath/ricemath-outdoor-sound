#!/usr/bin/env python3
"""Fail when a tracked file is a scratch, build or compiled leftover.

Run from the repository root: python3 -I tools/check-tracked-files.py
With git, the file list is `git ls-files`. In a copy without git, the list is every
file under the root, leaving out target/ and the .git folder.
"""
import fnmatch
import os
import subprocess
import sys

PATTERNS = [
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
]
SUFFIXES = (".o", ".so", ".a", ".dll", ".exe", ".class", ".pyc")


def listed_files(root):
    try:
        out = subprocess.run(
            ["git", "-C", root, "ls-files", "-z"],
            check=True, capture_output=True,
        ).stdout.decode("utf-8", "surrogateescape")
        return [p for p in out.split("\0") if p]
    except (OSError, subprocess.CalledProcessError):
        files = []
        for dirpath, dirnames, filenames in os.walk(root):
            dirnames[:] = [d for d in dirnames if d not in (".git", "target")]
            for name in filenames:
                rel = os.path.relpath(os.path.join(dirpath, name), root)
                files.append(rel.replace(os.sep, "/"))
        return files


def offending(path):
    if path.endswith(SUFFIXES):
        return True
    base = path.rsplit("/", 1)[-1]
    for pattern in PATTERNS:
        if fnmatch.fnmatch(path, pattern) or fnmatch.fnmatch(base, pattern):
            return True
    return False


def main():
    root = sys.argv[1] if len(sys.argv) > 1 else "."
    bad = sorted(p for p in listed_files(root) if offending(p))
    for p in bad:
        print("tracked scratch or build file: " + p, file=sys.stderr)
    if bad:
        return 1
    print("no tracked scratch or build file")
    return 0


if __name__ == "__main__":
    sys.exit(main())
