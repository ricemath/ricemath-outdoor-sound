#!/usr/bin/env python3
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

PUBLISH = re.compile(r"\bnpm publish\b")
USES = re.compile(r"^\s*(?:-\s+)?uses:\s")
PINNED = re.compile(r"^\s*(?:-\s+)?uses:\s+\S+@[0-9a-f]{40}(?:\s|$)")
TAG_RUN = "github.ref_type == 'tag'"
TAG_PREFIX = "startsWith(github.ref_name, 'npm-v')"


def job_blocks(lines):
    """Return (name, line_index, body_indices) for each job under the top-level jobs: key."""
    jobs = []
    in_jobs = False
    current = None
    for index, line in enumerate(lines):
        if re.match(r"^jobs:\s*$", line):
            in_jobs = True
            continue
        if in_jobs and re.match(r"^\S", line):
            in_jobs = False
        if not in_jobs:
            continue
        match = re.match(r"^  ([A-Za-z0-9_-]+):\s*$", line)
        if match:
            current = (match.group(1), index, [])
            jobs.append(current)
        elif current is not None:
            current[2].append(index)
    return jobs


def key_value(lines, indices, key, indent):
    """Return (line_index, value) of the first `key:` at the given indent in the body."""
    pattern = re.compile(r"^" + " " * indent + re.escape(key) + r":\s*(.*)$")
    for index in indices:
        match = pattern.match(lines[index])
        if match:
            return index, match.group(1).strip()
    return None, None


def trigger_block(lines):
    """Return the line indices under the top-level on: key."""
    start = None
    for index, line in enumerate(lines):
        if re.match(r"^on:\s*$", line):
            start = index + 1
            break
    if start is None:
        return []
    indices = []
    for index in range(start, len(lines)):
        if re.match(r"^\S", lines[index]):
            break
        indices.append(index)
    return indices


def check_text(text):
    """Return a list of 'LINE: RULE' strings for the workflow text. Empty means pass."""
    lines = text.splitlines()
    problems = []

    on = trigger_block(lines)
    tags_line, tags = key_value(lines, on, "tags", 4)
    tag_items = re.findall(r"[^\s'\",\[\]]+", tags or "")
    if tag_items != ["npm-v*"]:
        where = (tags_line if tags_line is not None else 0) + 1
        problems.append(f"{where}: tag pattern is not npm-v* (found {tag_items or 'no tags'})")
    if not any(re.match(r"^  workflow_dispatch:\s*$", lines[i]) for i in on):
        problems.append("1: workflow_dispatch trigger is missing")

    publish_seen = False
    for name, job_index, body in job_blocks(lines):
        job_if_line, job_if = key_value(lines, body, "if", 4)
        env_line, env = key_value(lines, body, "environment", 4)
        for index in body:
            line = lines[index]
            if line.strip().startswith("#") or not PUBLISH.search(line) or "--dry-run" in line:
                continue
            publish_seen = True
            if TAG_RUN not in (job_if or ""):
                problems.append(f"{index + 1}: npm publish without --dry-run can run on "
                                f"workflow_dispatch (job {name} lacks if: {TAG_RUN})")
            elif TAG_PREFIX not in (job_if or ""):
                problems.append(f"{index + 1}: tag check missing: job {name} must require "
                                f"the npm-v prefix in its if:")
            if env != "npm":
                problems.append(f"{index + 1}: publish has no environment: npm (job {name})")
    if not publish_seen:
        problems.append("1: no npm publish without --dry-run found")

    if not any("npm-v" in line and "${" in line for line in lines) or not any(
            "package.json" in line for line in lines):
        problems.append("1: tag/version check missing: no step compares the tag with "
                        "npm-v + the wasm/js/package.json version")

    for index, line in enumerate(lines):
        if USES.match(line) and not PINNED.match(line):
            problems.append(f"{index + 1}: action is not pinned by a 40-character sha: "
                            f"{line.strip()}")
    return problems


GOOD = """name: npm
on:
  push:
    tags: ['npm-v*']
  workflow_dispatch:
permissions:
  contents: read
jobs:
  build:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
      - name: Tag matches the version
        if: github.ref_type == 'tag'
        run: |
          v="$(node -p "require('./wasm/js/package.json').version")"
          test "${GITHUB_REF_NAME}" = "npm-v${v}"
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
      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2
      - name: Tag matches the version
        run: |
          v="$(node -p "require('./wasm/js/package.json').version")"
          test "${GITHUB_REF_NAME}" = "npm-v${v}"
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
    ("no version check", GOOD.replace("npm-v${v}", "release-${v}"), "tag/version check missing"),
    ("unpinned action", GOOD.replace(
        "actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # v4.2.2",
        "actions/checkout@v4"), "not pinned by a 40-character sha"),
]


def self_test():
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


def main(argv):
    if argv == ["--self-test"]:
        return self_test()
    if len(argv) != 1:
        print("usage: check_npm_workflow.py FILE | --self-test", file=sys.stderr)
        return 2
    path = argv[0]
    with open(path, encoding="utf-8") as handle:
        problems = check_text(handle.read())
    for problem in problems:
        print(f"{path}:{problem}", file=sys.stderr)
    if problems:
        return 1
    print(f"{path}: npm workflow checked")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
