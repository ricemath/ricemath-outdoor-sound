#!/usr/bin/env bash
# The gate: every check of the repository. Run from anywhere: nice -n 10 tools/gate.sh
# Offline on purpose: nothing here may reach the network. The last line of a green run is
# "GATE GREEN".
set -euo pipefail
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
cd "$(dirname "$0")/.."
export CARGO_NET_OFFLINE=true
J="-j 2"

step() { printf '\n== %s\n' "$*"; }

fail() { printf 'gate: ERROR: %s\n' "$*" >&2; exit 1; }
require_tool() {
  command -v "$1" >/dev/null 2>&1 || fail "required tool $1 is not installed"
}
require_target() {
  local installed
  installed=$(rustup target list --installed) || fail "cannot list installed Rust targets"
  case $'\n'"$installed"$'\n' in
    *$'\n'"$1"$'\n'*) ;;
    *) fail "required Rust target $1 is not installed (rustup target add $1)" ;;
  esac
}

for tool in c++ cargo clang-tidy cppcheck g++ gcc node ruff rustup tsc; do
  require_tool "$tool"
done
require_target thumbv7em-none-eabihf
cargo fmt --version >/dev/null 2>&1 || fail "required Rust component rustfmt is not installed"
cargo clippy --version >/dev/null 2>&1 || fail "required Rust component clippy is not installed"

step "gate prerequisite regression tests"
node --test .github/workflows/gate-prerequisites.mjs

step "workflow actions are pinned by full commit hash"
node --input-type=module <<'JS'
import { existsSync, readdirSync, readFileSync } from 'node:fs';
const directory = '.github/workflows';
const pinned = /^\s*(?:-\s+)?uses:\s+[A-Za-z0-9_.-]+\/[A-Za-z0-9_.-]+(?:\/[A-Za-z0-9_.-]+)*@[0-9a-fA-F]{40} # \S.*$/;
if (existsSync(directory)) {
  for (const name of readdirSync(directory).filter((name) => name.endsWith('.yml'))) {
    const file = `${directory}/${name}`;
    for (const [index, line] of readFileSync(file, 'utf8').split('\n').entries()) {
      if (/^\s*(?:-\s+)?uses:/.test(line) && !pinned.test(line)) {
        console.error(`gate: ERROR: ${file}:${index + 1}: uses: must pin a full commit hash with # TAG`);
        process.exitCode = 1;
      }
    }
  }
}
JS

step "release files: CITATION.cff and .zenodo.json"
python3 -I <<'PYTHON'
import json
import pathlib
import re
import sys


def check_release():
    cff = pathlib.Path("CITATION.cff").read_text(encoding="utf-8")
    metadata = json.loads(pathlib.Path(".zenodo.json").read_text(encoding="utf-8"))
    fields = {}
    for line in cff.splitlines():
        match = re.fullmatch(r"([a-z-]+):\s*(.*?)\s*", line)
        if match:
            key, value = match.groups()
            if key in fields:
                raise ValueError(f"duplicate CFF field {key}")
            fields[key] = value
        owner = re.fullmatch(r'\s*(?:-\s*)?(orcid|doi|date-released):\s*(.*?)\s*', line)
        if owner and owner[2] != '""':
            raise ValueError(f"CFF {owner[1]} must be absent or an empty quoted string")

    def scalar(key):
        value = fields[key]
        if value.startswith('"'):
            return json.loads(value)
        if value.startswith("'") and value.endswith("'"):
            return value[1:-1]
        return value

    if scalar("cff-version") != "1.2.0":
        raise ValueError("CFF cff-version must be 1.2.0")
    title = scalar("title")
    if not title or metadata["title"] != title:
        raise ValueError("release titles must be nonempty and match")
    if scalar("license") != "MIT OR Apache-2.0" or metadata["license"] != "MIT OR Apache-2.0":
        raise ValueError("release licenses must be MIT OR Apache-2.0")
    for key in ("doi", "publication_date"):
        if metadata[key] != "":
            raise ValueError(f"Zenodo {key} must be empty")
    if not isinstance(metadata["creators"], list) or not metadata["creators"]:
        raise ValueError("Zenodo creators must be a nonempty list")
    for creator in metadata["creators"]:
        if creator["orcid"] != "":
            raise ValueError("Zenodo creator orcid must be empty")


try:
    check_release()
except (OSError, ValueError, KeyError, TypeError) as error:
    sys.exit(f"gate: ERROR: release files: {error}")
PYTHON

step "crates.io package: file list and size"
python3 -I <<'PYTHON'
import os
import pathlib
import subprocess
import sys
import tarfile
import tempfile

FIXED = ("Cargo.toml", "Cargo.toml.orig", "Cargo.lock", ".cargo_vcs_info.json", "README.md",
         "LICENSE-MIT", "LICENSE-APACHE", "NOTICE", "PROVENANCE.md", "CHANGELOG.md", "CITATION.cff")
