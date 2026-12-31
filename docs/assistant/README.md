# Assistant catalog

`functions.json` describes the 25 plain public functions of `pyrmathoutdoorsound`.
The package ships the same bytes as `pyrmathoutdoorsound/assistant.json`.
The `_f32` names are forms, rather than separate search results. Python accepts
uncertain arguments through these same functions; the Rust `_u` and `_propagate`
names are not Python functions and are therefore not listed as Python forms.

Descriptions, argument meanings and units follow `docs/pages/functions.md`.
Source keys follow `docs/bibliography/functions.toml`; `derivation` denotes a
repository derivation, and `definition` denotes a definition in that register.
A source key does not imply its paper was read: the bibliography records that
status, including the unresolved citation for the ground impedance model.
`whole_task` marks calls that directly answer a user's question with the supplied
inputs; intermediate geometry and reflection quantities are false.
Spreadsheet aliases use the existing `OUTDOORSOUND` namespace.

Complex arguments and results use objects with `re` and `im` fields. Five
withdrawn functions remain public in Python. Their summaries and notices mark
that status. Their examples record the documented `NoValueError` and reason,
without testing or restoring numeric values. The checker accepts this error only
for names in `docs/withdrawn.txt`, and rejects a value returned by such a name.

Run the checker with the Python interpreter of an installed wheel:

```sh
target/wheel-venv/bin/python tools/check_assistant.py pyrmathoutdoorsound --self-test
target/wheel-venv/bin/python tools/check_assistant.py pyrmathoutdoorsound
```

`--write` evaluates examples and updates both catalog copies. Rebuild the wheel
afterward to validate its resource. The 25 questions cover all seven groups;
the search algorithm is the supplied weighted word search. Improve descriptions
and aliases when a question misses its function in the first three results.
