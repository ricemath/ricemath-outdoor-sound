"""Proof of each failure of bibliography.py --check on a small sample (standard library only)."""

import contextlib
import importlib.util
import io
import pathlib
import shutil
import tempfile

ROOT = pathlib.Path(__file__).resolve().parents[2]
TOOL = ROOT / "tools" / "bibliography.py"

WORKS = '[w1]\nkind = "paper"\nauthors = ["A, B."]\ntitle = "T"\nyear = 2000\n'
SRC = "pub fn alpha() {}\npub fn beta() {}\n"
METHODS = "# Methods\n\n## alpha\n\ntext\n\n## beta\n\ntext\n"
GOOD = {
    "alpha": '["alpha"]\nkind = "published"\nmethod = "docs/methods/absorption.md#alpha"\n'
    'refs = [{ work = "w1", locator = "eq. 1", read = "direct", role = "formula" }]\n',
    "beta": '["beta"]\nkind = "definition"\nmethod = "docs/methods/absorption.md#beta"\n',
}


def sample(
    funcs: str, gaps: str = "", first: str = "", src: str = SRC, works: str = WORKS
) -> pathlib.Path:
    """Sample."""
    tmp = pathlib.Path(tempfile.mkdtemp())
    for d in ("src", "docs/bibliography", "docs/methods", "docs/pages", "spec"):
        (tmp / d).mkdir(parents=True)
    (tmp / "src/absorption.rs").write_text(src)
    (tmp / "docs/methods/absorption.md").write_text(METHODS)
    (tmp / "docs/bibliography/works.toml").write_text(works)
    (tmp / "docs/bibliography/functions.toml").write_text(funcs)
    (tmp / "docs/missing-citations.txt").write_text(gaps)
    (tmp / "docs/bibliography/first-gaps.txt").write_text(first)
    (tmp / "docs/withdrawn.txt").write_text("")
    (tmp / "README.md").write_text("# x\n")
    run(tmp, "--write")
    return tmp


class Result:
    """Exit code and stderr of one run."""

    def __init__(self, returncode: int, stderr: str) -> None:
        """Keep the values."""
        self.returncode = returncode
        self.stderr = stderr


def run(tmp: pathlib.Path, flag: str) -> Result:
    """Run the tool in this process."""
    spec = importlib.util.spec_from_file_location("bibliography_tool", TOOL)
    assert spec is not None
    assert spec.loader is not None
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    err = io.StringIO()
    with contextlib.redirect_stderr(err), contextlib.redirect_stdout(io.StringIO()):
        code = mod.main([flag, f"--root={tmp}"])
    return Result(code, err.getvalue())


def expect_fail(name: str, tmp: pathlib.Path, needle: str) -> None:
    """Expect fail."""
    r = run(tmp, "--check")
    assert r.returncode == 1, f"{name}: {r.returncode} {r.stderr}"
    assert needle in r.stderr, f"{name}: {r.returncode} {r.stderr}"
    shutil.rmtree(tmp)


def main() -> None:
    """Run every failure case."""
    ok = sample(GOOD["alpha"] + GOOD["beta"])
    assert run(ok, "--check").returncode == 0, run(ok, "--check").stderr
    shutil.rmtree(ok)
    expect_fail("no entry", sample(GOOD["alpha"]), "beta has no entry")
    gap = "beta\tno source\n"
    expect_fail(
        "complete in gap list", sample(GOOD["alpha"] + GOOD["beta"], gap, gap), "beta is complete"
    )
    gap2 = "alpha\tnot read\n"
    none_ref = GOOD["alpha"].replace('read = "direct"', 'read = "none"').replace("eq. 1", "missing")
    expect_fail(
        "gap not in first-gaps",
        sample(none_ref + GOOD["beta"], gap2, ""),
        "not in docs/bibliography/first-gaps.txt",
    )
    expect_fail("incomplete not in gaps", sample(none_ref + GOOD["beta"]), "alpha is not complete")
    expect_fail(
        "gap name not in src",
        sample(GOOD["alpha"] + GOOD["beta"], "ghost\tx\n", "ghost\tx\n"),
        "ghost does not exist",
    )
    expect_fail(
        "work missing",
        sample(GOOD["alpha"].replace('"w1"', '"nope"') + GOOD["beta"], gap2, gap2),
        "work 'nope'",
    )
    via = GOOD["alpha"].replace('read = "direct"', 'read = "via"')
    expect_fail("via missing", sample(via + GOOD["beta"], gap2, gap2), "needs `via`")
    nl = GOOD["alpha"].replace('locator = "eq. 1"', 'locator = ""')
    expect_fail("locator missing", sample(nl + GOOD["beta"], gap2, gap2), "needs a locator")
    nh = GOOD["beta"].replace("#beta", "#gamma")
    expect_fail(
        "heading missing",
        sample(GOOD["alpha"] + nh),
        "heading docs/methods/absorption.md#gamma is missing",
    )
    tmp = sample(GOOD["alpha"] + GOOD["beta"])
    (tmp / "docs/pages/bibliography.md").write_text("changed\n")
    assert run(tmp, "--check").returncode == 0  # the made files are written, not compared
    assert (tmp / "docs/pages/bibliography.md").read_text() != "changed\n"
    tmp = sample(GOOD["alpha"] + GOOD["beta"])
    (tmp / "docs/withdrawn.txt").write_text("alpha\tclosed\n")
    expect_fail("withdrawn entry", tmp, "alpha is withdrawn")
    tmp = sample(GOOD["alpha"] + GOOD["beta"])
    (tmp / "spec/s.yaml").write_text(
        'citations:\n  - source: "P"\n    work: w1\n    locator: "x"\n    read: none\n'
    )
    assert run(tmp, "--check").returncode == 0
    (tmp / "spec/s.yaml").write_text(
        'citations:\n  - source: "P"\n    work: w1\n    locator: "x"\n    read: direct\n'
    )
    r = run(tmp, "--check")
    assert r.returncode == 0, r.stderr  # alpha has a direct ref to w1: the register allows direct
    shutil.rmtree(tmp)
    tmp = sample(none_ref + GOOD["beta"], gap2, gap2)
    (tmp / "spec/s.yaml").write_text(
        'citations:\n  - source: "P"\n    work: w1\n    locator: "x"\n    read: direct\n'
    )
    expect_fail("spec says more than register", tmp, "says more than the register")
    print("bibliography self test: ok")


main()
