#!/usr/bin/env python3
"""Check the checked copy of the shared number crate against its SNAPSHOT file.

Usage: check_core_snapshot.py [folder] | --self-test
Each `file <sha256> <path>` line of SNAPSHOT must match a regular file. A missing, extra,
changed or linked file fails and is named.
"""
import hashlib
import os
import shutil
import sys

DEFAULT = "vendor/generated/num-core"


def check(folder):
    problems = []
    listed = {}
    try:
        with open(os.path.join(folder, "SNAPSHOT"), encoding="utf-8") as fh:
            for line in fh:
                parts = line.rstrip("\n").split(" ", 2)
                if len(parts) == 3 and parts[0] == "file":
                    listed[parts[2]] = parts[1]
    except OSError as error:
        return [f"SNAPSHOT: {error}"]
    for rel, digest in sorted(listed.items()):
        path = os.path.join(folder, rel)
        if os.path.islink(path):
            problems.append(f"{rel}: is a link")
        elif not os.path.isfile(path):
            problems.append(f"{rel}: missing")
        else:
            with open(path, "rb") as fh:
                if hashlib.sha256(fh.read()).hexdigest() != digest:
                    problems.append(f"{rel}: changed")
    for root, dirs, files in os.walk(folder):
        for name in dirs + files:
            path = os.path.join(root, name)
            rel = os.path.relpath(path, folder)
            if os.path.islink(path):
                if rel not in listed:
                    problems.append(f"{rel}: extra link")
            elif os.path.isfile(path) and rel not in listed and rel != "SNAPSHOT":
                problems.append(f"{rel}: extra")
    return problems


def self_test():
    base = os.path.join("target", "core-snapshot-selftest")
    shutil.rmtree(base, ignore_errors=True)
    for label, mutate, expect in [
        ("changed", lambda d: open(os.path.join(d, "src/lib.rs"), "ab").write(b"x"), "src/lib.rs: changed"),
        ("missing", lambda d: os.remove(os.path.join(d, "src/lib.rs")), "src/lib.rs: missing"),
        ("extra", lambda d: open(os.path.join(d, "src/new.rs"), "w").close(), "src/new.rs: extra"),
        ("linked", lambda d: (os.remove(os.path.join(d, "src/lib.rs")),
                              os.symlink("float.rs", os.path.join(d, "src/lib.rs"))), "src/lib.rs: is a link"),
    ]:
        copy = os.path.join(base, label)
        shutil.copytree(DEFAULT, copy)
        mutate(copy)
        found = check(copy)
        if expect not in found:
            print(f"self-test {label}: expected {expect!r}, got {found}")
            return 1
    shutil.rmtree(base, ignore_errors=True)
    print("check_core_snapshot self-test ok")
    return 0


def main(argv):
    if argv[1:] == ["--self-test"]:
        return self_test()
    folder = argv[1] if len(argv) > 1 else DEFAULT
    problems = check(folder)
    for p in problems:
        print(f"check_core_snapshot: {p}")
    if problems:
        return 1
    print("check_core_snapshot: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
