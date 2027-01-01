"""The number forms of the package: f32, integer and ratio, one call for each form of the list."""

from __future__ import annotations

import ast
import asyncio
import importlib
import math
import re
import struct
import sys
from fractions import Fraction
from pathlib import Path

import pyrmathoutdoorsound as ods
import pytest
from pyrmathoutdoorsound._forms_table import FORMS

native = importlib.import_module("pyrmathoutdoorsound._native_pyo3")

ROOT = Path(__file__).resolve().parents[2]
README = (ROOT / "python" / "README.md").read_text(encoding="utf-8")
BIG = 2**53 + 1


def rows() -> list[dict[str, str]]:
    """Return the rows of docs/number-forms.tsv for the functions of this package."""
    lines = (
        (ROOT / "docs" / "number-forms.tsv").read_text(encoding="utf-8").splitlines()
    )
    head = lines[0].split("\t")
    found = [dict(zip(head, ln.split("\t"), strict=False)) for ln in lines[1:] if ln]
    return [r for r in found if hasattr(ods, r["function"]) and r["f64"] != "-"]


def example(row: dict[str, str]) -> list[object]:
    """Return the arguments of the example of a row as Python values."""
    text = re.sub(r"(?<=[\d.])_(?=\d)|_f64", "", row["example"]).replace("&", "")
    text = re.sub(r"Complex::new\(([^,]+),\s*([^)]+)\)", r"(\1+\2j)", text)
    return list(ast.literal_eval(f"[{text}]"))


def exact(value: object) -> object:
    """Return a value of the example as an `int` or a `Fraction`."""
    if isinstance(value, list):
        return [exact(v) for v in value]
    if isinstance(value, float):
        whole = Fraction(repr(value))
        return int(whole) if whole.denominator == 1 else whole
    return value


def whole_only(value: object) -> object:
    """Return a value of the example with each float as a `Fraction`."""
    if isinstance(value, list):
        return [whole_only(v) for v in value]
    return Fraction(repr(value)) if isinstance(value, float) else value


def bits(value: object) -> object:
    """Return the bits of a result, so that a comparison is exact."""
    if isinstance(value, complex):
        return (bits(value.real), bits(value.imag))
    return struct.pack("<d", float(value))  # type: ignore[arg-type]


ROWS = rows()
RATIO = [r for r in ROWS if r["ratio"] != "-" or r["integer"] != "-"]
SINGLE = [r for r in ROWS if r["f32"] != "-"]


def ids(rs: list[dict[str, str]]) -> list[str]:
    """Return the names of the rows for the test ids."""
    return [r["function"] for r in rs]


def test_coverage_each_form_of_the_list_is_here_or_on_the_page() -> None:
    """Given the list, when the package is read, then each form is here or the page says why."""
    for r in ROWS:
        name = r["function"]
        if r["f32"] != "-":
            assert name in FORMS
            assert hasattr(ods, name + "_f32"), name
        if r["ratio"] != "-" or r["integer"] != "-":
            assert FORMS[name][1] != "-", name
        else:
            assert name not in FORMS or FORMS[name][1] == "-"
    assert "## Number types" in README


@pytest.mark.parametrize("row", RATIO, ids=ids(RATIO))
def test_ratio_and_integer_forms_equal_the_plain_function(row: dict[str, str]) -> None:
    """Given the example, when the integer and ratio forms run, then they equal the plain result."""
    args = example(row)
    name = row["function"]
    plain = getattr(ods, name)(*args)
    by_int = getattr(ods, name)(*[exact(a) for a in args])
    by_ratio = getattr(ods, name)(*[whole_only(a) for a in args])
    if row["ratio"] == "exact":
        assert isinstance(by_int, Fraction)
        assert isinstance(by_ratio, Fraction)
        assert float(by_ratio) == pytest.approx(plain, rel=1e-15)
    else:
        assert bits(by_int) == bits(plain)
        assert bits(by_ratio) == bits(plain)


@pytest.mark.parametrize("row", SINGLE, ids=ids(SINGLE))
def test_f32_form_equals_the_named_f32_function(row: dict[str, str]) -> None:
    """Given the example as numpy.float32, when the name is called, then it equals `name_f32`."""
    np = pytest.importorskip("numpy")
    args = example(row)

    def single(a: object) -> object:
        if isinstance(a, list):
            return [single(v) for v in a]
        return np.float32(a) if isinstance(a, float) else a

    name = row["function"]
    if not row["example"]:
        pytest.skip("no example: the function is withdrawn")
    want = getattr(ods, name + "_f32")(*args)
    assert bits(getattr(ods, name)(*[single(a) for a in args])) == bits(want)


def test_numpy_is_not_imported_by_the_package() -> None:
    """Given a fresh interpreter, when the package loads, then numpy is not imported."""

    async def run() -> tuple[int | None, bytes, bytes]:
        proc = await asyncio.create_subprocess_exec(
            sys.executable,
            "-I",
            "-c",
            "import sys; import pyrmathoutdoorsound; assert 'numpy' not in sys.modules",
            stdout=asyncio.subprocess.PIPE,
            stderr=asyncio.subprocess.PIPE,
        )
        try:
            out, err = await asyncio.wait_for(proc.communicate(), timeout=10)
        finally:
            if proc.returncode is None:
                proc.kill()
                await proc.wait()
        return proc.returncode, out, err

    code, out, err = asyncio.run(run())
    assert code == 0, (out, err)


def test_an_integer_that_a_float_cannot_hold_is_an_error() -> None:
    """Given 2**53 + 1, when a rounded form gets it, then the result is an error."""
    with pytest.raises(ods.InvalidInputError):
        ods.path_length_difference(0, 1, BIG)
    with pytest.raises(ods.InvalidInputError):
        ods.path_length_difference(0.0, 1.0, BIG)
    assert ods.path_length_difference(0, 1, 2**53) == ods.path_length_difference(
        0.0, 1.0, 2.0**53
    )


def test_the_exact_form_is_exact_for_a_large_integer() -> None:
    """Given 2**53 + 1, when the exact form gets it, then the Fraction is exact."""
    assert ods.fresnel_number(BIG, 2) == Fraction(BIG)
    assert ods.fresnel_number(Fraction(1, 3), 2) == Fraction(1, 3)


def test_a_denominator_of_zero_is_an_error() -> None:
    """Given a wavelength of 0, when the exact form runs, then the result is an error."""
    with pytest.raises(ods.InvalidInputError):
        ods.fresnel_number(1, 0)
    with pytest.raises(ods.InvalidInputError):
        ods.fresnel_number(Fraction(1, 2), Fraction(0))


def test_a_value_above_the_range_of_f32_is_not_a_finite_result() -> None:
    """Given 1e39 as numpy.float32 (it is inf), when the f32 form runs, then it is an error."""
    np = pytest.importorskip("numpy")
    with np.errstate(over="ignore"):
        big = np.float32(1e39)
    with pytest.raises(ods.OutdoorSoundError):
        ods.fresnel_number(big, np.float32(1.0))
    assert not math.isfinite(float(big))


def test_bool_is_refused() -> None:
    """Given a bool, when a function gets it, then it is a TypeError."""
    flag = bool(1)
    with pytest.raises(TypeError):
        ods.path_length_difference(flag, 1, 2)
    with pytest.raises(TypeError):
        ods.fresnel_number(1.0, not flag)


def test_the_plain_form_keeps_its_bits() -> None:
    """Given floats, when the name is called, then the bits are those of the compiled function."""
    got = ods.path_length_difference(1.5, 2.5, 10.0)
    assert bits(got) == bits(native.path_length_difference(1.5, 2.5, 10.0))
