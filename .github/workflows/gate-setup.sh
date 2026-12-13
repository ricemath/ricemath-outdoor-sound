#!/usr/bin/env bash
# Install runner prerequisites before the offline gate.
set -euo pipefail
cd "$(dirname "$0")/../.."
sudo apt-get update
sudo apt-get install -y build-essential clang-tidy cppcheck
rustup target add thumbv7em-none-eabihf
sudo npm install --global typescript@5.9.3
python3 -m pip install --user --break-system-packages ruff==0.17.6 'maturin>=1.9,<2' pytest
cargo fetch --locked
cargo fetch --locked --manifest-path python/pyo3/Cargo.toml
if [ -f capi/Cargo.toml ]; then
  cargo fetch --locked --manifest-path capi/Cargo.toml
fi
