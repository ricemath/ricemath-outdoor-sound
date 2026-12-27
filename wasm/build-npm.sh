#!/usr/bin/env bash
# Build the WebAssembly module and fill wasm/js/ with the files of the npm package.
# Copied files are git-ignored: never commit a built .wasm.
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="$root/wasm/js"

cargo build --release --target wasm32-unknown-unknown --manifest-path "$root/wasm/Cargo.toml"
target_dir="${CARGO_TARGET_DIR:-$root/target}"
cp "$target_dir/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm" "$out/outdoor-sound.wasm"

for name in LICENSE-MIT LICENSE-APACHE NOTICE; do
  if [ "$name" = LICENSE-APACHE ] && [ -f "$root/docs/LICENSE-APACHE" ]; then
    # The licence file lives in docs/ (the launcher does not allow a new root file).
    cp "$root/docs/LICENSE-APACHE" "$out/$name"
  elif [ -f "$root/$name" ]; then
    cp "$root/$name" "$out/$name"
  else
    echo "build-npm.sh: missing $name" >&2
    exit 1
  fi
done
echo "build-npm.sh: wrote $out/outdoor-sound.wasm LICENSE-MIT LICENSE-APACHE NOTICE"
