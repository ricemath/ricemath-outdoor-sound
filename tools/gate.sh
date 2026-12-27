#!/usr/bin/env bash
# The gate: every check of the repository. Run from anywhere: nice -n 10 tools/gate.sh
# Offline on purpose: nothing here may reach the network. The last line of a green run is
# "GATE GREEN".
set -euo pipefail
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH:$HOME/.local/rlang/bin"
cd "$(dirname "$0")/.."
export CARGO_NET_OFFLINE=true
export RICEMATH_REPO_TESTS=1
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

for tool in c++ cargo clang-tidy cppcheck dotnet g++ gcc maturin node ruff rustup tsc; do
  require_tool "$tool"
done
require_target thumbv7em-none-eabihf
cargo fmt --version >/dev/null 2>&1 || fail "required Rust component rustfmt is not installed"
cargo clippy --version >/dev/null 2>&1 || fail "required Rust component clippy is not installed"

step "no tracked scratch or build file"
python3 -I tools/check-tracked-files.py .

step "gate prerequisite regression tests"
node --test .github/workflows/gate-prerequisites.mjs java/maven-workflow.test.mjs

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
    # MIT only (owner decision 2026-12-06).
    if scalar("license") != "MIT" or metadata["license"] != "MIT":
        raise ValueError("release licenses must be MIT")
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

step "Python package version equals the crate version"
python3 -I - <<'PY_VERSION'
import re
from pathlib import Path


def version(path, table):
    text = Path(path).read_text(encoding="utf-8")
    section = re.search(r"^\[" + table + r"\]\n(.*?)(?=^\[|\Z)", text, re.MULTILINE | re.DOTALL)
    found = re.findall(r'^version = "([^"]*)"', section.group(1) if section else "", re.MULTILINE)
    if len(found) != 1:
        raise SystemExit(f"package version: {path} needs one version in [{table}]")
    return found[0]


crate = version("Cargo.toml", "package")
python = version("python/pyproject.toml", "project")
binding = version("python/pyo3/Cargo.toml", "package")
if not python == binding == crate:
    raise SystemExit(f"package version: python/pyproject.toml has {python}, python/pyo3/Cargo.toml has"
                     f" {binding}, Cargo.toml has {crate}")
PY_VERSION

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
FOLDERS = ("src/", "benches/", "tests/", "examples/")
# benches/ is in the package: the Cargo.toml declares two benches, and the source package must parse it.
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

step "crates.io package: the unpacked package is tested as the user gets it"
python3 -I <<'PYTHON'
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tarfile
import tempfile

CRATE = "ricemath-outdoor-sound"
TOOLS = ("cargo", "rustc", "cc", "gcc", "ld", "as", "ar")
BLOCKED = ("python3", "node", "git")
repo = pathlib.Path.cwd()


def fail(message):
    sys.exit(f"gate: ERROR: package test: {message}")


def run(command, **kwargs):
    return subprocess.run(command, capture_output=True, text=True, check=False, **kwargs)


tools = {}
for name in TOOLS:
    found = shutil.which(name)
    if found is None:
        if name in ("cargo", "rustc"):
            fail(f"{name} is not installed")
        continue
    tools[name] = found
temp = pathlib.Path(tempfile.mkdtemp(prefix="package-test-"))
try:
    packed = run(["cargo", "package", "--no-verify", "--allow-dirty", "--offline"])
    crates = sorted((repo / "target" / "package").glob(f"{CRATE}-*.crate"))
    unpacked = temp / "unpacked"
    unpacked.mkdir()
    if packed.returncode == 0:
        if len(crates) != 1:
            fail(f"expected exactly one .crate file, found {len(crates)}")
        with tarfile.open(crates[0]) as tar:
            tar.extractall(unpacked, filter="data")
        roots = sorted(unpacked.glob(f"{CRATE}-*"))
        if len(roots) != 1:
            fail("the .crate file has no single top folder")
        root = roots[0]
    else:
        # The dependency ricemath-core is not on the offline registry: it comes from the
        # [patch.crates-io] table. Build the same file set as the package, and give the patch.
        listed = run(["cargo", "package", "--list", "--allow-dirty", "--offline"])
        if listed.returncode != 0:
            fail(f"cargo package failed: {packed.stderr.strip()}")
        root = unpacked / f"{CRATE}-package"
        for line in listed.stdout.split():
            if line in ("Cargo.toml", "Cargo.toml.orig", ".cargo_vcs_info.json", "Cargo.lock"):
                continue
            target = root / line
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(repo / line, target)
        manifest = (repo / "Cargo.toml").read_text(encoding="utf-8")
        manifest = manifest.split("# Lint standard v1")[0]
        manifest = manifest.replace("[lints]\nworkspace = true\n", "")
        manifest = re.sub(r'path = "vendor/', f'path = "{repo.as_posix()}/vendor/', manifest)
        (root / "Cargo.toml").write_text(manifest, encoding="utf-8")
        print("package test: cargo package cannot resolve the unpublished dependency offline; file set from cargo package --list")
    bindir = temp / "bin"
    bindir.mkdir()
    for name, found in tools.items():
        os.symlink(found, bindir / name)
    for name in BLOCKED:
        script = bindir / name
        script.write_text(f"#!/bin/sh\necho '{name}: not available in the package test' >&2\nexit 127\n", encoding="utf-8")
        script.chmod(0o755)
    env = dict(os.environ)
    env["PATH"] = str(bindir)
    env["CARGO_TARGET_DIR"] = str(repo / "target" / "package-test")
    env.pop("RICEMATH_REPO_TESTS", None)
    result = run(["cargo", "test", "--offline"], cwd=root, env=env)
    output = result.stdout + result.stderr
    if result.returncode != 0:
        print(output)
        fail(f"cargo test in the unpacked package failed (exit {result.returncode})")
    total = sum(int(n) for n in re.findall(r"^test result: ok\. (\d+) passed", output, re.M))
    print(f"package test: {total} tests passed in the unpacked package")
    if total == 0:
        fail("no test ran in the unpacked package")
finally:
    shutil.rmtree(temp, ignore_errors=True)
PYTHON

step "PyPI: wheels.yml publishes only on a py-v tag, with trusted publishing and pinned actions"
python3 -I - <<'PY_WHEELS'
import re
from pathlib import Path

PIN = re.compile(r"^\s*(?:-\s*)?uses:\s+[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+(?:/[A-Za-z0-9_./-]+)?@[0-9a-f]{40} # (?:v\S+|stable)$")


def fail(message):
    raise SystemExit(f"wheels.yml: {message}")


try:
    text = Path(".github/workflows/wheels.yml").read_text(encoding="utf-8")
except OSError as error:
    raise SystemExit(f"wheels.yml: {error}") from None
if not re.search(r'^  push:\n    tags: \["py-v\*"\]$', text, re.MULTILINE):
    fail("the push trigger must be tags py-v*")
if re.search(r'tags:.*"v\*"', text):
    fail("a v* tag trigger must not start the wheels workflow")
if not re.search(r"^  workflow_dispatch:$", text, re.MULTILINE):
    fail("workflow_dispatch is required")
parts = re.split(r"^  publish:$", text, flags=re.MULTILINE)
if len(parts) != 2:
    fail("job publish must exist once")
head, publish = parts
if "id-token" in head or publish.count("id-token: write") != 1:
    fail("id-token: write belongs to the publish job only")
if not re.search(r"^    needs: wheels$", publish, re.MULTILINE):
    fail("job publish must need the build job wheels")
if not re.search(r"^    if: \$\{\{ startsWith\(github\.ref, 'refs/tags/py-v'\) \}\}$", publish, re.MULTILINE):
    fail("job publish must run only for refs/tags/py-v")
