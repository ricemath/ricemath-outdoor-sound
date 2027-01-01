"""Uncertain numbers in the Python package: plain path, mixed inputs, correlations, errors."""

from __future__ import annotations

import ast
import asyncio
import importlib
import inspect
import math
import sys
import warnings
from itertools import starmap
from pathlib import Path

import pyrmathoutdoorsound as ods
import pytest
from pyrmathoutdoorsound._uncertain import unavailable

ROOT = Path(__file__).resolve().parents[2]
REFERENCE = ROOT / "tests" / "data" / "uncertain_reference.tsv"
WITHDRAWN = {
    line.split("\t")[0]
    for line in (ROOT / "docs" / "withdrawn.txt")
    .read_text(encoding="utf-8")
    .splitlines()
    if line.strip()
}
_SD: dict[int, float] = {}
_COUNT = iter(range(10**9))


class Lin:
    """A small offline uncertain number: a value plus a linear form of independent variables."""

    def __init__(self, nominal: float, terms: dict[int, float]) -> None:
        """Store the value and its linear terms."""
        self.nominal = nominal
        self.terms = terms

    @classmethod
    def var(cls, nominal: float, std_dev: float) -> Lin:
        """Make an independent variable."""
        key = next(_COUNT)
        _SD[key] = std_dev
        made = cls(nominal, {key: 1.0})
        if not 0.0 <= std_dev < math.inf:
            made.bad = std_dev  # pyright: ignore[reportAttributeAccessIssue]
        return made

    @property
    def std_dev(self) -> float:
        """The standard deviation."""
        if hasattr(self, "bad"):
            return self.bad  # pyright: ignore[reportAttributeAccessIssue]
        return math.sqrt(sum(abs(c * _SD[k]) ** 2 for k, c in self.terms.items()))

    def covariance(self, other: Lin) -> float:
        """Return the covariance with another number."""
        return sum(
            c * other.terms.get(k, 0.0) * _SD[k] ** 2 for k, c in self.terms.items()
        )

    def _lin(self, other: object) -> Lin:
        return other if isinstance(other, Lin) else Lin(other, {})  # type: ignore[arg-type]

    def __add__(self, other: object) -> Lin:
        """Support the operator."""
        o = self._lin(other)
        keys = self.terms.keys() | o.terms.keys()
        terms = {k: self.terms.get(k, 0.0) + o.terms.get(k, 0.0) for k in keys}
        return Lin(self.nominal + o.nominal, terms)

    __radd__ = __add__

    def __neg__(self) -> Lin:
        """Support the operator."""
        return Lin(-self.nominal, {k: -c for k, c in self.terms.items()})

    def __sub__(self, other: object) -> Lin:
        """Support the operator."""
        return self + (-self._lin(other))

    def __rsub__(self, other: object) -> Lin:
        """Support the operator."""
        return self._lin(other) + (-self)

    def __mul__(self, scale: float) -> Lin:
        """Support the operator."""
        return Lin(self.nominal * scale, {k: c * scale for k, c in self.terms.items()})

    __rmul__ = __mul__


def reference_rows() -> list[tuple[str, list[float], list[float], list[float], float]]:
    """Return the rows of the reference file."""
    rows = []
    for line in REFERENCE.read_text(encoding="utf-8").splitlines():
        if line.startswith("#") or not line.strip():
            continue
        name, values, sds, grad, sd = line.split("\t")
        if name in WITHDRAWN:
            continue  # withdrawn: docs/WITHDRAWN.md
        rows.append(
            (
                name,
                [float(v) for v in values.split(",")],
                [float(v) for v in sds.split(",")],
                [float(v) for v in grad.split(",")],
                float(sd),
            )
        )
    return rows


SPECIAL = {"barrier_path_difference", "two_ray_excess_attenuation"}
REAL_ROWS = [r for r in reference_rows() if "." not in r[0] and r[0] not in SPECIAL]


def test_plain_calls_unchanged() -> None:
    """Given plain inputs, then names, signatures and bits are those of the native module."""
    native = importlib.import_module("pyrmathoutdoorsound._native_pyo3")
    for name in ods.__all__:
        function = getattr(ods, name)
        if (
            not callable(function)
            or not hasattr(native, name)
            or isinstance(function, type)
        ):
            continue
        assert inspect.signature(function) == inspect.signature(
            getattr(native, name)
        ), name
    assert ods.point_source_level(100.0, 2.0, 50.0) == native.point_source_level(
        100.0, 2.0, 50.0
    )
    with pytest.raises(ods.InvalidInputError):
        ods.point_source_level(100.0, -1.0, 50.0)
    with pytest.raises(TypeError):
        ods.point_source_level("a", 1.0, 2.0)  # type: ignore[arg-type]


