"""One public name for the f64, f32, ratio and integer forms of a function.

The name looks at the types of its real arguments:

* all `float`: the plain form, with the same bits as before;
* `numpy.float32` in all of them: the `f32` form (numpy is not imported by this package);
* an `int` or a `fractions.Fraction` in one of them and no `float`: the ratio form;
* a `float` beside an `int`: the plain form, and each `int` must be held by a float exactly;
* `bool` is refused.

The exact ratio form gives a `fractions.Fraction`; the rounded one gives what the plain form gives.
The table of the functions is `_forms_table.py`, written by `tools/gen_python_forms.py`.
"""

from __future__ import annotations

import functools
import inspect
import sys
from fractions import Fraction
from typing import TYPE_CHECKING

from . import _native_pyo3 as _native  # pyright: ignore[reportAttributeAccessIssue]

if TYPE_CHECKING:
    from collections.abc import Callable

_LIMIT = 2**53


def _leaves(value: object) -> list[object]:
    """Return the real arguments inside a value: a list or tuple is opened, a complex is kept."""
    if isinstance(value, (list, tuple)):
        return [leaf for item in value for leaf in _leaves(item)]
    return [value]


def _is_float32(value: object) -> bool:
    """Return True for a `numpy.float32`; numpy is looked at only when the user imported it."""
    numpy = sys.modules.get("numpy")
    return numpy is not None and type(value) is numpy.float32


def _error(name: str, reason: str) -> Exception:
    """Return the error of the library for an input that a float cannot hold."""
    text = f"invalid input `{name}`: {reason}"
    return _native.InvalidInputError(1, "invalid_input", name, reason, text)  # type: ignore[attr-defined]


def _to_float(value: object) -> object:
    """Return a float for an `int` or `Fraction`; an `int` that a float cannot hold is an error."""
    if isinstance(value, int):
        if abs(value) > _LIMIT:
            reason = f"{value} is not exact as a float (limit 2**53)"
            field = "integer"
            raise _error(field, reason)
        return float(value)
    if isinstance(value, Fraction):
        return float(value)
    return value


def _convert(value: object) -> object:
    """Return the value with each `int` and `Fraction` inside it as a float."""
    if isinstance(value, (list, tuple)):
        return [_convert(item) for item in value]
    return _to_float(value)


def _exact(value: object) -> Fraction:
    """Return the exact value of an `int`, a `Fraction` or a `float`."""
    return Fraction(value)  # type: ignore[arg-type]


def _ratio(
    plain: Callable[..., object],
    signature: inspect.Signature,
    formula: Callable[..., object] | None,
    args: tuple[object, ...],
    kwargs: dict[str, object],
) -> object:
    """Run the ratio form: all real arguments are `int` or `Fraction` (or complex)."""
    bound = signature.bind(*args, **kwargs)
    if formula is None:
        return plain(*[_convert(v) for v in bound.arguments.values()])
    approx = [float(v) for v in bound.arguments.values()]  # type: ignore[arg-type]
    plain(*approx)  # the library refuses a value that is not valid
    try:
        return formula(*[_exact(v) for v in bound.arguments.values()])
    except ZeroDivisionError:
        reason = "a denominator of 0"
        field = "denominator"
        raise _error(field, reason) from None


def _form_of(values: list[object], *, has_f32: bool) -> str:
    """Return `f32`, `ratio`, `mixed` or `plain` for the real arguments."""
    reals = [v for v in values if not isinstance(v, complex)]
    if has_f32 and reals and all(_is_float32(v) for v in reals):
        return "f32"
    if not any(isinstance(v, (int, Fraction)) for v in values):
        return "plain"
    if all(isinstance(v, (int, Fraction, complex)) for v in values):
        return "ratio"
    if all(isinstance(v, (int, Fraction, float, complex)) for v in values):
        return "mixed"
    return "plain"


def make(
    name: str,
    plain: Callable[..., object],
    single: Callable[..., object],
    form: tuple[bool, str, Callable[..., object] | None],
) -> Callable[..., object]:
    """Return the public function `name` that looks at the types of its arguments."""
    has_f32, kind, formula = form
    signature = inspect.signature(plain)

    @functools.wraps(plain)
    def function(*args: object, **kwargs: object) -> object:
        for a in args:
            if type(a) is not float:
                break
        else:
            if not kwargs:
                return plain(*args)
        values = [leaf for v in (*args, *kwargs.values()) for leaf in _leaves(v)]
        if any(isinstance(v, bool) for v in values):
            msg = f"{name}: a bool is not a number here"
            raise TypeError(msg)
        which = _form_of(values, has_f32=has_f32)
        if which == "f32":
            return single(*_float32_args(args), **_float32_args(kwargs))  # type: ignore[arg-type]
        if kind == "-" or which == "plain":
            return plain(*args, **kwargs)
        if which == "mixed":
            return plain(*_convert(args), **_convert_map(kwargs))  # type: ignore[arg-type]
        return _ratio(plain, signature, formula, args, kwargs)

    function.__name__ = name
    return function


def _float32_args(values: object) -> object:
    """Return the arguments with each `numpy.float32` as a Python float."""
    if isinstance(values, dict):
        return {k: _float32_args(v) for k, v in values.items()}
    if isinstance(values, (list, tuple)):
        return (
            [_float32_args(v) for v in values]
            if isinstance(values, list)
            else tuple(_float32_args(v) for v in values)
        )
    return float(values) if _is_float32(values) else values  # type: ignore[arg-type]


def _convert_map(values: dict[str, object]) -> dict[str, object]:
    """Return the keyword arguments with each `int` and `Fraction` as a float."""
    return {k: _convert(v) for k, v in values.items()}
