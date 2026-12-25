"""Replay the fixture rows through the Python package with the 64 bits of the Rust results."""

from __future__ import annotations

import math
import os
import struct
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import NamedTuple

import pyrmathoutdoorsound as ods

# Functions with arguments that are not one number each: the form of the spread-out arguments.
COMPLEX_FIRST = "plane_wave_reflection_coefficient"
COMPLEX_LAST = "two_ray_excess_attenuation"
POINTS = "barrier_path_difference"
TWO_LISTS = "a_weighted_level"
LIST_LAST = "receiver_level"
WITHDRAWN = {
    line.split("\t")[0]
    for line in (Path(__file__).resolve().parents[2] / "docs" / "withdrawn.txt")
    .read_text(encoding="utf-8")
    .splitlines()
    if line.strip()
}
FUNCTION_COUNT = 20  # 25 functions minus the 5 withdrawn ones (docs/WITHDRAWN.md)
WORKERS = 8
REPEATS = 4


class Row(NamedTuple):
    """One call of the Rust crate: the arguments of a fixture row and the result."""

    precision: str
    name: str
    variant: str
    args: tuple[float, ...]
    bits: str
    error: str


def read_rows() -> list[Row]:
    """Read the file of `validation_report --fixture-results` and check its last line."""
    path = os.environ.get("RICEMATH_OUTDOOR_SOUND_RESULTS")
    assert path, "RICEMATH_OUTDOOR_SOUND_RESULTS must name the file of the Rust results"
    *lines, end = Path(path).read_text(encoding="utf-8").splitlines()
    assert end == f"END {len(lines)}", end
    rows = []
    for line in lines:
        precision, name, variant, args, bits, error = line.split("\t")
        numbers = () if args == "-" else tuple(float(v) for v in args.split(";"))
        if name in WITHDRAWN:
            continue
        rows.append(Row(precision, name, variant, numbers, bits, error))
    return rows


def arguments(row: Row) -> tuple:
    """Turn the spread-out numbers of a row into the arguments of the Python function."""
    a = row.args
    if row.name == COMPLEX_FIRST:
        return complex(a[0], a[1]), a[2]
    if row.name == COMPLEX_LAST:
        return (*a[:4], complex(a[4], a[5]))
    if row.name == POINTS:
        return a[0:2], a[2:4], a[4:6]
    if row.name == TWO_LISTS:
        half = len(a) // 2
        return a[:half], a[half:]
    if row.name == LIST_LAST:
        return a[0], a[1], a[2:]
    return a


def call(row: Row) -> tuple[str, str]:
    """Run one row: the bits of the result and the text of the error, as in the Rust file."""
    function = getattr(ods, row.name + ("_f32" if row.precision == "f32" else ""))
    try:
        result = function(*arguments(row))
    except ods.InvalidInputError as error:
        return "-", f"invalid input {error.name}: {error.reason}"
    except ods.NoValueError as error:
        return "-", f"no value: {error.reason}"
    if row.variant in {"re", "im"}:
        assert isinstance(result, complex)
        result = result.real if row.variant == "re" else result.imag
    if isinstance(result, complex):
        assert math.isfinite(abs(result))
        return f"complex {result}", "-"
    return struct.pack(">d", result).hex(), "-"


def test_every_fixture_row_is_in_the_results() -> None:
    """Given the Rust results, when counted, then each row of both fixture files is there."""
    rows = read_rows()
    fixtures = Path(__file__).resolve().parents[2] / "tests" / "fixtures"
    for precision, file in (("f64", "values.tsv"), ("f32", "values_f32.tsv")):
        text = (fixtures / file).read_text(encoding="utf-8")
        data = [
            line.split("\t") for line in text.splitlines() if not line.startswith("#")
        ][1:]
        want = [(f[0], f[1], f[2]) for f in data if f[0] not in WITHDRAWN]
        found = [r for r in rows if r.precision == precision]
        assert [(r.name, r.variant) for r in found] == [(f[0], f[1]) for f in want]
        assert len({r.name for r in found}) == FUNCTION_COUNT
        assert len({r.name for r in found if r.bits != "-"}) == FUNCTION_COUNT


def test_fixture_rows_replay_with_equal_bits() -> None:
    """Given each row, when Python calls the function, then bits and error text are equal."""
    rows = read_rows()
    failures = [
        f"{row}: got {got}"
        for row in rows
        if (got := call(row)) != (row.bits, row.error)
    ]
    assert not failures, f"{len(failures)} differences (first ten):\n" + "\n".join(
        failures[:10]
    )


def test_threads_equal_serial() -> None:
    """Given 8 threads, when every row runs 4 times, then each result equals the serial run."""
    rows = read_rows()
    serial = [call(row) for row in rows]
    with ThreadPoolExecutor(max_workers=WORKERS) as pool:
        results = list(pool.map(call, rows * REPEATS))
    assert results == serial * REPEATS
