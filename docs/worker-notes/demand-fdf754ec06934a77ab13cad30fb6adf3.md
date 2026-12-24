Plan: remove scratch/.orig files if unreferenced, extend .gitignore, add tracked-file check step to tools/gate.sh.
- removed 3 files, gitignore, check script tools/check-tracked-files.py, gate step added; next: verify negative case, run gate
- lint fixed (asyncio git call, annotations); fail/pass cases verified; rerunning gate
