"""The compiled module says gil_used = false: the import does not turn the GIL on."""

from __future__ import annotations

import asyncio
import importlib.util
import json
import sys
import sysconfig
from pathlib import Path
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from types import ModuleType

HERE = Path(__file__).resolve().parent


def _probe_module() -> ModuleType:
    """Load gil_probe.py from the folder of this file."""
    spec = importlib.util.spec_from_file_location("gil_probe", HERE / "gil_probe.py")
    assert spec is not None
    assert spec.loader is not None
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def test_import_keeps_the_gil_state() -> None:
    """A fresh process reads one state before and after the import (both off when free-threaded)."""

    async def run() -> tuple[int | None, bytes, bytes]:
        proc = await asyncio.create_subprocess_exec(
            sys.executable,
            "-I",
            str(HERE / "gil_probe.py"),
            stdout=asyncio.subprocess.PIPE,
            stderr=asyncio.subprocess.PIPE,
        )
        out, err = await proc.communicate()
        return proc.returncode, out, err

    code, out, err = asyncio.run(run())
    assert code == 0, err
    seen = json.loads(out.decode().strip().splitlines()[-1])
    free = bool(sysconfig.get_config_var("Py_GIL_DISABLED"))
    assert _probe_module().same_or_off(
        before=seen["before"], after=seen["after"], free_threaded=free
    )
    if free:
        assert seen == {"before": False, "after": False}


def test_compare_refuses_a_wrong_pair() -> None:
    """A pair that changed, or a free-threaded pair that is not off, is refused."""
    same_or_off = _probe_module().same_or_off
    assert not same_or_off(before=False, after=True, free_threaded=False)
    assert not same_or_off(before=False, after=True, free_threaded=True)
    assert not same_or_off(before=True, after=True, free_threaded=True)
    assert same_or_off(before=True, after=True, free_threaded=False)
    assert same_or_off(before=False, after=False, free_threaded=True)
