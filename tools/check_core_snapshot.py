"""Check the checked copy of the shared number crate against its SNAPSHOT file.

Usage: check_core_snapshot.py [folder] | --self-test
Each `file <sha256> <path>` line of SNAPSHOT must match a regular file. A missing, extra,
changed or linked file fails and is named.
"""

import hashlib
import shutil
import sys
from pathlib import Path

DEFAULT = Path("vendor/generated/num-core")


def _listed(folder: Path) -> dict[str, str]:
    """Return {path: sha256} of the `file` lines of SNAPSHOT."""
    out = {}
    for line in (folder / "SNAPSHOT").read_text(encoding="utf-8").splitlines():
        parts = line.split(" ", 2)
        if len(parts) == 3 and parts[0] == "file":
            out[parts[2]] = parts[1]
    return out


def _problem(folder: Path, rel: str, digest: str) -> str | None:
    """Return the problem of one listed file, or None."""
    path = folder / rel
    if path.is_symlink():
        return f"{rel}: is a link"
    if not path.is_file():
        return f"{rel}: missing"
    if hashlib.sha256(path.read_bytes()).hexdigest() != digest:
        return f"{rel}: changed"
    return None


def check(folder: Path) -> list[str]:
    """Return the list of problems of the folder; empty when it matches SNAPSHOT."""
    try:
        listed = _listed(folder)
    except OSError as error:
        return [f"SNAPSHOT: {error}"]
    found = [_problem(folder, rel, digest) for rel, digest in sorted(listed.items())]
    problems = [p for p in found if p]
    for path in sorted(folder.rglob("*")):
        rel = path.relative_to(folder).as_posix()
        if (path.is_symlink() or path.is_file()) and rel not in listed and rel != "SNAPSHOT":
            problems.append(f"{rel}: extra")
    return problems


def _mutate(copy: Path, label: str) -> None:
    """Break the copy in the way of the label."""
    lib = copy / "src" / "lib.rs"
    if label == "changed":
        with lib.open("ab") as fh:
            fh.write(b"x")
    elif label == "missing":
        lib.unlink()
    elif label == "extra":
        (copy / "src" / "new.rs").write_bytes(b"")
    else:
        lib.unlink()
        lib.symlink_to("float.rs")


def self_test() -> int:
    """Check that each kind of damage to a copy below target/ is found and named."""
    base = Path("target") / "core-snapshot-selftest"
    shutil.rmtree(base, ignore_errors=True)
    cases = {
        "changed": "src/lib.rs: changed",
        "missing": "src/lib.rs: missing",
        "extra": "src/new.rs: extra",
        "linked": "src/lib.rs: is a link",
    }
    for label, expect in cases.items():
        copy = base / label
        shutil.copytree(DEFAULT, copy)
        _mutate(copy, label)
        found = check(copy)
        if expect not in found:
            print(f"self-test {label}: expected {expect!r}, got {found}")
            return 1
    shutil.rmtree(base, ignore_errors=True)
    print("check_core_snapshot self-test ok")
    return 0


def main(argv: list[str]) -> int:
    """Run the check or the self-test."""
    if argv[1:] == ["--self-test"]:
        return self_test()
    problems = check(Path(argv[1]) if len(argv) > 1 else DEFAULT)
    for p in problems:
        print(f"check_core_snapshot: {p}")
    if problems:
        return 1
    print("check_core_snapshot: ok")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
