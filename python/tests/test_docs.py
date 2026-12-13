"""The README (the PyPI page) and the documents: examples run, links work, no work text."""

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
ROOT = PYTHON.parent
DOCS = ("docs/python-install.md", "docs/python-wheels.md", "docs/python-notes.md")
ALL_DOCS = (*DOCS, "docs/python.md", "docs/python-release.md")
RUNNABLE = ("docs/python-install.md", "docs/python-notes.md")
BASE = "https://github.com/ricemath/ricemath-outdoor-sound/blob/main/"
FORBIDDEN = ("factory-progress", "dev-0", "owner", "path/to/", "@@")


def text_of(name: str) -> str:
    """Return the text of a file of the repository."""
    return (ROOT / name).read_text(encoding="utf-8")


def output_of(code: str, folder: Path) -> str:
    """Run code as a program and return what it prints."""
    script = folder / "block.py"
    script.write_text(code, encoding="utf-8")
    captured = io.StringIO()
    with contextlib.redirect_stdout(captured):
        runpy.run_path(str(script), run_name="__main__")
    return captured.getvalue()


# (document, code) for each python block that must run.
BLOCKS = [
    (name, code)
    for name in RUNNABLE
    for code in re.findall(r"^```python\n(.*?)^```$", text_of(name), re.MULTILINE | re.DOTALL)
]


@pytest.mark.parametrize(("name", "code"), BLOCKS)
def test_python_block_runs(name: str, code: str, tmp_path: Path) -> None:
    """Given a python block of a document, when it runs, then it has no error."""
    printed = output_of(code, tmp_path)
    assert all(f"`{line}`" in text_of(name) for line in printed.splitlines())


def test_documents_have_python_blocks() -> None:
    """Given the two guides, when read, then each one has a python block that runs."""
    assert {name for name, _ in BLOCKS} == set(RUNNABLE)


def test_readme_example_output(tmp_path: Path) -> None:
    """Given the README example, when it runs, then its output equals the block after it."""
    found = re.search(
        r"```python\n(.*?)```.*?```text\n(.*?)```", text_of("python/README.md"), re.DOTALL
    )
    assert found
    assert output_of(found.group(1), tmp_path) == found.group(2)


def test_example_output_equals_document(tmp_path: Path) -> None:
    """Given the example, when it runs, then its output equals the block of docs/python.md."""
    marker = "<!-- expected output of python/examples/example.py -->\n```text\n"
    expected = text_of("docs/python.md").split(marker, 1)[1].split("```", 1)[0]
    assert output_of(text_of("python/examples/example.py"), tmp_path) == expected


def test_readme_sections_and_links() -> None:
    """Given the README, when read, then sections, licence and links are those of the standard."""
    text = text_of("python/README.md")
    assert text.startswith("# pyrmathoutdoorsound\n")
    assert [line for line in text.splitlines() if line.startswith("## ")] == [
        "## Install",
        "## Example",
        "## What you can calculate",
        "## Errors and number types",
        "## Accuracy",
        "## Rust core",
        "## Licence",
    ]
    assert "pip install pyrmathoutdoorsound" in text
    assert "https://crates.io/crates/ricemath-outdoor-sound" in text
    assert text.endswith("## Licence\n\n`MIT`\n")
    links = re.findall(r"\]\(([^)]*)\)", text)
    assert links
    assert all(link.startswith("https://") for link in links)


@pytest.mark.parametrize("name", ["python/README.md", *ALL_DOCS])
def test_document_has_no_work_text_and_good_links(name: str) -> None:
    """Given a document, when read, then it has a title, good links and no work text."""
    text = text_of(name)
    assert text.startswith("# ")
    for link in re.findall(r"\]\((?!https://|#)([^)#]*)", text):
        assert ((ROOT / name).parent / link).is_file(), link
    assert [word for word in FORBIDDEN if word in text] == []


def test_project_urls() -> None:
    """Given pyproject.toml and the README, when read, then both point to the documents."""
    with (PYTHON / "pyproject.toml").open("rb") as handle:
        project = tomllib.load(handle)["project"]
    assert project["readme"] == "README.md"
    assert project["license"] == "MIT"
    urls = project["urls"]
    for key, name in zip(("Install", "Wheels", "Python notes"), DOCS, strict=True):
        assert urls[key] == BASE + name
        assert f"]({BASE + name})" in text_of("python/README.md")
    assert urls["Changelog"] == BASE + "CHANGELOG.md"
    assert {"Homepage", "Documentation", "Repository", "Issues"} <= set(urls)


def test_documents_name_every_function() -> None:
    """Given the public names, when the documents are read, then the table names each one."""
    table = text_of("docs/python.md")
    readme = text_of("python/README.md")
    assert [name for name in ods.__all__ if f"`{name}`" not in table] == []
    functions = [n for n in ods.__all__ if n.islower() and n != "__version__"]
    doubles = [name for name in functions if not name.endswith("_f32")]
    assert [name for name in doubles if f"`{name}`" not in readme] == []
