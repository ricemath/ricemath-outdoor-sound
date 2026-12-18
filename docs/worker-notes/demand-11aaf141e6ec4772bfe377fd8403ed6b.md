# Worker notes OUTSOUND-NPM-README-AND-DOCS

- Plan: rewrite the top of wasm/js/README.md (intro, Install, Example (Node), Example (browser)), add a Numbers and accuracy section and Documentation and Licence sections.
- wasm/tests/check-readme.mjs (run from check-types.mjs in the gate) needs the old headings and the per-function sections. I keep them and add the new headings, so both tests pass. readme.mjs checks the order of the new headings as a subsequence.
- New wasm/tests/readme.mjs runs the Node example in a temp folder with a copy of the package files.
- Then docs/wasm.md (Install from npm), README.md (npm line), tools/gate.sh (one call).
