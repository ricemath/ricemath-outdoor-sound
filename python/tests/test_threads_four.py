"""Four threads run the replay rows; the free-threaded build keeps the GIL off."""

from __future__ import annotations

import importlib.util
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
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
    """Given the replay rows, when 4 threads run them, then each result has the bits of the serial run."""
    rows = read_rows()
    serial = [call(row) for row in rows]
    with ThreadPoolExecutor(max_workers=THREADS) as pool:
        runs = list(pool.map(lambda _: [call(row) for row in rows], range(THREADS)))
    assert all(run == serial for run in runs)


def test_import_keeps_the_gil_state() -> None:
    """Given a GIL that is off before the import, when the package is imported, then it is still off."""
    probe = getattr(sys, "_is_gil_enabled", None)
    if probe is None or probe():
        # Nothing to prove: this Python has no switch, or its GIL is on before the import.
        return
    assert importlib.util.find_spec("pyrmathoutdoorsound") is not None
    code = (
        "import sys; assert not sys._is_gil_enabled(); import pyrmathoutdoorsound; "
        "assert not sys._is_gil_enabled()"
    )
    subprocess.run([sys.executable, "-X", "gil=0", "-c", code], check=True)
