Implement the assigned Java jar packaging and Maven release workflow within the authorized paths.
Read the repository plan and rules; preserve the existing binding and platform matrix.
Start with loader/package checks, add packaging and metadata, then run the offline project gate.
No publication, remote changes, fixture edits, or dependency changes are planned.
Added loader regression checks first; Java compiles, but native artifacts must be built before exercising the intended regression. Existing matrix has five platforms, including Windows x86_64 only; preserve it exactly.
Implemented normalized jar resources, shutdown unloading/cleanup, Maven metadata and attached jars, five-runner native collection/replay, and tag-only Central publishing with secret and existing-version checks. Focused Java checks are running; next validate workflow structure and the full offline gate.
Focused tests caught two test issues: nested XML names hid missing project metadata, and spoofing os.arch initialized Java FFM before the loader. Corrected direct-child metadata validation and a loader-only unsupported-platform probe; added workflow matrix/publish/pinning regression tests.
Focused metadata and loader checks now pass, including native extraction cleanup after a child JVM exits. Workflow checks pass for the exact C-release matrix, full action pins, tag-only publishing, and combined-jar replay. Full gate is progressing through the existing language checks.
