# Guidance for Claude in this repository

Read [AGENTS.md](AGENTS.md) first. It holds the source denylist, the fixture rule, the one-file-set-per-row
rule, the lint rule and the citation rule. They apply to every task here and override convenience.

Short form: never type a fixture value; never read Numerical Recipes, GSL or other GPL/LGPL code; do not
write code of the Python package `acoustics` from memory; never copy text or a table of a standard; a function row edits only its own module, test
and spec files; put a new file in a folder, never in the repository root; never weaken `tools/lint/` or the
lint tables; never write a citation locator you did not read; do not publish or push; keep `tools/gate.sh`
green (`GATE GREEN`).
