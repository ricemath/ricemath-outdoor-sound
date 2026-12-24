"""Check .github/workflows/npm.yml. Standard library only.

Rules (each failure prints FILE:LINE: RULE): tags are npm-v*; workflow_dispatch exists;
each `npm publish` without --dry-run is in a job whose if: needs a tag with the npm-v
prefix and whose environment is npm; the tag is compared with the package.json version;
every `uses:` line pins a 40-character commit sha; when a step runs
`rustup toolchain install <version>`, the top-level env sets RUSTUP_TOOLCHAIN to the same version
(it outranks rust-toolchain.toml).

Usage: check_npm_workflow.py FILE | --self-test
"""
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

PUBLISH = re.compile(r"\bnpm publish\b")
USES = re.compile(r"^\s*(?:-\s+)?uses:\s")
PINNED = re.compile(r"^\s*(?:-\s+)?uses:\s+\S+@[0-9a-f]{40}(?:\s|$)")
JOB = re.compile(r"^  ([A-Za-z0-9_-]+):$")
TAG_RUN = "github.ref_type == 'tag'"
TAG_PREFIX = "startsWith(github.ref_name, 'npm-v')"


@dataclass
class Job:
    """A job: its if: text, environment name, and publish line numbers."""

    condition: str = ""
    environment: str = ""
    publish: list[int] = field(default_factory=list)


def parse_jobs(lines: list[str]) -> dict[str, Job]:
    """Return the jobs under the top-level jobs: key, keyed by job name."""
    jobs: dict[str, Job] = {}
    job, in_jobs = None, False
    for number, line in enumerate(lines, 1):
        in_jobs = line == "jobs:" or (in_jobs and not re.match(r"^\S", line))
        match = JOB.match(line) if in_jobs else None
        if match:
            job = jobs[match.group(1)] = Job()
        elif job is None or not in_jobs:
            continue
        elif line.startswith("    if: "):
            job.condition = line[len("    if: "):]
        elif line.startswith("    environment: "):
            job.environment = line[len("    environment: "):].strip()
        elif PUBLISH.search(line) and "--dry-run" not in line and not line.strip().startswith("#"):
            job.publish.append(number)
    return jobs


def check_rust_toolchain(lines: list[str]) -> list[str]:
    """Return problems when rustup installs a version that the top-level env does not set."""
    problems = []
    env_at = next((i for i, line in enumerate(lines) if line == "env:"), None)
    env_items = {}
    if env_at is not None:
        for line in lines[env_at + 1:]:
            if line and not line.startswith(" "):
                break
            match = re.match(r"^  ([A-Za-z_][A-Za-z0-9_]*):\s*(\S+)\s*$", line)
            if match:
                env_items[match.group(1)] = match.group(2)
    for number, line in enumerate(lines, 1):
        install = re.search(r"rustup toolchain install (\S+)", line)
        if not install:
            continue
        wanted, found = install.group(1), env_items.get("RUSTUP_TOOLCHAIN")
        if found != wanted:
            problems.append(f"{number}: top-level env RUSTUP_TOOLCHAIN must be {wanted} "
                            f"(found {found or 'none'}) so that it outranks rust-toolchain.toml")
    return problems


def check_text(text: str) -> list[str]:
    """Return 'LINE: RULE' strings for the workflow text. An empty list means pass."""
    lines, problems = text.splitlines(), []
    tags = re.search(r"tags:\s*\[([^\]]*)\]", text)
    tag_items = re.findall(r"[^\s'\",]+", tags.group(1)) if tags else []
    if tag_items != ["npm-v*"]:
        where = text.count("\n", 0, tags.start()) + 1 if tags else 1
        problems.append(f"{where}: tag pattern is not npm-v* (found {tag_items or 'no tags'})")
    if not re.search(r"^  workflow_dispatch:\s*$", text, re.MULTILINE):
        problems.append("1: workflow_dispatch trigger is missing")
    for name, job in parse_jobs(lines).items():
        for number in job.publish:
            if TAG_RUN not in job.condition:
                problems.append(f"{number}: npm publish without --dry-run can run on "
                                f"workflow_dispatch (job {name} lacks if: {TAG_RUN})")
            elif TAG_PREFIX not in job.condition:
                problems.append(f"{number}: tag check missing: job {name} needs the npm-v prefix")
            if job.environment != "npm":
                problems.append(f"{number}: publish has no environment: npm (job {name})")
    if not any("npm-v" in line and "${" in line for line in lines) or "package.json" not in text:
        problems.append("1: tag/version check missing: no step compares the tag with "
                        "npm-v + the wasm/js/package.json version")
    problems += check_rust_toolchain(lines)
    problems += [f"{number}: action is not pinned by a 40-character sha: {line.strip()}"
                 for number, line in enumerate(lines, 1)
                 if USES.match(line) and not PINNED.match(line)]
    return problems