FOLDERS = ("src/", "tests/", "examples/")
# Extra paths of the Cargo.toml include list that a test or the build reads: none.
EXTRA = ()
# LICENSE-APACHE is allowed but not required: the crate is MIT only (owner 2026-12-06).
REQUIRED = ("Cargo.toml", "README.md", "LICENSE-MIT", "src/lib.rs")
LIMIT = 5000000


def fail(message):
    sys.exit(f"gate: ERROR: crates.io package: {message}")


try:
    run = subprocess.run(["cargo", "package", "--list", "--allow-dirty", "--offline"],
                         capture_output=True, text=True, check=False)
except OSError as error:
    fail(f"cargo package --list cannot start: {error}")
if run.returncode != 0:
    fail(f"cargo package --list failed (exit {run.returncode}): {run.stderr.strip()}")
paths = [line.strip() for line in run.stdout.splitlines() if line.strip()]
for path in paths:
    if path not in FIXED and path not in EXTRA and not path.startswith(FOLDERS):
        fail(f"path not allowed in the package: {path}")
for path in REQUIRED:
    if path not in paths:
        fail(f"required path missing from the package: {path}")
handle, archive = tempfile.mkstemp(suffix=".tar.gz")
os.close(handle)
try:
    with tarfile.open(archive, "w:gz") as tar:
        for path in paths:
            if pathlib.Path(path).is_file():
                tar.add(path)
    size = os.path.getsize(archive)
finally:
    os.remove(archive)
if size > LIMIT:
    fail(f"archive is {size} bytes, more than {LIMIT}")
print(f"crates.io package: {len(paths)} files, archive {size} bytes")
PYTHON

step "fixtures match tests/fixtures/MANIFEST (standard-library check)"
python3 -I tools/check_fixtures.py

step "each public function is in a spec, each spec names a function module (standard-library check)"
python3 -I tools/check_specs.py

step "cargo fmt --check"
cargo fmt --all --check

step "cargo clippy -D warnings"
cargo clippy --offline --locked $J --workspace --all-targets -- -D warnings

step "lint standard v1"
python3 -I tools/lint/check_lints.py && python3 -I tools/lint/check_lints.py --self-test
step "C lint v1"
C_INC="-I capi/include"; C_HEADERS="capi/include/*.h"; C_FILES=$(find capi -name '*.c' 2>/dev/null | sort || true)
if [ -z "$C_FILES" ]; then echo "SKIPPED: no C files"
else
  W="-Wall -Wextra -Wpedantic -Werror"
  cargo build --offline --locked $J --release --manifest-path capi/Cargo.toml
  for f in $C_FILES; do gcc -std=c99 $W -Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla -fanalyzer $C_INC -c "$f" -o /dev/null; done
  for h in $C_HEADERS; do echo "#include \"$h\"" | gcc -std=c11 $W -fsyntax-only -I . -x c -; echo "#include \"$h\"" | g++ -std=c++11 $W -fsyntax-only -I . -x c++ -; done
  if [ -f capi/tests/smoke.c ]; then gcc -std=c99 -g -fsanitize=address,undefined -fno-sanitize-recover=all $C_INC capi/tests/smoke.c target/release/lib*_capi.a -ldl -lpthread -lm -o target/release/lint-asan; target/release/lint-asan > /dev/null; fi
  clang-tidy --config-file=tools/lint/clang-tidy.yaml --quiet $C_FILES -- -std=c99 $C_INC;
  cppcheck --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c99 --quiet $C_INC $C_FILES;
fi
step "JavaScript lint v1"
for f in $(find wasm js tools \( -name '*.js' -o -name '*.mjs' \) 2>/dev/null | sort || true); do node --check "$f"; done
if [ -n "$(find wasm/js -name '*.js' 2>/dev/null)" ]; then tsc -p tools/lint/tsconfig.lint.json; fi
step "Python lint v1"
ruff check --config tools/lint/ruff-baseline.toml $(find tools tests -name '*.py' | sort)
step "shell lint v1"
for f in $(find tools -name '*.sh' | sort); do bash -n "$f"; done

step "cargo test"
cargo test --offline --locked $J --workspace

step "validation report is current"
cargo run --offline --locked -j 2 --example validation_report | diff - docs/validation-report.json

step "cargo test --no-default-features (no_std mode on the host)"
cargo test --offline --locked $J --no-default-features

step "cargo doc, warnings are errors"
RUSTDOCFLAGS="-D warnings" cargo doc --offline --locked $J --workspace --no-deps

step "no_std build for a microcontroller target (thumbv7em-none-eabihf)"
cargo build --offline --locked $J --no-default-features --target thumbv7em-none-eabihf

printf '\nGATE GREEN\n'
