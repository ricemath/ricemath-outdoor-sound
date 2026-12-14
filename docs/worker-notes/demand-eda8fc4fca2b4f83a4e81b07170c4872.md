I will document the existing pure Go API and add executable examples.
I will keep the change to the four task files plus this required work record.
I will first demonstrate the documentation tests fail, then add the examples and document.
I will run the focused Go checks and the repository gate without changing the plan or dependencies.
Added the document tests first; checking their expected failure before adding the document and examples.
Both document tests failed on the absent document as intended. Added all five examples, the API document and the exact README paragraph; running focused race tests next.
The focused race tests and full gate are running. The document covers all 25 function mappings, errors, units, fixture tolerances, FMA rounding and cross-build commands.
Lint found an unrestricted file-read helper and a slice capacity suggestion; changed the helper to a rooted read and preallocated the two outputs. Tool caches also need writable temporary directories.
The first focused run exposed Go comment grouping that skipped two example outputs; added blank lines before Output so all five examples are executable checks. Retesting the corrected examples and rooted document reader.
Adjusted the rooted file reader for Go 1.24 (Open plus ReadAll). Added exact line-number assertions for changed, missing and extra output. The gate has passed the Rust fixture replays and is continuing.
All five examples and three document tests now pass with the race detector; staticcheck and golangci-lint pass with writable cache paths. The Go addition is 204 lines, below the 400-line limit.
The temporary-copy mutation test rejected the changed saturation output and reported docs/go.md:203. Checking the README against the dependency head revealed a difference that needs comparison with the actual starting snapshot.
The git show output was shortened by the tool wrapper, so it was unsuitable for a byte comparison; using raw git blob content for the README check. The mutation proof passed and the gate is building its Python wheel.
README git diff confirms exactly the required paragraph and its blank separator, with no other changes. The first gate stopped at staticcheck because its default cache is read-only; rerunning the unchanged gate with writable temporary lint caches.
The exact README-only paragraph check passed. The second gate has passed the repeated Rust checks and rebuilt the Python wheel; waiting for Go and C checks with the writable lint caches.
The second gate passed Go formatting, vet, staticcheck, golangci-lint and the complete Go race suite; it is now cross-building the five target platforms before the C checks.
- 2026-12-14T21:42:19Z launcher: no commit for 60 s; 556 s elapsed. Files changed so far: README.md, docs/go.md, docs/worker-notes/demand-eda8fc4fca2b4f83a4e81b07170c4872.md, go/docs_test.go, go/example_test.go.
Finished: the unchanged project gate exited 0 with final line GATE GREEN using writable temporary lint caches. All five examples, three document tests, the changed-output mutation proof and exact README diff check passed; no publish or git write was performed.
