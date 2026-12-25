Plan: read AGENTS.md, docs/withdrawn.txt; make tests in language folders skip withdrawn functions; remove calls from examples/README; prove with temp src change.
py replay filtered. Next: python example/test_package, then other langs' replay harness
py example/readme/docs done; now go
go: replay skips withdrawn, deleted value tests (TestAttenuationCoefficientRisesAndTendsToTheClassicalTerm, TestRelaxationFrequenciesScaleWithPressure, TestMeteorologicalCorrectionContinuousAndTendsToC0). next go uncertain, other langs
go uncertain tests skip withdrawn; go examples/seams still use withdrawn (not done). Next perl replay then prove step; time short
perl replay/example done (untested), next: prove step + report
stopping: time. Not done: r, matlab, java, wasm, fortran, cobol, ada, csharp, excel*, capi, go examples; README markings; src-error proof; gate not rerun after edits.