def test_plain_path_does_not_inspect_attributes() -> None:
    """Given a float that raises on `nominal`, when called, then the plain path never reads it."""

    class Trap(float):
        @property
        def nominal(self) -> float:
            message = "nominal inspected"
            raise AssertionError(message)

    assert ods.line_source_level(Trap(90.0), 10.0) == ods.line_source_level(90.0, 10.0)
    assert "pyrmathuncertain" not in ods.__dict__
    assert not any("pyrmathuncertain" in n for n in __import__("sys").modules)


@pytest.mark.parametrize("row", REAL_ROWS, ids=lambda r: f"{r[0]}-{r[1][0]}")
def test_mixed_inputs_match_reference(row: tuple) -> None:
    """Given uncertain inputs in each position, then the result matches the reference file."""
    name, values, sds, gradient, sd = row
    function = getattr(ods, name)
    plain = function(*values)
    args = list(starmap(Lin.var, zip(values, sds, strict=True)))
    result = function(*args)
    assert result.nominal == plain
    assert result.std_dev == pytest.approx(sd, rel=1e-9, abs=1e-12)
    # Mixed with plain numbers: each position in turn is uncertain and the others are plain.
    for i, g in enumerate(gradient):
        mixed = [
            Lin.var(v, s) if j == i else v
            for j, (v, s) in enumerate(zip(values, sds, strict=True))
        ]
        one = function(*mixed)
        assert one.nominal == plain
        assert one.std_dev == pytest.approx(abs(g) * sds[i], rel=1e-9, abs=1e-12)
    # An exact input (std_dev 0) gives the same value and no uncertainty from that input.
    exact = [Lin.var(v, 0.0) for v in values]
    assert function(*exact).std_dev == 0.0


def test_points_and_complex_arguments() -> None:
    """Given points and a complex reflection, then each real part is an input."""
    for name, values, sds, gradient, sd in reference_rows():
        if name == "barrier_path_difference":
            xs = list(starmap(Lin.var, zip(values, sds, strict=True)))
            got = ods.barrier_path_difference(xs[0:2], xs[2:4], xs[4:6])
            assert got.nominal == ods.barrier_path_difference(
                values[0:2], values[2:4], values[4:6]
            )
            assert got.std_dev == pytest.approx(sd, rel=1e-9, abs=1e-12)
        if name == "two_ray_excess_attenuation":
            xs = list(starmap(Lin.var, zip(values[:4], sds[:4], strict=True)))
            reflection = complex(values[4], values[5])
            got = ods.two_ray_excess_attenuation(*xs, reflection)  # pyright: ignore[reportCallIssue]
            assert (
                got.nominal
                == ods.two_ray_excess_attenuation(  # pyright: ignore[reportCallIssue]
                    *values[:4], reflection
                )
            )
            want = math.sqrt(
                sum((g * s) ** 2 for g, s in zip(gradient[:4], sds[:4], strict=True))
            )
            assert got.std_dev == pytest.approx(want, rel=1e-9, abs=1e-12)


def test_complex_results_and_inputs() -> None:
    """Given complex functions, then re and im uncertainty follow the reference rows."""
    rows = {
        r[0]: r for r in reference_rows() if r[0].startswith("delany_bazley_impedance")
    }
    re, im = rows["delany_bazley_impedance.re"], rows["delany_bazley_impedance.im"]
    f, s = Lin.var(re[1][0], re[2][0]), Lin.var(re[1][1], re[2][1])
    z = ods.delany_bazley_impedance(f, s)
    assert z.nominal == ods.delany_bazley_impedance(*re[1])
    assert abs(z.terms[next(iter(f.terms))].real) == pytest.approx(abs(re[3][0]))
    assert abs(z.terms[next(iter(f.terms))].imag) == pytest.approx(abs(im[3][0]))
    c = Lin.var(0.5, 0.01)
    r = ods.plane_wave_reflection_coefficient(complex(3.0, -1.0), c)
    assert r.nominal == ods.plane_wave_reflection_coefficient(complex(3.0, -1.0), 0.5)
    assert r.std_dev > 0.0


def test_correlations_across_calls() -> None:
    """Given a reused input, when two results are subtracted, then x - x cancels."""
    x = Lin.var(50.0, 1.0)
    diff = ods.line_source_level(90.0, x) - ods.line_source_level(90.0, x)
    assert diff.std_dev == pytest.approx(0.0, abs=1e-12)
    y = x * 1.0
    # Fully correlated distances: the divergence of equal distances has no uncertainty.
    assert ods.divergence_between(x, y).std_dev == pytest.approx(0.0, abs=1e-12)
    # Independent distances do have it.
    assert ods.divergence_between(x, Lin.var(50.0, 1.0)).std_dev > 0.1
    # The combined derivative of two calls on the same input.
    two = ods.line_source_level(90.0, x) + ods.line_source_level(90.0, x)
    one = ods.line_source_level(90.0, x)
    assert two.std_dev == pytest.approx(2 * one.std_dev)


