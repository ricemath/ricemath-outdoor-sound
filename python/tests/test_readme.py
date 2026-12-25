"""The README (the PyPI page): section order, examples that run, links, function sections."""

from __future__ import annotations

import contextlib
import io
import re
import runpy
import tomllib
from pathlib import Path

import pyrmathoutdoorsound as ods
import pytest

PYTHON = Path(__file__).resolve().parents[1]
README = (PYTHON / "README.md").read_text(encoding="utf-8")
SECTIONS = [
    "## Install",
    "## Quick start",
    "## Functions",
    "## Errors",
    "## Number types",
    "## Accuracy",
    "## Release notes",
    "## Help",
]
LABELS = ("In plain words", "Call", "Inputs", "Result", "Errors", "Example", "Method")
# Each python block with the text block that follows it.
PAIRS = re.findall(r"```python\n([^`]*)```\n\n```text\n([^`]*)```", README)
FUNCTIONS = [
    n
    for n in ods.__all__
    if n.islower() and n != "__version__" and not n.endswith("_f32")
]


def output_of(code: str, folder: Path) -> str:
    """Run code as a program and return what it prints."""
    script = folder / "block.py"
    script.write_text(code, encoding="utf-8")
    captured = io.StringIO()
    with contextlib.redirect_stdout(captured):
        runpy.run_path(str(script), run_name="__main__")
    return captured.getvalue()


def test_section_order() -> None:
    """Given the page, when its sections are listed, then they have the planned order."""
    assert README.startswith("# pyrmathoutdoorsound\n")
    assert [line for line in README.splitlines() if line.startswith("## ")] == SECTIONS


def test_start_of_page() -> None:
    """Given the page, when its start is read, then it has the install command and the import."""
    assert "pip install pyrmathoutdoorsound" in README
    assert "import pyrmathoutdoorsound as ods" in README
    assert README.rstrip().endswith("<!-- user-page -->")


def test_there_are_examples() -> None:
    """Given the page, when it is searched, then it has one example for each function and more."""
    assert len(PAIRS) >= len(FUNCTIONS) - 5 + 3  # no example for the 5 withdrawn functions


@pytest.mark.parametrize("index", range(len(PAIRS)))
def test_example_output(index: int, tmp_path: Path) -> None:
    """Given an example of the page, when it runs, then its output is the block after it."""
    code, expected = PAIRS[index]
    assert output_of(code, tmp_path) == expected


@pytest.mark.parametrize("name", FUNCTIONS)
def test_function_section(name: str) -> None:
    """Given a function, when the page is read, then it has a section with each label."""
    found = re.search(
        rf"^### `{name}`\n(.*?)(?=^### |^## )", README, re.MULTILINE | re.DOTALL
    )
    assert found, name
    body = found.group(1)
    assert [label for label in LABELS if f"**{label}:**" not in body] == []
    assert f"`ods.{name}_f32`" in body
    assert f"](#{name})" in README


def test_links_are_absolute_or_in_page() -> None:
    """Given the page, when its links are read, then each is absolute or a # link."""
    links = re.findall(r"\]\(([^)]*)\)", README)
    assert links
    assert all(link.startswith(("https://", "#")) for link in links)
    anchors = {f"#{name}" for name in FUNCTIONS}
    assert {link for link in links if link.startswith("#")} <= anchors


def test_pyproject_fields() -> None:
    """Given pyproject.toml, when read, then the description, keywords and classifiers are good."""
    with (PYTHON / "pyproject.toml").open("rb") as handle:
        project = tomllib.load(handle)["project"]
    assert 0 < len(project["description"]) <= 120
    assert len(project["keywords"]) >= 5
    classifiers = project["classifiers"]
    assert "Intended Audience :: Developers" in classifiers
    assert not [c for c in classifiers if c.startswith("License ::")]
