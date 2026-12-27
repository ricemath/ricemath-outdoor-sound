#!/usr/bin/env bash
# Usage: stage_licences.sh
# Copies LICENSE-MIT and NOTICE of the repository root into python/, so that maturin puts them in
# the wheel (pyproject license-files). Stops, with no copy made, when one of them is missing in the root.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
for name in LICENSE-MIT NOTICE; do
  if [ ! -f "$root/$name" ]; then
    echo "stage_licences: $name is missing in the repository root" >&2
    exit 1
  fi
done
for name in LICENSE-MIT NOTICE; do
  cp "$root/$name" "$root/python/$name"
done
echo "stage_licences: LICENSE-MIT and NOTICE copied into python/"
