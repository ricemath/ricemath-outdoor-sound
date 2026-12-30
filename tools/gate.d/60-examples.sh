# Gate step of OUTSOUND-LAST-POINTS-OF-THE-LIBRARY-RULES: run the examples of docs/pages/examples.md.
step "examples page: run each example and compare the output with the page"
python3 -I tools/check_examples.py
