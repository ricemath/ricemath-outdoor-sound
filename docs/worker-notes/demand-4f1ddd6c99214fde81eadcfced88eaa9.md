Resolve the pending merge conflict in docs/perl.md while preserving both branches' documentation intent.
Read PLAN.md and repository provenance before inspecting the conflict and its surrounding sections.
Change only the conflicted document and this required progress note; leave Git metadata to the launcher.
Validate conflict removal and run the relevant repository checks available offline.
Resolved the install conflict: kept runtime requirements, CPAN/prebuilt instructions, and checkout build steps; removed the obsolete no-CPAN claim and duplicate heading. Next run page and Perl documentation checks.
Page validation reports an existing missing Languages line in go/README.md, outside this task. The Perl docs test needs a built C library; the full offline gate is running, and I will rerun the focused test with an explicit library path.
Built the C library offline and reran perl/t/20-docs.t with its explicit path: all 256 tests pass. Perl-only page validation, install-heading checks, preserved instruction checks, and git diff --check pass; the gate additionally reports existing lint issues outside task scope.
The full gate has passed its standard Rust tests and is progressing through no_std checks. Its earlier unrelated page/lint diagnostics remain; no out-of-scope files were edited to silence them. The merge resolution and focused Perl documentation tests are complete.
Gate progress: standard, no_std, SIMD, scalar-fallback tests, Rust documentation, and microcontroller build passed. The gate is now checking language bindings; the resolved document remains unchanged and free of conflict markers.
Gate progress: Python binding lint, build, and 90 tests passed; Go checks are running next. No further changes to the merge resolution are needed.
Final: docs/perl.md is resolved with both documentation intents preserved; all 256 focused Perl docs tests and Perl page validation pass. The full gate stopped at Go staticcheck because its cache is read-only, after reporting unrelated existing page/lint issues; GATE GREEN was not reached. Only docs/perl.md and this required note were authored; the launcher handles the commit.
