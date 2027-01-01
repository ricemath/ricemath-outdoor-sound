"""Check the installed wheel: its files, its metadata and the module that it uses.

The gate and the wheels workflow install the wheel in a new virtual environment and name the
wheel file in PYRMATHOUTDOORSOUND_WHEEL.
"""

from __future__ import annotations

import importlib
import importlib.metadata
import os
import re
import struct
import zipfile
from pathlib import Path

import pyrmathoutdoorsound as ods

ROOT = Path(__file__).resolve().parents[2]
PACKAGE = "pyrmathoutdoorsound"


def wheel_file() -> Path:
    """Return the path of the built wheel."""
    name = os.environ.get("PYRMATHOUTDOORSOUND_WHEEL")
    assert name, "PYRMATHOUTDOORSOUND_WHEEL must name the built wheel"
    return Path(name)


def test_installed_wheel_is_in_use() -> None:
    """Given the installed wheel, when imported, then the abi3 module of the wheel is in use."""
    native = importlib.import_module(f"{PACKAGE}._native_pyo3")
    assert ods.__file__ is not None
    assert native.__file__ is not None
    assert "site-packages" in ods.__file__, ods.__file__
    module = Path(native.__file__)
    assert module.parent == Path(ods.__file__).parent
    assert module.name.endswith(".abi3.so") or module.suffix == ".pyd", module.name
    assert native.__name__ == f"{PACKAGE}._native_pyo3"
    assert ods._native is native  # noqa: SLF001
    got = ods.ray_height(340.0, 0.0, 0.0, 100.0)
    want = native.ray_height(340.0, 0.0, 0.0, 100.0)
    assert struct.pack("<d", got) == struct.pack("<d", want)


def test_wheel_contents() -> None:
    """Given the wheel, when its list is read, then it holds only the package and metadata."""
    assert "-cp311-abi3-" in wheel_file().name
    with zipfile.ZipFile(wheel_file()) as wheel:
        files = set(wheel.namelist())
    package = {name for name in files if name.startswith(f"{PACKAGE}/")}
    native = {name for name in package if name.startswith(f"{PACKAGE}/_native_pyo3.")}
    assert len(native) == 1, sorted(files)
    names = (
        "__init__.py",
        "_forms.py",
        "_forms_table.py",
        "_uncertain.py",
        "__init__.pyi",
        "py.typed",
        "assistant.json",
    )
    rest = {f"{PACKAGE}/{name}" for name in names}
    assert package - native == rest
    assert all(name.startswith(f"{PACKAGE}-") for name in files - package), sorted(
        files
    )


def test_licence_is_mit_only() -> None:
    """Given the metadata of the wheel, when read, then the licence is MIT and no other."""
    metadata = importlib.metadata.metadata(PACKAGE)
    assert metadata["License-Expression"] == "MIT"
    files = ["LICENSE-PYTHON", "LICENSE-MIT", "LICENSE-APACHE", "NOTICE"]
    assert metadata.get_all("License-File") == files
    with zipfile.ZipFile(wheel_file()) as wheel:
        paths = [name for name in wheel.namelist() if "/licenses/" in name]
        assert sorted(name.rsplit("/", 1)[1] for name in paths) == sorted(files), paths
        mit = next(name for name in paths if name.endswith("/LICENSE-MIT"))
        text = wheel.read(mit).decode("utf-8")
    assert (
        text.splitlines()
        == (ROOT / "LICENSE-MIT").read_text(encoding="utf-8").splitlines()
    )
    assert metadata.get_all("Requires-Dist") is None


def test_version_is_the_crate_version() -> None:
    """Given the package and Cargo.toml, when compared, then the versions are equal."""
    cargo = (ROOT / "Cargo.toml").read_text(encoding="utf-8")
    found = re.search(r'^version = "([^"]+)"', cargo, re.MULTILINE)
    assert found
    assert found.group(1) == ods.__version__ == importlib.metadata.version(PACKAGE)
