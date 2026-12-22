Implement the assigned Java jar packaging and Maven release workflow within the authorized paths.
Read the repository plan and rules; preserve the existing binding and platform matrix.
Start with loader/package checks, add packaging and metadata, then run the offline project gate.
No publication, remote changes, fixture edits, or dependency changes are planned.
Added loader regression checks first; Java compiles, but native artifacts must be built before exercising the intended regression. Existing matrix has five platforms, including Windows x86_64 only; preserve it exactly.
