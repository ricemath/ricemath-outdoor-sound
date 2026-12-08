# Worker notes: README for Rust users

- Plan: rewrite README.md in the ordered sections (name, intro, Install, Example, What you can calculate, tables, Citations and licence).
- Remove the status block that tells the publish state. No other language folder exists, so the README has no "Other languages" section.
- Add tests/readme_for_users.rs: heading order, forbidden strings, and a runnable copy of the README example (tests/doc_examples.rs does not exist).
- Then run the focused test and tools/gate.sh.
