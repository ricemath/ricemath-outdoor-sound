"""Check that each wheel in a folder carries the licence files of the repository root.

Usage: python3 -I tools/python/check_wheel_licences.py FOLDER

Opens each .whl file in FOLDER and checks that its *.dist-info/licenses/ directory holds
LICENSE-MIT and NOTICE, each equal to the file of the same name in the repository root. Line ends
are made the same (CRLF to LF) before the comparison, because Windows can change them.
Exits 1 with a message on the first problem; exits 0 when every wheel passes.
"""

import pathlib
import sys
import zipfile

NAMES = ("LICENSE-MIT", "NOTICE")
ROOT = pathlib.Path(__file__).resolve().parents[2]


def normal(data: bytes) -> bytes:
    """Return the bytes with CRLF line ends made LF."""
    return data.replace(b"\r\n", b"\n")


def licence_hits(names: list[str], name: str) -> list[str]:
    """Return the entries that are NAME directly under a *.dist-info/licenses/ folder."""
    hits = []
    for entry in names:
        parts = entry.split("/")
        in_licences = len(parts) == 3 and parts[0].endswith(".dist-info") and parts[1] == "licenses"
        if in_licences and parts[2] == name:
            hits.append(entry)
    return hits


def check_wheel(path: pathlib.Path, root: pathlib.Path = ROOT) -> None:
    """Raise ValueError when the wheel lacks a licence file or holds a changed copy."""
    with zipfile.ZipFile(path) as wheel:
        names = wheel.namelist()
        for name in NAMES:
            hits = licence_hits(names, name)
            if len(hits) != 1:
                message = f"{path.name}: want one {name} under *.dist-info/licenses/, got {hits}"
                raise ValueError(message)
            if normal(wheel.read(hits[0])) != normal((root / name).read_bytes()):
                message = f"{path.name}: {name} differs from the root file"
                raise ValueError(message)


def main(argv: list[str]) -> int:
    """Check every wheel in the folder named by argv[1]; return the exit code."""
    if len(argv) != 2:
        print("usage: check_wheel_licences.py FOLDER", file=sys.stderr)
        return 2
    folder = pathlib.Path(argv[1])
    wheels = sorted(folder.glob("*.whl"))
    if not wheels:
        print(f"check_wheel_licences: no .whl file in {folder}", file=sys.stderr)
        return 1
    for wheel in wheels:
        try:
            check_wheel(wheel)
        except (ValueError, zipfile.BadZipFile) as error:
            print(f"check_wheel_licences: {error}", file=sys.stderr)
            return 1
        print(f"check_wheel_licences: {wheel.name} carries LICENSE-MIT and NOTICE")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
