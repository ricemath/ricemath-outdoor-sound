#!/usr/bin/env bash
# Usage: sdist_install_check.sh <folder with the .tar.gz> <results file>
# Installs the Python source package in a new virtual environment outside the repository, with no
# built C library, and runs the replay test and the thread test on it.
set -euo pipefail

[ "$#" -eq 2 ] || { echo "usage: $0 <folder with the .tar.gz> <results file>" >&2; exit 2; }
repo="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
sdist_dir="$(cd "$1" && pwd)"
results="$(cd "$(dirname "$2")" && pwd)/$(basename "$2")"
archive="$(find "$sdist_dir" -maxdepth 1 -name '*.tar.gz' | sort | head -n 1)"
[ -n "$archive" ] || { echo "no .tar.gz in $sdist_dir" >&2; exit 1; }

work="$(mktemp -d)"
cleanup() { python3 -I -c "import shutil, sys; shutil.rmtree(sys.argv[1], ignore_errors=True)" "$work"; }
trap cleanup EXIT
unset RICEMATH_OUTDOOR_SOUND_LIB PYTHONPATH
python3 -m venv --system-site-packages "$work/venv"
py="$work/venv/bin/python"
[ -x "$py" ] || py="$work/venv/Scripts/python.exe"

if "$py" -c "import maturin" 2>/dev/null; then
  "$py" -m pip install --quiet --no-deps --no-build-isolation "$archive"
else
  # maturin is only a program here: build the wheel from the unpacked archive.
  mkdir "$work/src" "$work/wheels"
  tar -xzf "$archive" -C "$work/src"
  root="$(find "$work/src" -mindepth 1 -maxdepth 1 -type d | head -n 1)"
  (cd "$root" && maturin build --release --offline --out "$work/wheels" --quiet)
  "$py" -m pip install --quiet --no-deps --no-index "$work"/wheels/*.whl
fi

site="$("$py" -c "import sysconfig; print(sysconfig.get_paths()['purelib'])")"
if [ -e "$site/pyrmathoutdoorsound/_lib" ]; then
  echo "the install holds _lib/: the source package must carry no built C library" >&2
  exit 1
fi
cd "$work"
"$py" -I -c "
import importlib.util, pathlib
spec = importlib.util.find_spec('pyrmathoutdoorsound._native_pyo3')
assert spec and spec.origin, 'module file not found'
assert pathlib.Path(spec.origin).is_file(), spec.origin
print('module file:', spec.origin)
"
RICEMATH_OUTDOOR_SOUND_RESULTS="$results" "$py" -m pytest -q -p no:cacheprovider \
  --import-mode=importlib --rootdir=. \
  "$repo/python/tests/test_replay.py" "$repo/python/tests/test_threads_four.py"