def test_errors_are_translated() -> None:
    """Given bad std_dev, bad range or no value, then the right error names the input."""
    with pytest.raises(ods.InvalidInputError) as info:
        ods.point_source_level(90.0, 1.0, Lin.var(10.0, -1.0))
    assert info.value.name == "distance"
    with pytest.raises(ods.InvalidInputError) as info:
        ods.point_source_level(90.0, 1.0, Lin.var(float("nan"), 0.1))
    assert info.value.name == "distance"
    with pytest.raises(ods.InvalidInputError) as info:
        ods.point_source_level(90.0, 1.0, Lin.var(10.0, float("inf")))
    assert info.value.name == "distance"
    with pytest.raises(ods.InvalidInputError) as info:
        ods.point_source_level(90.0, Lin.var(-1.0, 0.1), 10.0)
    assert info.value.name == "directivity_factor"
    with pytest.raises(ods.NoValueError):
        ods.shadow_zone_distance(Lin.var(0.0, 0.1), 1.0, 340.0, -0.1)


def test_near_limit_warning_and_unavailable() -> None:
    """Given a value near its limit, then NearLimitWarning names the input."""
    assert issubclass(ods.NearLimitWarning, UserWarning)
    with pytest.warns(ods.NearLimitWarning) as caught:
        ods.point_source_level(90.0, 1.0, Lin.var(0.15, 0.1))
    assert caught[0].message.input == "distance"  # pyright: ignore[reportAttributeAccessIssue]
    assert "distance" in str(caught[0].message)
    with warnings.catch_warnings():
        warnings.simplefilter("error")
        ods.point_source_level(90.0, 1.0, Lin.var(10.0, 0.1))
    assert unavailable({"im": "no slope"}) == "im: unavailable (no slope)"
    with pytest.raises(ods.NoValueError) as info:
        ods.shadow_zone_distance(Lin.var(0.0, 0.1), 1.0, 340.0, -0.1)
    assert str(info.value)


def test_arrays_reject_uncertain_elements() -> None:
    """Given uncertain elements in an array, then a clear TypeError is raised."""
    with pytest.raises(ods.UncertainInputError, match="attenuations"):
        ods.receiver_level(90.0, 0.0, [Lin.var(1.0, 0.1)])
    with pytest.raises(TypeError, match="band_levels"):
        ods.a_weighted_level([Lin.var(60.0, 1.0)], [0.0])  # pyright: ignore[reportArgumentType]
    assert ods.a_weighted_level([60.0], [0.0]) == importlib.import_module(
        "pyrmathoutdoorsound._native_pyo3"
    ).a_weighted_level([60.0], [0.0])


def test_stub_overloads_plain_first() -> None:
    """Given the stub, then each function has the plain overload first and an uncertain one."""
    text = (ROOT / "python" / "pyrmathoutdoorsound" / "__init__.pyi").read_text(
        encoding="utf-8"
    )
    by_name: dict[str, list[ast.FunctionDef]] = {}
    for node in ast.parse(text).body:
        if isinstance(node, ast.FunctionDef):
            by_name.setdefault(node.name, []).append(node)
    assert len(by_name) == 50
    for name, nodes in by_name.items():
        assert len(nodes) == 2, name
        assert all(
            ast.unparse(a.annotation)  # pyright: ignore[reportAttributeAccessIssue]
            in ("float", "_Real", "complex", "Iterable[float]", "_PlainPoint")
            for a in nodes[0].args.args
        ), name
        assert [a.arg for a in nodes[0].args.args] == [
            a.arg for a in nodes[1].args.args
        ], name
    assert "NearLimitWarning" in text


def test_stub_generator_is_idempotent() -> None:
    """Given the generator, when run on its own output, then the stub does not change."""
    stub = ROOT / "python" / "pyrmathoutdoorsound" / "__init__.pyi"
    before = stub.read_text(encoding="utf-8")
    script = str(ROOT / "tools" / "gen_python_stubs.py")

    async def run() -> tuple[int | None, bytes]:
        proc = await asyncio.create_subprocess_exec(
            sys.executable,
            "-I",
            script,
            "--check",
            stderr=asyncio.subprocess.PIPE,
        )
        _, err = await proc.communicate()
        return proc.returncode, err

    code, err = asyncio.run(run())
    assert code == 0, err
    assert stub.read_text(encoding="utf-8") == before
