Gate failed in the Excel step: replay.test.ts "every wrapper f64 member has one custom function" listed `propagate` as a member with no Excel function.
Fix: wasm/js/outdoor-sound.js defines `propagate` non-enumerable (it is a generic entry, not one function); wasm/tests/check-types.mjs checks that.
Checked: Excel dispatch, docs and replay tests, wasm/tests/uncertain.mjs, check-types.mjs, replay.mjs all pass. Full tools/gate.sh not run here (offline, long).
tools/.scratch-wasm-prep.sh is an unused scratch file I could not delete (rm is forbidden); the owner can remove it.
