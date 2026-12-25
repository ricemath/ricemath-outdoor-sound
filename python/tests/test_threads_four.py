"""Four threads run the replay rows; the free-threaded build keeps the GIL off."""

from __future__ import annotations

import importlib.util
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from types import ModuleType


def _replay_module() -> ModuleType:
    """Load test_replay.py from the folder of this file (the test run needs no sys.path entry)."""
    path = Path(__file__).with_name("test_replay.py")
    spec = importlib.util.spec_from_file_location("replay_rows", path)
    assert spec is not None
    assert spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


REPLAY = _replay_module()
call = REPLAY.call
read_rows = REPLAY.read_rows

THREADS = 4


def test_four_threads_equal_one_thread() -> None:
    """Given the rows, when 4 threads run them, then each result has the serial bits."""
    rows = read_rows()
    serial = [call(row) for row in rows]
    with ThreadPoolExecutor(max_workers=THREADS) as pool:
        runs = list(pool.map(lambda _: [call(row) for row in rows], range(THREADS)))
    assert all(run == serial for run in runs)


def test_import_keeps_the_gil_state() -> None:
    """Given the GIL off before the import, when imported, then it is still off."""
    probe = getattr(sys, "_is_gil_enabled", None)
    if probe is None:
        return  # This Python has no GIL switch: nothing to prove.
    was_enabled = probe()
    importlib.import_module("pyrmathoutdoorsound")
    if not was_enabled:
        assert not probe()
