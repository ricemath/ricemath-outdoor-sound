# Worker notes OUTSOUND-NPM-README-AND-DOCS

- Plan: rewrite the top of wasm/js/README.md (intro, Install, Example (Node), Example (browser)), add a Numbers and accuracy section and Documentation and Licence sections.
- wasm/tests/check-readme.mjs (run from check-types.mjs in the gate) needs the old headings and the per-function sections. I keep them and add the new headings, so both tests pass. readme.mjs checks the order of the new headings as a subsequence.
- New wasm/tests/readme.mjs runs the Node example in a temp folder with a copy of the package files.
- Then docs/wasm.md (Install from npm), README.md (npm line), tools/gate.sh (one call).
- 2026-12-18T05:09:56Z launcher: no commit for 60 s; 180 s elapsed. Files changed so far: README.md, docs/wasm.md, docs/worker-notes/commit-msg.txt, docs/worker-notes/demand-11aaf141e6ec4772bfe377fd8403ed6b.md, tools/gate.sh, wasm/js/README.md, wasm/tests/readme.mjs.
- 2026-12-18T05:10:56Z launcher: no commit for 60 s; 240 s elapsed. Files changed so far: README.md, docs/wasm.md, docs/worker-notes/commit-msg.txt, docs/worker-notes/demand-11aaf141e6ec4772bfe377fd8403ed6b.md, tools/gate.sh, wasm/js/README.md, wasm/tests/readme.mjs.
- 2026-12-18T05:11:57Z launcher: no commit for 60 s; 301 s elapsed. Files changed so far: README.md, docs/wasm.md, docs/worker-notes/commit-msg.txt, docs/worker-notes/demand-11aaf141e6ec4772bfe377fd8403ed6b.md, tools/gate.sh, wasm/js/README.md, wasm/tests/readme.mjs.
- 2026-12-18T05:12:57Z launcher: no commit for 60 s; 361 s elapsed. Files changed so far: README.md, docs/wasm.md, docs/worker-notes/commit-msg.txt, docs/worker-notes/demand-11aaf141e6ec4772bfe377fd8403ed6b.md, tools/gate.sh, wasm/js/README.md, wasm/tests/readme.mjs.
