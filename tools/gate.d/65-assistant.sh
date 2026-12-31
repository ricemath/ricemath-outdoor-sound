# Check assistant search and examples with the installed Python wheel used by the Python step.
step "assistant: checker self-test, examples, search and installed package resource"
ruff check --config tools/lint/ruff.toml tools/check_assistant.py
env -u PYTHONPATH target/wheel-venv/bin/python tools/check_assistant.py pyrmathoutdoorsound --self-test
env -u PYTHONPATH target/wheel-venv/bin/python tools/check_assistant.py pyrmathoutdoorsound
env -u PYTHONPATH node --test tests/assistant.mjs
