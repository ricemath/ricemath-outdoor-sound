"""The public names, the signatures, the argument types and the errors of the package."""

from __future__ import annotations

import ast
import inspect
import math
import re
from array import array
from pathlib import Path

import pyrmathoutdoorsound as ods
import pytest

ROOT = Path(__file__).resolve().parents[2]
ERRORS = {"OutdoorSoundError", "InvalidInputError", "NoValueError"}


def rust_functions() -> dict[str, list[str]]:
    """Return the public functions of the crate with the names of their arguments."""
    functions = {}
    for path in sorted((ROOT / "src").glob("*.rs")):
        text = path.read_text(encoding="utf-8")
        for name, args in re.findall(
            r"^pub fn (\w+)<T: Float>\((.*?)\) ->", text, re.MULTILINE | re.DOTALL
        ):
            if name.endswith(("_u", "_propagate")):
                continue  # uncertain forms: not in Python yet
            functions[name] = re.findall(r"(\w+):", args)
    return functions


def test_every_rust_function_has_both_forms() -> None:
    """Given the crate, when its functions are read, then Python has each in f64 and f32."""
    functions = rust_functions()
    assert len(functions) == 25
    names = {name + suffix for name in functions for suffix in ("", "_f32")}
    assert set(ods.__all__) == names | ERRORS | {"__version__"}
    for name, args in functions.items():
        for suffix in ("", "_f32"):
            function = getattr(ods, name + suffix)
            assert list(inspect.signature(function).parameters) == args, name
            assert function.__doc__, name


def test_stub_matches_the_module() -> None:
    """Given the type stub, when parsed, then it has the functions and arguments of the module."""
    text = (ROOT / "python" / "pyrmathoutdoorsound" / "__init__.pyi").read_text(encoding="utf-8")
    stub = {n.name: n for n in ast.parse(text).body if isinstance(n, ast.FunctionDef)}
    assert set(stub) == set(ods.__all__) - ERRORS - {"__version__"}
    for name, node in stub.items():
        want = list(inspect.signature(getattr(ods, name)).parameters)
        assert [a.arg for a in node.args.args] == want, name


def test_argument_types() -> None:
    """Given ints, keywords, lists and arrays, when passed, then the results are equal."""
    assert ods.divergence_between(1, 10) == ods.divergence_between(
        distance=10.0, reference_distance=1.0
    )
    levels = [60.0, 62.5]
    want = ods.a_weighted_level(levels, (0.0, -1.0))
    assert ods.a_weighted_level(array("d", levels), iter([0.0, -1.0])) == want
    assert ods.barrier_path_difference([0, 1], [5, 3], [9, 1]) == ods.barrier_path_difference(
        (0.0, 1.0), (5.0, 3.0), (9.0, 1.0)
    )
    real = ods.plane_wave_reflection_coefficient(3, 1.0)
    assert real == ods.plane_wave_reflection_coefficient(3 + 0j, 1.0) == 0.5 + 0j


@pytest.mark.parametrize("suffix", ["", "_f32"])
def test_wrong_types_raise_type_error(suffix: str) -> None:
    """Given text in place of a number, when passed, then the call raises TypeError."""
    with pytest.raises(TypeError):
        getattr(ods, "line_source_level" + suffix)("90", 1.0)
    with pytest.raises(TypeError):
        getattr(ods, "receiver_level" + suffix)(90.0, 0.0, ["1"])
    with pytest.raises(TypeError):
        getattr(ods, "plane_wave_reflection_coefficient" + suffix)("3", 1.0)


def test_invalid_input_error() -> None:
    """Given a bad argument, when passed, then the error names it and is a ValueError."""
    with pytest.raises(ods.InvalidInputError) as caught:
        ods.attenuation_coefficient(1000.0, 293.15, 101.0, 101325.0)
    error = caught.value
    assert isinstance(error, ods.OutdoorSoundError)
    assert isinstance(error, ValueError)
    assert (error.kind, error.kind_name, error.name) == (1, "invalid_input", "relative_humidity")
    assert str(error) == f"invalid input relative_humidity: {error.reason}"
    assert type(error).__module__ == "pyrmathoutdoorsound"


def test_no_value_error() -> None:
    """Given downward refraction, when the shadow zone is asked, then there is no value."""
    with pytest.raises(ods.NoValueError) as caught:
        ods.shadow_zone_distance(1.0, 1.5, 340.0, 0.1)
    error = caught.value
    assert isinstance(error, ods.OutdoorSoundError)
    assert isinstance(error, ArithmeticError)
    assert (error.kind, error.kind_name, error.name) == (2, "no_value", "")
    assert str(error) == f"no value: {error.reason}"


def test_a_point_needs_two_numbers() -> None:
    """Given a point of three numbers, when passed, then the error names the argument."""
    with pytest.raises(ods.InvalidInputError) as caught:
        ods.barrier_path_difference((0.0, 1.0), (5.0, 3.0, 1.0), (9.0, 1.0))
    assert caught.value.name == "edge"


def test_single_precision_overflow_is_an_invalid_input() -> None:
    """Given a number above the f32 range, when passed, then only the f32 form refuses it."""
    assert math.isfinite(ods.divergence_between(1.0, 1e300))
    with pytest.raises(ods.InvalidInputError):
        ods.divergence_between_f32(1.0, 1e300)
