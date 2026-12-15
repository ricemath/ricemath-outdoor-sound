Resolve the pending merge conflict in docs/perl.md while preserving both branches' documentation intent.
Read PLAN.md and repository provenance before inspecting the conflict and its surrounding sections.
Change only the conflicted document and this required progress note; leave Git metadata to the launcher.
Validate conflict removal and run the relevant repository checks available offline.
Resolved the install conflict: kept runtime requirements, CPAN/prebuilt instructions, and checkout build steps; removed the obsolete no-CPAN claim and duplicate heading. Next run page and Perl documentation checks.
Page validation reports an existing missing Languages line in go/README.md, outside this task. The Perl docs test needs a built C library; the full offline gate is running, and I will rerun the focused test with an explicit library path.
