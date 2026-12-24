"""Uncertain-number support for the functions of the package.

The plain call goes to the compiled function first and nothing else runs. Only when the compiled
function refuses an argument (a `TypeError`) does this module look for the attributes `nominal`
and `std_dev`. The result is built with the arithmetic of the caller:
`nominal_value + sum(g[i] * (x[i] - x[i].nominal))`. The package does not import any uncertainty
package.
"""

from __future__ import annotations

import functools
import inspect
import warnings
from typing import TYPE_CHECKING, Any

if TYPE_CHECKING:
    from collections.abc import Callable, Sequence

from . import _native_pyo3 as _native  # pyright: ignore[reportAttributeAccessIssue]

_COMPLEX = frozenset({"impedance", "reflection"})
_POINTS = ("source", "edge", "receiver")
_ARRAYS = frozenset({"attenuations", "band_levels", "a_corrections"})


class NearLimitWarning(UserWarning):
    """An input is within 2 standard deviations of its limit, or the point is near a corner."""

    def __init__(self, message: str, input: str = "") -> None:  # noqa: A002
        super().__init__(message)
        self.input = input


class UncertainInputError(TypeError):
    """An uncertain number is given where the function does not accept one."""


def is_uncertain(x: object) -> bool:
    """Return True when the object has the attributes `nominal` and `std_dev`."""
    return hasattr(x, "nominal") and hasattr(x, "std_dev")


def unavailable(reasons: dict[str, str]) -> str:
    """Return a printable text for a mapping of unavailable fields to reasons."""
    return "; ".join(
        f"{field}: unavailable ({reason})" for field, reason in reasons.items()
    )


def _flatten(
    name: str, value: object, inputs: list, labels: list, error: Exception
) -> None:
    """Append the real inputs of one argument."""
    if name in _ARRAYS:
        for item in value:  # type: ignore[attr-defined]
            if is_uncertain(item):
                msg = f"argument `{name}`: uncertain elements are not accepted in an array"
                raise UncertainInputError(msg)
        raise error
    if name in _POINTS:
        pair = list(value)  # type: ignore[call-overload]
        if len(pair) != 2:
            raise error
        inputs.extend(pair)
        labels.extend((f"{name}.x", f"{name}.y"))
    elif name in _COMPLEX and isinstance(value, complex):
        inputs.extend((value.real, value.imag))
        labels.extend((f"{name}.re", f"{name}.im"))
    elif name in _COMPLEX:
        inputs.extend((value, 0.0))
        labels.extend((f"{name}.re", f"{name}.im"))
    else:
        inputs.append(value)
        labels.append(name)


def _correlation(inputs: list) -> list | None:
    """Return the correlation matrix from the covariance capability, or None."""
    if not any(is_uncertain(x) and hasattr(x, "covariance") for x in inputs):
        return None
    sd = [float(x.std_dev) if is_uncertain(x) else 0.0 for x in inputs]
    n = len(inputs)
    rows = [[1.0 if i == j else 0.0 for j in range(n)] for i in range(n)]
    nonzero = False
    for i in range(n):
        for j in range(n):
            a, b = inputs[i], inputs[j]
            if i == j or not sd[i] or not sd[j] or not hasattr(a, "covariance"):
                continue
            rows[i][j] = float(a.covariance(b)) / (sd[i] * sd[j])
            nonzero = nonzero or rows[i][j] != 0.0
    return rows if nonzero else None


def _bind(
    names: Sequence[str],
    args: tuple[Any, ...],
    kwargs: dict[str, Any],
    error: TypeError,
) -> dict[str, Any]:
    """Return the arguments by name; raise `error` when they do not fit the names."""
    if len(args) > len(names):
        raise error
    bound = dict(zip(names, args, strict=False))
    for key, value in kwargs.items():
        if key not in names or key in bound:
            raise error
        bound[key] = value
    if set(bound) != set(names):
        raise error
    return bound


def _check_std_devs(labels: list, std_devs: list) -> None:
    """Raise the binding error for a negative, infinite or NaN standard deviation."""
    for label, sd in zip(labels, std_devs, strict=True):
        if not sd >= 0.0 or sd == float("inf"):
            raise _native.InvalidInputError(  # type: ignore[attr-defined]
                1,
                "invalid_input",
                label,
                "std_dev is negative, infinite or NaN",
                f"std_dev of input `{label}` is negative, infinite or NaN",
            )


def _build(outputs: list, inputs: list) -> object:
    """Build the result with the arithmetic of the caller."""
    terms = [(x - x.nominal, i) for i, x in enumerate(inputs) if is_uncertain(x)]
    if len(outputs) == 2:  # complex output
        acc: object = complex(outputs[0][0], outputs[1][0])
        for delta, i in terms:
            acc = acc + complex(outputs[0][2][i], outputs[1][2][i]) * delta
        return acc
    acc = outputs[0][0]
    for delta, i in terms:
        acc = acc + outputs[0][2][i] * delta
    return acc


def _call_uncertain(  # noqa: PLR0913, PLR0917
    name: str,
    single: bool,  # noqa: FBT001
    names: Sequence[str],
    args: tuple[Any, ...],
    kwargs: dict[str, Any],
    error: TypeError,
) -> Any:  # noqa: ANN401
    """Run the uncertain path; re-raise `error` when no argument is an uncertain number."""
    bound = _bind(names, args, kwargs, error)
    inputs: list = []
    labels: list = []
    for argument in names:
        _flatten(argument, bound[argument], inputs, labels, error)
    if not any(is_uncertain(x) for x in inputs):
        raise error
    std_devs = [float(x.std_dev) if is_uncertain(x) else 0.0 for x in inputs]
    try:
        nominals = [float(x.nominal if is_uncertain(x) else x) for x in inputs]
    except (TypeError, ValueError):
        raise error from None
    _check_std_devs(labels, std_devs)
    outputs = _native.propagate_native(  # type: ignore[attr-defined]
        name, single, nominals, std_devs, _correlation(inputs)
    )
    for output in outputs:
        if output[3] is not None:
            warnings.warn(
                NearLimitWarning(f"near_limit: {output[3]}", output[3]), stacklevel=3
            )
            break
    return _build(outputs, inputs)


def wrap(native: Callable[..., Any]) -> Callable[..., Any]:
    """Return the function `native` that also accepts uncertain numbers."""
    name = native.__name__
    single = name.endswith("_f32")
    base = name[:-4] if single else name
    names = list(inspect.signature(native).parameters)

    @functools.wraps(native)
    def function(*args: Any, **kwargs: Any) -> Any:  # noqa: ANN401
        try:
            return native(*args, **kwargs)
        except TypeError as error:
            return _call_uncertain(base, single, names, args, kwargs, error)

    return function
