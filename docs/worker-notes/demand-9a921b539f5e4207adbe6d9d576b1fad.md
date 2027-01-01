# worker notes: OUTSOUND-LANGUAGE-GATE-SCRIPTS-STOP-ON-A-MISSING-TOOL
- Plan: replace SKIPPED lines in four gate scripts with a MISSING TOOL exit 1 check; add tools/gate.d/64-language-gate-tools.sh; fix swift/README.md line 51; add a CHANGELOG.d entry.
- Will run the new step alone with bash -c, not tools/gate.sh.
- Done: scripts, swift page, step 64 (passes alone, exit 0), changelog entry, no 'nothing was tested' left. Gate not run (per rules).