if not re.search(r"^    runs-on: ubuntu-24\.04$", publish, re.MULTILINE):
    fail("job publish must run on ubuntu-24.04")
if not re.search(r"^      name: pypi$", publish, re.MULTILINE):
    fail("job publish must use environment pypi")
if not re.search(r"^      url: https://pypi\.org/p/pyrmathoutdoorsound$", publish, re.MULTILINE):
    fail("the environment url must name pyrmathoutdoorsound")
if "python/pyproject.toml" not in publish or "GITHUB_REF_NAME" not in publish:
    fail("job publish must check the version against the tag")
if "pypa/gh-action-pypi-publish@" not in publish or "packages-dir: dist" not in publish:
    fail("job publish must publish with pypa/gh-action-pypi-publish")
if "actions/checkout@" not in publish or publish.index("actions/checkout@") > publish.index("download-artifact@"):
    fail("job publish must check out the repository before it downloads the wheels")
if re.search(r"\bmacos-1[0-4]\b", text):
    fail("retired macOS runner: use macos-15-intel or macos-15")
if sorted(p.name for p in Path(".github/workflows").glob("*pypi*")):
    fail("the publish job belongs to wheels.yml, not to a second workflow")
if "secrets." in text:
    fail("no secret is allowed: trusted publishing only")
for line in text.splitlines():
    if re.match(r"^\s*(?:-\s*)?uses:", line) and not PIN.match(line):
        fail(f"action must be pinned to a 40-hex commit with a version comment: {line.strip()}")
print("wheels.yml: publish job checked")
PY_WHEELS

step "npm: npm.yml publishes only on an npm-v tag from environment npm; a manual run is a dry run"
python3 -I tools/check_npm_workflow.py --self-test
python3 -I tools/check_npm_workflow.py .github/workflows/npm.yml

step "fixtures match tests/fixtures/MANIFEST (standard-library check)"
python3 -I tools/check_fixtures.py

step "each public function is in a spec, each spec names a function module (standard-library check)"
python3 -I tools/check_specs.py

step "withdrawn functions: docs/withdrawn.txt matches src/ (standard-library check)"
python3 -I tools/check_withdrawn.py --self-test
python3 -I tools/check_withdrawn.py

step "bibliography: every public function shows its source and method (standard-library check)"
python3 -I tests/bibliography/self_test.py
python3 -I tools/bibliography.py --check

step "shared user pages and page-check regression tests"
python3 -I tools/check_pages.py
python3 -I tools/check_pages.py --self-test

step "shared core snapshot"
python3 -I tools/check_core_snapshot.py
python3 -I tools/check_core_snapshot.py --self-test

step "cargo fmt --check"
cargo fmt --all --check

step "cargo clippy -D warnings"
cargo clippy --offline --locked $J --workspace --all-targets -- -D warnings

step "lint standard v1"
python3 -I tools/lint/check_lints.py
python3 -I tools/lint/check_lints.py --self-test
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

step "cargo clippy and cargo test with --features simd"
cargo clippy --offline --locked $J --all-targets --features simd -- -D warnings
cargo test --offline --locked $J --features simd

step "ARM64 (NEON): clippy with --features simd, batch tests under qemu-aarch64"
A64=aarch64-unknown-linux-gnu
if ! rustup target list --installed 2>/dev/null | grep -qx "$A64" ||
  ! command -v qemu-aarch64 >/dev/null 2>&1 || ! command -v aarch64-linux-gnu-gcc >/dev/null 2>&1; then
  echo "SKIPPED: no ARM64 emulator"
else
  cargo clippy --offline --locked $J --all-targets --features simd --target "$A64" -- -D warnings
  CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_LINKER=aarch64-linux-gnu-gcc \
    CARGO_TARGET_AARCH64_UNKNOWN_LINUX_GNU_RUNNER="qemu-aarch64 -L /usr/aarch64-linux-gnu" \
    cargo test --offline --locked $J --features simd --target "$A64" --test batch
fi

step "cargo doc, warnings are errors"
RUSTDOCFLAGS="-D warnings" cargo doc --offline --locked $J --workspace --no-deps

step "no_std build for a microcontroller target (thumbv7em-none-eabihf)"
cargo build --offline --locked $J --no-default-features --target thumbv7em-none-eabihf

step "third-party notices: NOTICE is current; the copies in go/ and python/ match"
python3 -I tools/third_party_notices.py --check
cmp NOTICE go/NOTICE
cp NOTICE python/NOTICE
cp LICENSE-MIT python/LICENSE-MIT
cp go/LICENSE-APACHE python/LICENSE-APACHE
python3 -I - <<'PY_NOTICE_COPIES'
import json
import re
from pathlib import Path

root = Path(".")
# The npm package and the C archive carry the same NOTICE (build script and release workflow copy it).
for path, pattern in (
    ("wasm/build-npm.sh", r'for name in LICENSE-MIT LICENSE-APACHE NOTICE;'),
    (".github/workflows/c-release.yml", r'cp LICENSE-MIT LICENSE-APACHE NOTICE "\$package/"'),
):
    if not re.search(pattern, (root / path).read_text(encoding="utf-8")):
        raise SystemExit(f"notices: {path} does not copy NOTICE")
# The npm package says MIT, as Cargo.toml does.
cargo = re.search(r'^license = "([^"]+)"', (root / "wasm/Cargo.toml").read_text(encoding="utf-8"), re.M)
npm = json.loads((root / "wasm/js/package.json").read_text(encoding="utf-8"))["license"]
if not cargo or cargo.group(1) != npm:
    raise SystemExit(f"notices: wasm/js/package.json licence {npm} differs from Cargo.toml")
print("notices: npm package and C archive carry NOTICE; npm licence matches Cargo.toml")
PY_NOTICE_COPIES

step "Python lint v1 (python/)"
ruff check --config tools/lint/ruff.toml python

step "Python: pyo3 module, fmt and clippy (python/pyo3)"
cargo fmt --manifest-path python/pyo3/Cargo.toml --check
cargo clippy --offline --locked $J --manifest-path python/pyo3/Cargo.toml --all-targets -- -D warnings

step "Python: wheel (maturin, pyo3 abi3) build, install in a new venv, tests with the fixture replay"
cmp LICENSE-MIT python/LICENSE-PYTHON
rm -rf target/wheels target/wheel-venv target/wheel-run
mkdir -p target/wheel-run
bash tools/python/stage_licences.sh
(cd python && maturin build --release --offline --locked $J --compatibility linux --quiet -o ../target/wheels)
python3 -I tools/python/check_wheel_licences.py target/wheels
wheels=$(find target/wheels -name '*.whl' | sort)
[ "$(printf '%s\n' "$wheels" | grep -c .)" -eq 1 ] || fail "wheel: want exactly one wheel, got: $wheels"
case "$(basename "$wheels")" in
  pyrmathoutdoorsound-0.1.2-cp311-abi3-*.whl) ;;
  *) fail "wheel: $wheels is not a pyrmathoutdoorsound cp311-abi3 wheel" ;;
esac
python3 -I - "$wheels" <<'PY_WHEEL'
import pathlib
import sys
import zipfile

with zipfile.ZipFile(sys.argv[1]) as wheel:
    names = wheel.namelist()
    for name in ("LICENSE-MIT", "LICENSE-APACHE", "NOTICE"):
        hits = [n for n in names if n.endswith("/licenses/" + name)]
        if len(hits) != 1:
            raise SystemExit(f"wheel: want one {name} under licenses/, got {hits}")
        source = "docs/LICENSE-APACHE" if name == "LICENSE-APACHE" else name
        if wheel.read(hits[0]) != pathlib.Path(source).read_bytes():
            raise SystemExit(f"wheel: {name} differs from the root file")
