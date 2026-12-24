#!/bin/sh
mkdir -p target/wasm
cp target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm target/wasm/
cargo run --offline --locked --quiet -p ricemath-outdoor-sound-wasm --example fixture_results > target/wasm/fixture_results.tsv
RICEMATH_OUTDOOR_SOUND_WASM="$PWD/target/wasm/ricemath_outdoor_sound_wasm.wasm" RICEMATH_OUTDOOR_SOUND_RESULTS="$PWD/target/wasm/fixture_results.tsv" node --experimental-strip-types --test excel/tests/*.test.ts 2>&1 | grep -v "^ *ok" | head -60
