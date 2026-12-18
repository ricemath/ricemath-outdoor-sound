"""Check .github/workflows/npm.yml. Standard library only.

Rules (each failure prints FILE:LINE: RULE):
  - the push trigger is tags npm-v*, and workflow_dispatch exists;
  - each `npm publish` without --dry-run sits in a job that runs only for a tag
    (`github.ref_type == 'tag'`) with the npm-v prefix, and has `environment: npm`;
  - the workflow compares the tag with npm-v + the wasm/js/package.json version;
  - every `uses:` line pins an action by a 40-character commit sha.

Usage: check_npm_workflow.py FILE
       check_npm_workflow.py --self-test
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
    """One job: its if: text, its environment name, and the lines of its publish steps."""

    condition: str = ""
    environment: str = ""
    publish: list[int] = field(default_factory=list)


def parse_jobs(lines: list[str]) -> dict[str, Job]:
    """Return the jobs under the top-level jobs: key, keyed by job name."""
    jobs: dict[str, Job] = {}
    job: Job | None = None
    in_jobs = False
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


def check_text(text: str) -> list[str]:
    """Return 'LINE: RULE' strings for the workflow text. An empty list means pass."""
    lines = text.splitlines()
    problems: list[str] = []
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
                problems.append(f"{number}: tag check missing: job {name} must require "
                                "the npm-v prefix in its if:")
            if job.environment != "npm":
                problems.append(f"{number}: publish has no environment: npm (job {name})")

    if not any("npm-v" in line and "${" in line for line in lines) or not any(
            "package.json" in line for line in lines):
        problems.append("1: tag/version check missing: no step compares the tag with "
                        "npm-v + the wasm/js/package.json version")
    problems += [f"{number}: action is not pinned by a 40-character sha: {line.strip()}"
                 for number, line in enumerate(lines, 1)
                 if USES.match(line) and not PINNED.match(line)]
    return problems


SHA = "11bd71901bbe5b1630ceea73d27597364c9af683"
GOOD = f"""name: npm
on:
  push:
    tags: ['npm-v*']
  workflow_dispatch:
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@{SHA} # v4.2.2
      - name: Tag matches the version
        if: github.ref_type == 'tag'
        run: test "${{GITHUB_REF_NAME}}" = "npm-v$(node -p "require('./wasm/js/package.json').version")"
      - name: Dry run
        if: github.event_name == 'workflow_dispatch'
        working-directory: wasm/js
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
      - name: Publish to npm
        working-directory: wasm/js
        run: npm publish --provenance --access public
"""

CASES = [
    ("dispatch can publish", GOOD.replace(
        "    if: github.ref_type == 'tag' && startsWith(github.ref_name, 'npm-v')\n", ""),
     "can run on workflow_dispatch"),
    ("no environment", GOOD.replace("    environment: npm\n", ""), "environment: npm"),
    ("tag pattern", GOOD.replace("tags: ['npm-v*']", "tags: ['v*']"), "tag pattern is not npm-v*"),
    ("no version check", GOOD.replace("npm-v$(", "release-$("), "tag/version check missing"),
    ("unpinned action", GOOD.replace(f"actions/checkout@{SHA}", "actions/checkout@v4"),
     "not pinned by a 40-character sha"),
]


def self_test() -> int:
    """Run the good file and each failure case. Return 0 when all pass, else 1."""
    failures = []
    if check_text(GOOD):
        failures.append(f"good file reported {check_text(GOOD)}")
    for label, text, expected in CASES:
        problems = check_text(text)
        if not any(expected in problem and re.match(r"^\d+: ", problem) for problem in problems):
            failures.append(f"case '{label}' did not report '{expected}': {problems}")
    for failure in failures:
        print(f"check_npm_workflow self-test: FAIL: {failure}", file=sys.stderr)
    if failures:
        return 1
    print(f"check_npm_workflow self-test: {len(CASES) + 1} cases passed")
    return 0


def main(argv: list[str]) -> int:
    """Check the file named in argv, or run the self-test. Return the exit status."""
    if argv == ["--self-test"]:
        return self_test()
    if len(argv) != 1:
        print("usage: check_npm_workflow.py FILE | --self-test", file=sys.stderr)
        return 2
    problems = check_text(Path(argv[0]).read_text(encoding="utf-8"))
    for problem in problems:
        print(f"{argv[0]}:{problem}", file=sys.stderr)
    if problems:
        return 1
    print(f"{argv[0]}: npm workflow checked")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
