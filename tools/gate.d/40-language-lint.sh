# Shared lint entry point and its isolated selection and failure tests.
step "language lint: isolated regression tests"
node --test tests/lint-script.test.mjs
step "language lint: every language other than Rust and Python"
sh tools/lint.sh --all