SHA = "11bd71901bbe5b1630ceea73d27597364c9af683"
VERSION = "$(node -p \"require('./wasm/js/package.json').version\")"
GOOD = f"""name: npm
on:
  push:
    tags: ['npm-v*']
  workflow_dispatch:
env:
  RUSTUP_TOOLCHAIN: 1.100.1
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@{SHA} # v4.2.2
      - name: Tag matches the version
        if: github.ref_type == 'tag'
        run: test "${{GITHUB_REF_NAME}}" = "npm-v{VERSION}"
      - name: Install Rust
        run: rustup toolchain install 1.100.1 --profile minimal --target wasm32-unknown-unknown
      - name: Dry run
        if: github.event_name == 'workflow_dispatch'
        run: npm publish --dry-run --access public
  publish:
    needs: build
    if: github.ref_type == 'tag' && startsWith(github.ref_name, 'npm-v')
    runs-on: ubuntu-24.04
    environment: npm
    permissions:
      contents: read
      id-token: write
    steps:
      - uses: actions/checkout@{SHA} # v4.2.2
      - run: npm publish --provenance --access public
"""
IF_LINE = "    if: github.ref_type == 'tag' && startsWith(github.ref_name, 'npm-v')\n"
CASES = [
    ("dispatch can publish", GOOD.replace(IF_LINE, ""), "can run on workflow_dispatch"),
    ("no environment", GOOD.replace("    environment: npm\n", ""), "environment: npm"),
    ("tag pattern", GOOD.replace("tags: ['npm-v*']", "tags: ['v*']"), "tag pattern is not npm-v*"),
    ("no version check", GOOD.replace('"npm-v' + VERSION, '"release-' + VERSION),
     "tag/version check missing"),
    ("no RUSTUP_TOOLCHAIN", GOOD.replace("env:\n  RUSTUP_TOOLCHAIN: 1.100.1\n", ""),
     "RUSTUP_TOOLCHAIN must be 1.100.1"),
    ("other RUSTUP_TOOLCHAIN",
     GOOD.replace("RUSTUP_TOOLCHAIN: 1.100.1", "RUSTUP_TOOLCHAIN: 1.99.0"),
     "RUSTUP_TOOLCHAIN must be 1.100.1"),
    ("unpinned action", GOOD.replace(f"actions/checkout@{SHA}", "actions/checkout@v4"),
     "not pinned by a 40-character sha"),
]


def self_test() -> int:
    """Run the good file and each failure case. Return 0 when all pass, else 1."""
    failures = [f"good file reported {check_text(GOOD)}"] if check_text(GOOD) else []
    for label, text, expected in CASES:
        problems = check_text(text)
        if not any(expected in problem and re.match(r"^\d+: ", problem) for problem in problems):
            failures.append(f"case '{label}' did not report '{expected}': {problems}")
    for failure in failures:
        print(f"check_npm_workflow self-test: FAIL: {failure}", file=sys.stderr)
    if not failures:
        print(f"check_npm_workflow self-test: {len(CASES) + 1} cases passed")
    return 1 if failures else 0


def main(argv: list[str]) -> int:
    """Run the self-test, or check the file in argv. Return the exit status."""
    if argv == ["--self-test"]:
        return self_test()
    if len(argv) != 1:
        print("usage: check_npm_workflow.py FILE | --self-test", file=sys.stderr)
        return 2
    problems = check_text(Path(argv[0]).read_text(encoding="utf-8"))
    for problem in problems:
        print(f"{argv[0]}:{problem}", file=sys.stderr)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
