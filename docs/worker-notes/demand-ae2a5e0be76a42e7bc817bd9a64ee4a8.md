Plan: read docs/uncertainty-scope.md, capi/src/lib.rs; add uncertain header + _propagate exports + C test in tests/.
Turn ~13: design done: capi/src/uncertain.rs + header + C test + gate edit
Done: capi/src/uncertain.rs exports, header, C tests + capi/tests/uncertain_c.rs pass. Next: gate.sh header check, clippy, docs.
Final: gate.sh updated, clippy/fmt clean, capi tests pass. Not run: full gate (tools missing/approval).