print("wheel: LICENSE-MIT, LICENSE-APACHE and NOTICE equal the root files")
PY_WHEEL
python3 -m venv --system-site-packages target/wheel-venv
target/wheel-venv/bin/python -m pip install --quiet --no-deps --no-index "$wheels"
cargo run --offline --locked $J --quiet --example validation_report -- --fixture-results > target/wheel-run/fixture_results.tsv
(cd target/wheel-run && env -u PYTHONPATH \
  PYRMATHOUTDOORSOUND_WHEEL="$OLDPWD/$wheels" \
  RICEMATH_OUTDOOR_SOUND_RESULTS="$OLDPWD/target/wheel-run/fixture_results.tsv" \
  "$OLDPWD/target/wheel-venv/bin/python" -m pytest -q -p no:cacheprovider --import-mode=importlib --rootdir=. \
  "$OLDPWD/python/tests")

step "Python: source package (tarfile check, install with no built C library) and the free-threaded feature"
python3 -I tools/gen_keep.py --check
cargo check --offline --locked $J --manifest-path python/pyo3/Cargo.toml --no-default-features --features free-threaded
rm -rf target/sdist target/sdist-run
mkdir -p target/sdist
# The root LICENSE-MIT and NOTICE enter the source package; the copies in python/ would clash with them.
bash tools/python/build_sdist.sh target/sdist
python3 -I - target/sdist <<'PY_SDIST'
import sys
import tarfile
from pathlib import Path

archives = sorted(Path(sys.argv[1]).glob("*.tar.gz"))
if len(archives) != 1:
    raise SystemExit(f"sdist: want exactly one .tar.gz, got {archives}")
with tarfile.open(archives[0]) as archive:
    names = [member.name.split("/", 1)[1] for member in archive.getmembers() if "/" in member.name]
bad = [n for n in names if n.endswith((".so", ".dylib", ".dll", ".a", ".lib", ".pyd"))]
if bad:
    raise SystemExit(f"sdist: built files in the source package: {bad}")
want = ["Cargo.toml", "Cargo.lock", "LICENSE-MIT", "NOTICE", "src/lib.rs", "capi/Cargo.toml", "capi/src/lib.rs",
        "python/pyo3/Cargo.toml", "python/pyo3/Cargo.lock", "python/pyo3/src/lib.rs", "python/pyo3/src/keep.rs"]
missing = [n for n in want if n not in names]
if missing:
    raise SystemExit(f"sdist: missing in the source package: {missing}")
print("sdist: contents checked")
PY_SDIST
cargo run --offline --locked $J --quiet --example validation_report -- --fixture-results > target/sdist/fixture_results.tsv
bash tools/python/sdist_install_check.sh target/sdist target/sdist/fixture_results.tsv

export PATH="$PATH:$HOME/.local/go/bin:$HOME/.local/bin:$HOME/go/bin:$HOME/.local/rlang/bin"
export GOTOOLCHAIN=local GOPROXY=off GOWORK=off GOFLAGS=

skip_go_tool() { printf '%s: %s\n' SKIPPED "$*"; }

have_go() {
  command -v go >/dev/null 2>&1 && return 0
  skip_go_tool "go is not installed; $1"
  return 1
}

if have_go "Go build and vet"; then
  step "Go: build, vet, standard library only (go/)"
  test ! -e go/go.sum
  ! grep -q '^require' go/go.mod
  (cd go && go build ./... && go vet ./...)
fi

if have_go "gofumpt and goimports"; then
  step "Go: gofumpt -l and goimports -l print nothing"
  for tool in gofumpt goimports; do
    if command -v "$tool" >/dev/null 2>&1; then
      out=$("$tool" -l go)
      [ -z "$out" ] || fail "$tool -l lists: $out"
    else
      skip_go_tool "$tool is not installed"
    fi
  done
fi

if have_go "staticcheck and golangci-lint"; then
  step "Go: staticcheck and golangci-lint"
  if command -v staticcheck >/dev/null 2>&1; then
    (cd go && staticcheck ./...)
  else
    skip_go_tool "staticcheck is not installed"
  fi
  if command -v golangci-lint >/dev/null 2>&1; then
    (cd go && golangci-lint run ./...)
  else
    skip_go_tool "golangci-lint is not installed"
  fi
fi

if have_go "Go tests and benchmarks"; then
  step "Go: tests with the race detector, benchmarks once"
  if command -v cc >/dev/null 2>&1; then
    (cd go && CGO_ENABLED=1 go test -race -count=1 ./... && CGO_ENABLED=1 go test -run '^$' -bench . -benchtime 1x ./...)
  else
    skip_go_tool "cc is not installed; Go race detector and cgo package"
    (cd go && CGO_ENABLED=0 go test -count=1 ./... && CGO_ENABLED=0 go test -run '^$' -bench . -benchtime 1x ./...)
  fi
fi

if have_go "Go cross builds"; then
  step "Go: cross builds linux/arm64 darwin/arm64 windows/amd64 js/wasm, big-endian linux/s390x"
  for pair in linux/arm64 darwin/arm64 windows/amd64 js/wasm linux/s390x; do
    goos=${pair%/*}
    goarch=${pair#*/}
    (cd go && CGO_ENABLED=0 GOOS="$goos" GOARCH="$goarch" go build ./...)
  done
  (cd go && CGO_ENABLED=0 GOOS=linux GOARCH=s390x go vet ./...)
fi

step "C library: header is generated"
python3 -I tools/gen_capi.py --check

step "Python: type stub is generated"
python3 -I tools/gen_python_stubs.py --check

# Ada gate begin
step "Ada: coverage of the uncertainty forms (each C _u or _propagate form has an Ada Measured overload)"
cargo test --offline --locked $J --test ada_uncertainty_gate
step "Ada: gate regression tests"
node --input-type=module <<'ADA_GATE_TESTS'
// Gate scenarios use isolated tool stubs to cover optional Ada tools offline.
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readFileSync, readdirSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { spawnSync } from 'node:child_process';
import test from 'node:test';

const source = readFileSync('tools/gate.sh', 'utf8');
const start = source.indexOf('export ADA_BUILD_ROOT=', source.indexOf('\nADA_GATE_TESTS\n'));
const end = source.indexOf('# Ada gate end', start);
assert.ok(start > 0 && end > start);
const block = source.slice(start, end);
const skipped = ['SKIPPED', ': '].join('');
const tools = ['gprbuild', 'gnatformat', 'gnatcheck', 'gnatprove'];

