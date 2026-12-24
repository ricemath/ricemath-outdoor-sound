"""Check that each scenario of the feature file names a test that exists in python/tests.

The project has no pytest-bdd; the tests run in python/tests/test_uncertain.py.
"""

from __future__ import annotations

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FEATURE = ROOT / "tests" / "features" / "outdoorsound_python_uncertainty.feature"
TESTS = ROOT / "python" / "tests" / "test_uncertain.py"


def test_each_scenario_names_existing_tests() -> None:
    """Given the feature file, then each named test is defined in test_uncertain.py."""
    defined = set(
        re.findall(r"^def (test_\w+)", TESTS.read_text(encoding="utf-8"), re.MULTILINE)
    )
    text = FEATURE.read_text(encoding="utf-8")
    assert text.count("Scenario:") == 7
    for line in re.findall(r"^\s*# (test_.*)$", text, re.MULTILINE):
        for name in re.split(r",\s*|\s+as\s+", line):
            if name.startswith("test_") and not name.endswith(".py"):
                assert name in defined, name
