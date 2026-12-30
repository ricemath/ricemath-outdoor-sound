# Gate step of OUTSOUND-LAST-POINTS-OF-THE-LIBRARY-RULES: run the examples of docs/pages/examples.md.
step "examples page: run each example and compare the output with the page"
examples_dir="$(mktemp -d)"
for name in $(sed -n 's/^<!-- example: \([a-z_]*\) -->$/\1/p' docs/pages/examples.md); do
  cargo run -q --offline --example "$name" > "$examples_dir/$name.txt"
done
python3 -I tools/check_examples.py "$examples_dir"