function run(t, { missing, failure, aunit = true, testFailure = false } = {}) {
  mkdirSync('target/ada', { recursive: true });
  const root = mkdtempSync(resolve('target/ada/gate-test-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const bin = join(root, 'bin');
  mkdirSync(bin);
  mkdirSync(join(root, 'target/ada/bin'), { recursive: true });
  writeFileSync(join(root, 'Cargo.toml'), '[package]\nversion = "0.1.2"\n');
  writeFileSync(join(root, 'target/ada/bin/ada_tests'), `#!/bin/bash\nprintf "AUNIT: %s\\n" "$1"\nexit ${testFailure ? 9 : 0}\n`, { mode: 0o755 });
  writeFileSync(join(root, 'target/ada/bin/measured_remaining_test'), '#!/bin/bash\nexit 0\n', { mode: 0o755 });
  writeFileSync(join(root, 'target/ada/bin/measured_spreading_test'), '#!/bin/bash\nexit 0\n', { mode: 0o755 });
  for (const tool of ['nice', 'sed', 'head', 'timeout', 'mkdir', 'cat']) symlinkSync(`/usr/bin/${tool}`, join(bin, tool));
  for (const tool of [...tools, 'gprls']) {
    if (tool === missing) continue;
    const probe = tool === 'gprls' ? `exit ${aunit ? 0 : 1}\n` : '';
    writeFileSync(join(bin, tool), `#!/bin/bash\n${probe}printf 'CALLED: ${tool} %s\\n' "$*"\nexit ${tool === failure ? 7 : 0}\n`, { mode: 0o755 });
  }
  return spawnSync('/bin/bash', ['-c', `set -euo pipefail\nstep() { :; }\n${block}\nprintf 'GATE GREEN\\n'`], {
    cwd: root, env: { PATH: bin }, encoding: 'utf8', timeout: 60000,
  });
}
// A limit is a guard against a hang, not a speed test: a loaded host may take minutes.
const BUILD_LIMIT_MS = 600000;
// Fails with the limit and the signal when a call was stopped by its time limit.
function assertFinished(result, limitMs, label) {
  if (result.status === null) {
    assert.fail(`${label} stopped by the time limit of ${limitMs} ms (signal ${result.signal})\n${result.stdout}${result.stderr}`);
  }
  assert.equal(result.status, 0, result.stdout + result.stderr);
}

test('Given no gprbuild, when Ada gate runs, then all five steps skip and end green', (t) => {
  const result = run(t, { missing: 'gprbuild' });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  assert.deepEqual(result.stdout.trim().split('\n'), [
    ...tools.map((tool) => `${skipped}${tool}`), `${skipped}AUnit`, 'GATE GREEN',
  ]);
});
for (const tool of tools.slice(1)) {
  test(`Given no ${tool}, when Ada gate runs, then only that step skips`, (t) => {
    const result = run(t, { missing: tool });
    assert.equal(result.status, 0, result.stderr);
    assert.match(result.stdout, new RegExp(`${skipped}${tool}`));
    assert.match(result.stdout, /AUNIT: 0\.1\.2/);
  });
}
for (const tool of tools) {
  test(`Given failing ${tool}, when Ada gate runs, then it fails`, (t) => {
    const result = run(t, { failure: tool });
    assert.equal(result.status, 7, result.stderr);
    assert.doesNotMatch(result.stdout, /GATE GREEN/);
  });
}
test('Given missing AUnit, when Ada gate runs, then tests skip', (t) => {
  const result = run(t, { aunit: false });
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, new RegExp(`${skipped}AUnit`));
});
test('Given all Ada tools, when gate runs, then strict checks and AUnit run', (t) => {
  const result = run(t);
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /gprbuild -p -j2/);
  assert.match(result.stdout, /gnatformat --check/);
  assert.match(result.stdout, /gnatcheck .* -rules -from=.*\/ada\/gnatcheck.rules/);
  assert.match(result.stdout, /gnatprove .*--level=2 --mode=silver --warnings=error --checks-as-errors=on/);
  assert.match(result.stdout, /AUNIT: 0\.1\.2/);
});
test('Given gprbuild, when building Ada tests, then no file is left under ada', (t) => {
  if (spawnSync('gprbuild', ['--version']).error) return t.skip('gprbuild missing');
  const output = mkdtempSync(resolve('target/ada/clean-build-'));
  t.after(() => rmSync(output, { recursive: true, force: true }));
  for (const folder of ['obj', 'tests', 'bin']) mkdirSync(join(output, folder));
  const env = { ...process.env, ADA_BUILD_ROOT: output };
  if (spawnSync('gprls', ['-P', 'ada/tests.gpr', '-s'], { env }).status !== 0) return t.skip('AUnit missing');
  const before = readdirSync('ada', { recursive: true }).sort();
  const result = spawnSync('nice', ['-n', '10', 'gprbuild', '-p', '-j2', '-P', 'ada/tests.gpr'], {
    encoding: 'utf8', timeout: BUILD_LIMIT_MS, env,
  });
  assertFinished(result, BUILD_LIMIT_MS, 'gprbuild of the Ada tests');
  assert.deepEqual(readdirSync('ada', { recursive: true }).sort(), before);
});

test('Given Cargo version, when Alire metadata is read, then versions agree', () => {
  const cargo = readFileSync('Cargo.toml', 'utf8').match(/^version = "([^"]+)"/m)[1];
  const alire = readFileSync('ada/alire.toml', 'utf8');
  assert.equal(alire.match(/^version = "([^"]+)"/m)[1], cargo);
  assert.match(alire, /^name = "ricemath_outdoor_sound"$/m);
  assert.match(alire, /^licenses = "MIT"$/m);
});

test('Given a failing AUnit test, when gate runs, then it fails', (t) => {
  const result = run(t, { testFailure: true });
  assert.equal(result.status, 9, result.stderr);
  assert.doesNotMatch(result.stdout, /GATE GREEN/);
});

test('Given a call that its time limit stopped, when the test fails, then the message names the limit and the signal', () => {
  const stopped = { status: null, signal: 'SIGTERM', stdout: '', stderr: '' };
  assert.throws(() => assertFinished(stopped, 1234, 'probe'), (error) =>
    /stopped by the time limit of 1234 ms/.test(error.message) && /SIGTERM/.test(error.message));
});

