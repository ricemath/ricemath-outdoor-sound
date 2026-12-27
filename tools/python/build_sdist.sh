#!/usr/bin/env bash
# Usage: build_sdist.sh OUT
# Builds the Python source package into OUT. The copies of the licence files in python/ (made for
# the wheel) are moved aside first: the root LICENSE-MIT, LICENSE-APACHE and NOTICE enter the source
# package once each, at its root. The copies are put back when the script exits.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
[ "$#" -eq 1 ] || { echo "usage: build_sdist.sh OUT" >&2; exit 2; }
mkdir -p "$1"
out="$(cd "$1" && pwd)"
hold="$(mktemp -d)"
names="LICENSE-MIT LICENSE-APACHE NOTICE"

restore() {
  for name in $names; do
    if [ -e "$hold/$name" ]; then
      mv "$hold/$name" "$root/python/$name"
    fi
  done
  rmdir "$hold"
}
trap restore EXIT

for name in $names; do
  if [ -e "$root/python/$name" ]; then
    mv "$root/python/$name" "$hold/$name"
  fi
done
(cd "$root/python" && "${MATURIN:-maturin}" sdist --out "$out")
