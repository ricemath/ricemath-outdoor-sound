"""Print the state of the GIL before and after the import of the package, as JSON, in a fresh process."""

import json
import sys


def gil_enabled() -> bool:
    """Return True when the GIL is on (a Python with no such call always has it)."""
    probe = getattr(sys, "_is_gil_enabled", None)
    return True if probe is None else bool(probe())


def same_or_off(before: bool, after: bool, free_threaded: bool) -> bool:
    """Return True when the import left the GIL as it was; a free-threaded Python needs both off."""
    if free_threaded:
        return not before and not after
    return before == after


def main() -> None:
    """Read the state, import the package, read the state again."""
    before = gil_enabled()
    import pyrmathoutdoorsound  # noqa: F401, PLC0415

    print(json.dumps({"before": before, "after": gil_enabled()}))


if __name__ == "__main__":
    main()
