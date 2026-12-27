#!/usr/bin/env python3
"""Usage: check_wheel_licences.py FOLDER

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


def normal(data):
    return data.replace(b"\r\n", b"\n")


def check_wheel(path, root=ROOT):
    with zipfile.ZipFile(path) as wheel:
        names = wheel.namelist()
        for name in NAMES:
            hits = [
                n for n in names
                if len(n.split("/")) == 3 and n.split("/")[0].endswith(".dist-info")
                and n.split("/")[1] == "licenses" and n.split("/")[2] == name
            ]
            if len(hits) != 1:
                raise ValueError(f"{path.name}: want one {name} under *.dist-info/licenses/, got {hits}")
            if normal(wheel.read(hits[0])) != normal((root / name).read_bytes()):
                raise ValueError(f"{path.name}: {name} differs from the root file")


def main(argv):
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