test('Given the Ada crate, when units are counted, then the fixture support file budget holds', () => {
  const files = readdirSync('ada', { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => join(entry.parentPath ?? entry.path, entry.name));
  const units = new Set(files.map((file) => file.replace(/\.ad[bs]$/, '.ada')));
  assert.ok(units.size <= 20, `Ada logical files: ${units.size}`);
});
ADA_GATE_TESTS

export ADA_BUILD_ROOT="$PWD/target/ada"
if [ -n "${HOME:-}" ] && [ -d "$HOME/.local/opt/gnatcheck/gate-bin" ]; then
  PATH="$HOME/.local/opt/gnatcheck/gate-bin:$PATH"
  export PATH
fi
skip_ada_tool() { printf '%s: %s\n' SKIPPED "$1"; }
ada_tool() {
  if ! command -v gprbuild >/dev/null 2>&1 || ! command -v "$1" >/dev/null 2>&1; then
    skip_ada_tool "$1"
    return 1
  fi
}
step "Ada: build with warnings as errors"
if ada_tool gprbuild; then
  nice -n 10 gprbuild -p -j2 -P ada/ricemath_outdoor_sound.gpr -u
fi
step "Ada: gnatformat --check"
if ada_tool gnatformat; then
  nice -n 10 gnatformat --check --no-project ada/src/*.ads ada/src/*.adb ada/tests/*.ads ada/tests/*.adb ada/examples/*.ads ada/examples/*.adb
fi
step "Ada: gnatcheck"
if ada_tool gnatcheck; then
  gnatcheck_log="$ADA_BUILD_ROOT/gnatcheck.messages"
  mkdir -p "$ADA_BUILD_ROOT"
  gnatcheck_status=0
  nice -n 10 gnatcheck -P ada/ricemath_outdoor_sound.gpr -U \
    -o "$ADA_BUILD_ROOT/gnatcheck.out" -rules -from="$PWD/ada/gnatcheck.rules" \
    >"$gnatcheck_log" 2>&1 || gnatcheck_status=$?
  cat "$gnatcheck_log"
  if [ "$gnatcheck_status" -ne 0 ]; then
    printf 'gnatcheck failed with exit code %s\n' "$gnatcheck_status" >&2
    if [ -s "$ADA_BUILD_ROOT/gnatcheck.out" ]; then
      cat "$ADA_BUILD_ROOT/gnatcheck.out" >&2
    fi
    exit "$gnatcheck_status"
  fi
fi
step "Ada: SPARK silver proof at level 2"
if ada_tool gnatprove; then
  nice -n 10 gnatprove -P ada/ricemath_outdoor_sound.gpr -j2 \
    --level=2 --mode=silver --warnings=error --checks-as-errors=on \
    -U
fi
step "Ada: AUnit tests for Float and Long_Float"
if command -v gprbuild >/dev/null 2>&1; then
  mkdir -p "$ADA_BUILD_ROOT/tests" "$ADA_BUILD_ROOT/bin"
  if command -v gprls >/dev/null 2>&1 && gprls -P ada/tests.gpr -s >/dev/null 2>&1; then
    nice -n 10 gprbuild -p -j2 -P ada/tests.gpr
    crate_version=$(sed -n 's/^version = "\([^"]*\)"/\1/p' Cargo.toml | head -n 1)
    timeout 60 "$ADA_BUILD_ROOT/bin/ada_tests" "$crate_version"
    timeout 60 "$ADA_BUILD_ROOT/bin/measured_spreading_test"
    timeout 60 "$ADA_BUILD_ROOT/bin/measured_remaining_test"
  else
    skip_ada_tool AUnit
  fi
else
  skip_ada_tool AUnit
fi
# Ada gate end

step "C library: release build"
cargo build --offline --locked $J --release -p ricemath-outdoor-sound-capi
mkdir -p target/capi

step "C library: header names equal the exported symbols"
require_tool nm
nm -D --defined-only target/release/libricemath_outdoor_sound_capi.so > target/capi/symbols.txt
awk '$3 ~ /^rm_outdoor_?sound_/ { print $3 }' target/capi/symbols.txt | LC_ALL=C sort > target/capi/exported.txt
sed -n 's/^[^#]* \(rm_outdoor_\{0,1\}sound_[a-z0-9_]*\)(.*/\1/p' capi/include/ricemath_outdoorsound.h capi/include/ricemath_outdoor_sound_uncertain.h | LC_ALL=C sort > target/capi/declared.txt
diff -u target/capi/declared.txt target/capi/exported.txt

step "C library: header is valid C99 and C++11"
require_tool cc
require_tool c++
printf '#include "ricemath_outdoorsound.h"\n' > target/capi/header.c
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include -c target/capi/header.c -o target/capi/header-c.o
c++ -x c++ -std=c++11 -Wall -Wextra -Werror -pedantic -I capi/include -c target/capi/header.c -o target/capi/header-cpp.o
printf '#include "ricemath_outdoor_sound_uncertain.h"\n' > target/capi/header_uncertain.c
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include -c target/capi/header_uncertain.c -o target/capi/header-uncertain-c.o
c++ -x c++ -std=c++11 -Wall -Wextra -Werror -pedantic -I capi/include -c target/capi/header_uncertain.c -o target/capi/header-uncertain-cpp.o

step "C library: C99 smoke test"
require_tool cc
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/tests/smoke.c target/release/libricemath_outdoor_sound_capi.a -ldl -lpthread -lm -o target/capi/smoke
target/capi/smoke

step "C library: C99 test of the measured _u and _f32_u exports"
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/tests/measured.c target/release/libricemath_outdoor_sound_capi.a -ldl -lpthread -lm -o target/capi/measured
target/capi/measured

step "C library: C99 tests of the _propagate exports and the shared measured types"
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/tests/uncertain_propagate.c target/release/libricemath_outdoor_sound_capi.a -ldl -lpthread -lm -o target/capi/uncertain_propagate
target/capi/uncertain_propagate
for order in -DORDER_FIRST_PLAIN -DORDER_SECOND_FIRST; do
  cc -std=c99 -Wall -Wextra -Werror -pedantic "$order" -I capi/include capi/tests/uncertain_layout.c -o target/capi/uncertain_layout
  c++ -x c++ -std=c++11 -Wall -Wextra -Werror -pedantic "$order" -I capi/include capi/tests/uncertain_layout.c -o target/capi/uncertain_layout
done

step "C library: example of docs/c-api.md, static and shared library, output as in the document"
require_tool cc
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/examples/example.c \
  target/release/libricemath_outdoor_sound_capi.a -ldl -lpthread -lm -o target/capi/example-static
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/examples/example.c \
  -L target/release -lricemath_outdoor_sound_capi -Wl,-rpath,"$PWD/target/release" -o target/capi/example-shared
awk '
  $0 == "<!-- expected output of capi/examples/example.c -->" { marked = 1; next }
  marked && $0 == "```text" { printing = 1; next }
  printing && $0 == "```" { exit }
  printing { print }
' docs/c-api.md > target/capi/example-expected.txt
test -s target/capi/example-expected.txt
target/capi/example-static > target/capi/example-static.txt
target/capi/example-shared > target/capi/example-shared.txt
diff -u target/capi/example-expected.txt target/capi/example-static.txt
diff -u target/capi/example-expected.txt target/capi/example-shared.txt

step "C library: measured example of docs/c-api.md, output as in the document"
cc -std=c99 -Wall -Wextra -Werror -pedantic -I capi/include capi/examples/measured.c \
  target/release/libricemath_outdoor_sound_capi.a -ldl -lpthread -lm -o target/capi/measured-example
awk '
  $0 == "<!-- expected output of capi/examples/measured.c -->" { marked = 1; next }
  marked && $0 == "```text" { printing = 1; next }
  printing && $0 == "```" { exit }
  printing { print }
' docs/c-api.md > target/capi/measured-expected.txt
test -s target/capi/measured-expected.txt
target/capi/measured-example > target/capi/measured-actual.txt
diff -u target/capi/measured-expected.txt target/capi/measured-actual.txt

step "Java: Java 22 FFM binding, strict lint, header coverage, replay, errors and four threads"
require_tool javac
require_tool java
require_tool javadoc
mkdir -p target/java/classes target/java/javadoc
javac --release 22 -Xlint:all -Werror -d target/java/classes \
  java/src/main/java/com/ricemath/outdoorsound/*.java java/src/test/java/com/ricemath/outdoorsound/*.java
JAVA_LIB="$PWD/target/release/libricemath_outdoor_sound_capi.so"
java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$JAVA_LIB" \
  -cp target/java/classes com.ricemath.outdoorsound.BindingTest
java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$JAVA_LIB" \
  -cp target/java/classes com.ricemath.outdoorsound.LoaderTest
java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$JAVA_LIB" \
  -cp target/java/classes com.ricemath.outdoorsound.PropagateTest
java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$JAVA_LIB" \
  -cp target/java/classes com.ricemath.outdoorsound.OverloadTest
java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$JAVA_LIB" \
  -cp target/java/classes com.ricemath.outdoorsound.MeasuredExample
javadoc --release 22 -quiet -Werror -Xdoclint:all -d target/java/javadoc \
  java/src/main/java/com/ricemath/outdoorsound/*.java

step "Java: Maven metadata and replay from the jar without library overrides"
require_tool jar
java -cp target/java/classes com.ricemath.outdoorsound.LoaderTest metadata
JAVA_ARCH=$(uname -m)
case "$JAVA_ARCH" in amd64) JAVA_ARCH=x86_64 ;; arm64) JAVA_ARCH=aarch64 ;; esac
mkdir -p "target/java/resources/native/linux-$JAVA_ARCH" target/java/library-classes
cp "$JAVA_LIB" "target/java/resources/native/linux-$JAVA_ARCH/"
javac --release 22 -Xlint:all -Werror -d target/java/library-classes java/src/main/java/com/ricemath/outdoorsound/*.java
jar --create --file target/java/ricemath-outdoor-sound.jar -C target/java/library-classes . -C target/java/resources .
mkdir -p target/java/jar-tests
javac --release 22 -Xlint:all -Werror -cp target/java/ricemath-outdoor-sound.jar \
  -d target/java/jar-tests java/src/test/java/com/ricemath/outdoorsound/*.java
env -u RICEMATH_OUTDOOR_SOUND_LIB -u LD_LIBRARY_PATH -u DYLD_LIBRARY_PATH \
  -u JAVA_TOOL_OPTIONS -u JDK_JAVA_OPTIONS -u _JAVA_OPTIONS \
  java --enable-native-access=ALL-UNNAMED -Djava.library.path= \
  -cp target/java/ricemath-outdoor-sound.jar:target/java/jar-tests com.ricemath.outdoorsound.BindingTest


step "WebAssembly: module builds; types check and fixture replay under Node, same bits as the native build"
require_tool node
require_target wasm32-unknown-unknown
cargo build --offline --locked $J --release --target wasm32-unknown-unknown -p ricemath-outdoor-sound-wasm
mkdir -p target/wasm
cp target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm target/wasm/
node wasm/tests/check-types.mjs
cargo run --offline --locked $J --quiet -p ricemath-outdoor-sound-wasm --example fixture_results > target/wasm/fixture_results.tsv
node wasm/tests/replay.mjs target/wasm/fixture_results.tsv
node --test wasm/tests/readme.mjs
node --test wasm/tests/examples-installed.mjs
node wasm/tests/uncertain.mjs target/wasm/ricemath_outdoor_sound_wasm.wasm

step "WebAssembly: example of docs/wasm.md, output as in the document"
require_tool node
node wasm/js/example.mjs target/wasm/ricemath_outdoor_sound_wasm.wasm > target/wasm/example-actual.txt
awk '
  $0 == "<!-- expected output of wasm/js/example.mjs -->" { marked = 1; next }
  marked && $0 == "```text" { printing = 1; next }
  printing && $0 == "```" { exit }
  printing { print }
' docs/wasm.md > target/wasm/example-expected.txt
test -s target/wasm/example-expected.txt
diff -u target/wasm/example-expected.txt target/wasm/example-actual.txt

step "Fortran: fpm build, fixture replay, error tests and the README example (fortran/)"
require_tool gfortran
require_tool fpm
cargo build --offline --locked $J --release -p ricemath-outdoor-sound-capi
rm -rf target/fortran
mkdir -p target/fortran/lib target/fortran/package
# The static library alone, so the programs need no library path when they run.
cp target/release/libricemath_outdoor_sound_capi.a target/fortran/lib/
cp -R fortran/. target/fortran/package/
rm -rf target/fortran/package/build
cargo run --offline --locked $J --quiet -p ricemath-outdoor-sound-wasm --example fixture_results > target/fortran/fixture_results.tsv
(
  cd target/fortran/package
  export LIBRARY_PATH="$OLDPWD/target/fortran/lib"
  export RICEMATH_OUTDOOR_SOUND_RESULTS="$OLDPWD/target/fortran/fixture_results.tsv"
  export RICEMATH_OUTDOOR_SOUND_REFERENCE="$OLDPWD/tests/data/uncertain_reference.tsv"
  flags="-std=f2018 -Wall -Wextra -Werror -fcheck=all"
  fpm test --flag "$flags"
  fpm run --flag "$flags" --example traffic > ../example-actual.txt
)
awk '
  $0 == "<!-- expected output of fortran/example/traffic.f90 -->" { marked = 1; next }
  marked && $0 == "```text" { printing = 1; next }
  printing && $0 == "```" { exit }
  printing { print }
' fortran/README.md > target/fortran/example-expected.txt
test -s target/fortran/example-expected.txt
diff -u target/fortran/example-expected.txt target/fortran/example-actual.txt

PATH="$PATH:$HOME/perl5/bin"
export PERL5LIB="$HOME/perl5/lib/perl5${PERL5LIB:+:$PERL5LIB}"

step "Perl: perl -c and podchecker (perl/)"
require_tool perl
require_tool podchecker
mapfile -d '' perl_files < <(/usr/bin/find perl -type f \( -name '*.pm' -o -name '*.t' -o -name '*.pl' -o -name Makefile.PL \) -print0)
for f in "${perl_files[@]}"; do
  perl -Iperl/lib -c "$f"
  if [[ "$f" == *.pm ]]; then
    pod_output=$(podchecker -warnings -warnings "$f" 2>&1) || fail "$pod_output"
    if [[ "$pod_output" == *'*** ERROR'* || "$pod_output" == *'*** WARNING'* ]]; then
      fail "$pod_output"
    fi
  fi
done

step "Perl: perlcritic severity 3 with perl/.perlcriticrc"
# Validate exceptions independently of perlcritic's installed policies.
perl -e '
  for my $file (@ARGV) {
    open my $input, "<", $file or die "$file: $!\n";
    while (<$input>) {
      next unless /##\s*no\s+critic\b/;
      /## no critic \([A-Za-z]\w*(?:::\w+)+(?:[ ,]+[A-Za-z]\w*(?:::\w+)+)*\) -- \S/
        or die "$file:$.: lint exception requires named policies and a reason\n";
    }
    close $input or die "$file: $!\n";
  }
' "${perl_files[@]}"
require_tool perlcritic
perlcritic --profile perl/.perlcriticrc "${perl_files[@]}"

step "Perl: perltidy -st shows no change"
require_tool perltidy
for f in "${perl_files[@]}"; do
  perltidy --profile=perl/.perltidyrc -st "$f" | diff -u "$f" -
done

step "Perl: tests under prove"
require_tool prove
perl -MFFI::Platypus -e 'FFI::Platypus->VERSION("2.00")' || fail "required Perl module FFI::Platypus 2.00 is not installed"
perl -MTest2::V0 -e1 || fail "required Perl module Test2::V0 is not installed"
cargo build --offline --locked $J --release -p ricemath-outdoor-sound-capi
mkdir -p target/perl
cargo run --offline --locked $J --quiet -p ricemath-outdoor-sound-wasm --example fixture_results > target/perl/fixture_results.tsv
perl_library_name=$(perl -Iperl/lib -MMath::RiceMath::OutdoorSound -e 'print((Math::RiceMath::OutdoorSound::library_names($^O))[0])')
export RICEMATH_OUTDOOR_SOUND_LIB="$PWD/target/release/$perl_library_name"
RICEMATH_OUTDOOR_SOUND_RESULTS="$PWD/target/perl/fixture_results.tsv" prove -I perl/lib -r perl/t

step "Perl: standalone CPAN tarball"
repo_root="$PWD"
require_tool make
require_tool tar
perl_dist_build=$(mktemp -d)
perl_dist_unpack=$(mktemp -d)
cp -R perl/. "$perl_dist_build/"
(
  cd "$perl_dist_build"
  perl Makefile.PL
  make distcheck
  make dist
)
tar -xzf "$perl_dist_build/Math-RiceMath-OutdoorSound-v0.1.2.tar.gz" -C "$perl_dist_unpack"
(
  cd "$perl_dist_unpack/Math-RiceMath-OutdoorSound-v0.1.2"
  perl Makefile.PL
  make
  # Run 1: no C library. The unpacked copy sits outside the repository, so no fallback finds target/release.
  echo "Perl CPAN tarball: make test with no C library"
  env -u RICEMATH_OUTDOOR_SOUND_RESULTS -u RICEMATH_OUTDOOR_SOUND_LIB make test
  # Run 2: with the C library of target/release.
  echo "Perl CPAN tarball: make test with the C library of target/release"
  env -u RICEMATH_OUTDOOR_SOUND_RESULTS RICEMATH_OUTDOOR_SOUND_LIB="$repo_root/target/release/$perl_library_name" make test
)

JS_TOOLS="${RICEMATH_JS_TOOLS:-$HOME/.local/share/ricemath-js-tools}"; PATH="$JS_TOOLS/node_modules/.bin:$PATH"

excel_started=$SECONDS
# A file that a later Excel row adds, not a missing tool or target.
skip_excel_part() { printf '%s: %s does not exist yet\n' SKIPPED "$1"; }

step "Excel: functions.json matches the JSDoc"
if [ -f excel/tools/addin.mjs ]; then
  require_tool node
  node excel/tools/addin.mjs functions-json --check
else
  skip_excel_part excel/tools/addin.mjs
fi

step "Excel: tsc --strict --noEmit"
require_tool tsc
tsc -p excel/tsconfig.json --noEmit
if [ -d "$JS_TOOLS/node_modules/@types/node" ]; then
  tsc --noEmit --target ES2022 --module NodeNext --moduleResolution NodeNext --strict \
    --erasableSyntaxOnly --rewriteRelativeImportExtensions --verbatimModuleSyntax \
    --noUncheckedIndexedAccess --skipLibCheck \
    --types node --typeRoots "$JS_TOOLS/node_modules/@types" excel/tests/*.test.ts
else
  fail "required package @types/node is not installed under $JS_TOOLS"
fi

step "Excel: eslint (typescript-eslint strict) and prettier --check"
require_tool eslint
require_tool prettier
[ -d "$JS_TOOLS/node_modules/typescript-eslint" ] || fail "required package typescript-eslint is not installed under $JS_TOOLS"
eslint --config excel/eslint.config.mjs --max-warnings 0 excel/src excel/tests
prettier --config excel/package.json --check excel
if grep -rnE 'eslint-disable' excel --include='*.ts' --include='*.mjs' --exclude-dir=node_modules \
  | grep -vE 'eslint-disable-next-line [@A-Za-z0-9/_-]+ -- .+'; then
  fail "eslint-disable needs a rule and ' -- <reason>' (lines above)"
fi

step "Excel: manifest check"
if [ -f excel/manifest.xml ]; then
  require_tool node
  node excel/tools/addin.mjs check-manifest
else
  skip_excel_part excel/manifest.xml
fi

step "Excel: custom functions under Node over the wasm module"
require_tool node
test -f target/wasm/ricemath_outdoor_sound_wasm.wasm || fail "required target target/wasm/ricemath_outdoor_sound_wasm.wasm is missing"
RICEMATH_OUTDOOR_SOUND_WASM="$PWD/target/wasm/ricemath_outdoor_sound_wasm.wasm" \
  RICEMATH_OUTDOOR_SOUND_RESULTS="$PWD/target/wasm/fixture_results.tsv" \
  node --experimental-strip-types --test excel/tests/*.test.ts

step "Excel: add-in build"
if [ -f excel/tools/addin.mjs ]; then
  require_tool tsc
  node excel/tools/addin.mjs build target/excel/dist
else
  skip_excel_part excel/tools/addin.mjs
fi
echo "Excel steps: $((SECONDS - excel_started)) s"

xll_started=$SECONDS
XLL_CC=x86_64-w64-mingw32-gcc
XLL_TARGET=x86_64-pc-windows-gnu
require_tool "$XLL_CC"
require_tool wine
require_target "$XLL_TARGET"
XLL_FLAGS="-std=c11 -O2 -Wall -Wextra -Wpedantic -Werror -Wconversion -Wsign-conversion -Wshadow -Wstrict-prototypes -Wmissing-prototypes -Wcast-qual -Wcast-align -Wformat=2 -Wundef -Wnull-dereference -Wdouble-promotion -Wvla -Icapi/include -Iexcel-xll/src"
XLL_LIB="target/$XLL_TARGET/release/libricemath_outdoor_sound_capi.a"

step "XLL: capi static library (windows-gnu)"
cargo build --offline --locked $J --release --target "$XLL_TARGET" -p ricemath-outdoor-sound-capi

step "XLL: cross build with -Werror"
mkdir -p target/xll
NATIVE=$(cargo rustc --offline --locked --release --target "$XLL_TARGET" -p ricemath-outdoor-sound-capi --crate-type staticlib -- --print native-static-libs 2>&1 | sed -n 's/.*native-static-libs: //p' | tail -n 1 || true)
[ -n "$NATIVE" ] || NATIVE="-lkernel32 -ladvapi32 -lntdll -luserenv -lws2_32 -lbcrypt"
$XLL_CC $XLL_FLAGS -shared -static-libgcc excel-xll/src/xll.c "$XLL_LIB" $NATIVE -o target/xll/ricemath_outdoorsound.xll
$XLL_CC $XLL_FLAGS -static-libgcc excel-xll/tests/harness.c "$XLL_LIB" $NATIVE -o target/xll/harness.exe

step "XLL: clang-tidy and cppcheck"
MINGW_INC=/usr/x86_64-w64-mingw32/include
clang-tidy --config-file=excel-xll/.clang-tidy --quiet excel-xll/src/xll.c excel-xll/tests/harness.c -- -std=c11 --target=x86_64-w64-mingw32 -isystem "$MINGW_INC" -Icapi/include -Iexcel-xll/src
cppcheck --platform=win64 --enable=warning,style,performance,portability --error-exitcode=1 --inline-suppr --std=c11 --quiet -D_WIN64 -Icapi/include -Iexcel-xll/src excel-xll/src/xll.c excel-xll/tests/harness.c

step "XLL: UDF harness under wine"
cargo run --offline --locked $J --quiet -p ricemath-outdoor-sound-wasm --example fixture_results > target/xll/fixture_results.tsv
mkdir -p target/xll/wine target/xll/tmp
env -u WAYLAND_DISPLAY -u DISPLAY XDG_RUNTIME_DIR="$PWD/target/xll/tmp" TMPDIR="$PWD/target/xll/tmp" WINEPREFIX="$PWD/target/xll/wine" WINEDEBUG=-all WINEDLLOVERRIDES="mscoree,mshtml=" \
  wine target/xll/harness.exe target/xll/ricemath_outdoorsound.xll target/xll/fixture_results.tsv tests/fixtures
echo "XLL steps: $((SECONDS - xll_started)) s"

step "R: package builds against the C library; testthat tests replay the native results (r/)"
require_tool R
require_tool Rscript
Rscript -e 'if (!requireNamespace("testthat", quietly = TRUE)) quit(status = 1)' || fail "required R package testthat is not installed"
cargo build --offline --locked $J --release -p ricemath-outdoor-sound-capi
mkdir -p target/r/lib
cargo run --offline --locked $J --quiet -p ricemath-outdoor-sound-wasm --example fixture_results > target/r/fixture_results.tsv
r_build=$(mktemp -d)
cp -R r/. "$r_build/"
rm -f "$r_build"/src/*.o "$r_build"/src/*.so
PKG_CPPFLAGS="-I$PWD/capi/include" PKG_LIBS="$PWD/target/release/libricemath_outdoor_sound_capi.a -ldl -lpthread -lm" \
  R CMD INSTALL --no-docs --library=target/r/lib "$r_build"
R_LIBS="$PWD/target/r/lib" RICEMATH_OUTDOOR_SOUND_RESULTS="$PWD/target/r/fixture_results.tsv" \
  Rscript -e 'library(testthat); library(ricemathoutdoorsound); test_dir("r/tests/testthat", reporter = "summary", stop_on_failure = TRUE)'

step "C# binding: build, format and tests (no package source)"
cargo build --offline --locked $J --release -p ricemath-outdoor-sound-capi
dotnet build csharp/tests/RiceMath.OutdoorSound.Tests.csproj -c Release --nologo -o target/csharp/out
dotnet format csharp/tests/RiceMath.OutdoorSound.Tests.csproj --verify-no-changes --no-restore
RICEMATH_OUTDOOR_SOUND_LIB="$PWD/target/release/libricemath_outdoor_sound_capi.so" dotnet target/csharp/out/RiceMath.OutdoorSound.Tests.dll

step "C# package: pack for this platform, then replay against the package from the local folder"
case "$(uname -m)" in
  x86_64) csharp_rid=linux-x64 ;;
  aarch64|arm64) csharp_rid=linux-arm64 ;;
  *) fail "no C# runtime identifier for $(uname -m)" ;;
esac
cargo_version=$(sed -n 's/^version = "\(.*\)"$/\1/p' Cargo.toml | head -n 1)
rm -rf target/csharp/stage target/csharp/pack target/csharp/pkgs target/csharp/package-out
mkdir -p "target/csharp/stage/runtimes/$csharp_rid/native" target/csharp/pack
cp target/release/libricemath_outdoor_sound_capi.so "target/csharp/stage/runtimes/$csharp_rid/native/"
dotnet pack csharp/src/RiceMath.OutdoorSound.csproj -c Release --nologo -p:NativeStage="$PWD/target/csharp/stage" -o target/csharp/pack
package_file="target/csharp/pack/RiceMath.OutdoorSound.${cargo_version}.nupkg"
test -f "$package_file" || fail "the package version is not the Cargo.toml version $cargo_version"
python3 -I - "$package_file" "$cargo_version" "$csharp_rid" <<'PYTHON'
import re
import sys
import zipfile

path, version, rid = sys.argv[1:4]
archive = zipfile.ZipFile(path)
names = archive.namelist()
spec = archive.read([n for n in names if n.endswith(".nuspec")][0]).decode("utf-8")


def field(tag):
    match = re.search(r"<%s(?: [^>]*)?>(.*?)</%s>" % (tag, tag), spec, re.S)
    return match.group(1) if match else None


assert field("id") == "RiceMath.OutdoorSound", "package id"
assert field("version") == version, "package version is not the version of Cargo.toml"
assert field("license") == "MIT", "package licence expression"
assert field("readme") == "README.md" and "README.md" in names, "package readme"
assert (field("projectUrl") or "").rstrip("/") == "https://ricemath.com", "package project url"
assert re.search(r'<repository [^>]*url="https://github.com/ricemath/', spec), "package repository url"
assert "<dependency " not in spec, "package must list no dependency"
assert "runtimes/%s/native/libricemath_outdoor_sound_capi.so" % rid in names, "package native library"
assert "lib/net10.0/RiceMath.OutdoorSound.xml" in names, "package XML documentation"
PYTHON
python3 -I <<'PYTHON'
import re

text = open(".github/workflows/nuget.yml", encoding="utf-8").read()
assert "tags: ['v*']" in text and text.count("tags:") == 1, "nuget.yml: only a v* tag starts a publish"
assert "if: github.ref_type == 'tag' && startsWith(github.ref_name, 'v')" in text, "nuget.yml: publish job needs a v tag"
assert "environment: nuget" in text, "nuget.yml: publish uses the environment nuget"
assert not re.search(r"uses:\s*ricemath/", text), "nuget.yml: no uses: line names a ricemath workflow"
assert not re.search(r"uses:\s*\S+\.ya?ml", text), "nuget.yml: no reusable workflow"
for line in text.splitlines():
    if re.match(r"\s*(?:-\s+)?uses:", line):
        assert re.search(r"@[0-9a-f]{40} # \S", line), "nuget.yml: action not pinned: " + line
PYTHON
env -u RICEMATH_OUTDOOR_SOUND_LIB NUGET_PACKAGES="$PWD/target/csharp/pkgs" \
  dotnet build csharp/package-tests/RiceMath.OutdoorSound.PackageTests.csproj -c Release --nologo \
    -p:PackageUnderTestVersion="$cargo_version" -p:RestoreSources="$PWD/target/csharp/pack" -o target/csharp/package-out
env -u RICEMATH_OUTDOOR_SOUND_LIB dotnet target/csharp/package-out/RiceMath.OutdoorSound.Tests.dll

step "MATLAB and Octave: build the gateway with mkoctfile --mex and run every test in Octave (matlab/)"
require_tool octave
require_tool mkoctfile
cargo build --offline --locked $J --release -p ricemath-outdoor-sound-capi
rm -rf target/matlab
mkdir -p target/matlab
cargo run --offline --locked $J --quiet -p ricemath-outdoor-sound-wasm --example fixture_results > target/matlab/fixture_results.tsv
mkoctfile --mex -Icapi/include -Imatlab/generated -o target/matlab/ricemath_outdoorsound_mex.mex \
  matlab/src/mex_core.c target/release/libricemath_outdoor_sound_capi.a -lpthread -ldl -lm
RICEMATH_OUTDOOR_SOUND_RESULTS="$PWD/target/matlab/fixture_results.tsv" octave --no-gui --norc --quiet --eval "
addpath('matlab/src', 'matlab/generated', 'matlab/pkg', 'matlab/tests', 'target/matlab');
failures = run_tests();
if failures ~= 0, error('matlab tests failed: %d', failures); end"

step "COBOL: compile every test of cobol/tests with cobc -x -Wall and run it against the C library"
require_tool cobc
cargo build --offline --locked $J --release -p ricemath-outdoor-sound-capi
rm -rf target/cobol
mkdir -p target/cobol
cargo run --offline --locked $J --quiet -p ricemath-outdoor-sound-wasm --example fixture_results > target/cobol/fixture_results.tsv
for cobol_test in cobol/tests/*.cob; do
  cobol_name=$(basename "$cobol_test" .cob)
  cobc -x -free -Wall -fstatic-call -I cobol/copy -A "-include cobol/include/rm_call.h" \
    -o "target/cobol/$cobol_name" "$cobol_test" target/release/libricemath_outdoor_sound_capi.a -lm -ldl -lpthread
  RICEMATH_OUTDOOR_SOUND_RESULTS="$PWD/target/cobol/fixture_results.tsv" "target/cobol/$cobol_name"
done
cobc -x -free -Wall -fstatic-call -I cobol/copy -A "-include cobol/include/rm_call.h" \
  -o target/cobol/functions cobol/example/functions.cob target/release/libricemath_outdoor_sound_capi.a -lm -ldl -lpthread
target/cobol/functions > target/cobol/functions.out
python3 -I tools/check_cobol_example.py target/cobol/functions.out

step "Kotlin package tests"
if [ -f kotlin/gate.sh ]; then bash kotlin/gate.sh; else echo "Kotlin: no kotlin/gate.sh, the package is in preparation"; fi

step "PHP package tests"
if [ -f php/gate.sh ]; then bash php/gate.sh; else echo "PHP: no php/gate.sh, the package is in preparation"; fi

step "Swift package tests"
if [ -f swift/gate.sh ]; then bash swift/gate.sh; else echo "Swift: no swift/gate.sh, the package is in preparation"; fi

step "Visual Basic package tests"
if [ -f vb/gate.sh ]; then bash vb/gate.sh; else echo "Visual Basic: no vb/gate.sh, the package is in preparation"; fi

printf '\nGATE GREEN\n'
