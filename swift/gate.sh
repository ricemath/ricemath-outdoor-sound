#!/usr/bin/env bash
# Swift gate: build the C library, check the generated files, run the XCTest tests and the
# example of the page. A missing swift is the only reason for SKIPPED; all other faults exit 1.
set -euo pipefail
command -v swift >/dev/null 2>&1 || { echo "SKIPPED: Swift: swift is not installed, nothing was tested"; exit 0; }
here=${BASH_SOURCE[0]}
case $here in */*) here=${here%/*} ;; *) here=. ;; esac
cd "$here/.."

fail() { printf 'swift gate: ERROR: %s\n' "$*" >&2; exit 1; }
step() { printf '\n== Swift: %s\n' "$*"; }

step "C library"
cargo build --release --offline --locked -p ricemath-outdoor-sound-capi
test -f target/release/libricemath_outdoor_sound_capi.so || fail "the C library was not built"

step "generated files agree with the C headers"
python3 -I tools/gen_swift.py --check

# The replay data is the data of the Java replay: tests/fixtures/values.tsv and values_f32.tsv.
# The tests read it from the repository; nothing is left by an earlier step.
lib="$PWD/target/release"
flags=(--package-path swift --scratch-path "$PWD/target/swift" -Xswiftc -warnings-as-errors
  -Xlinker -L -Xlinker "$lib" -Xlinker -rpath -Xlinker "$lib")
mkdir -p target/swift

step "tests"
status=0
output=$(swift test "${flags[@]}" 2>&1) || status=$?
printf '%s\n' "$output"
[ "$status" -eq 0 ] || fail "swift test failed with exit code $status"
summary=$(printf '%s\n' "$output" | grep -E '^[[:space:]]*Executed [0-9]+ tests?, with' | tail -n 1 || true)
[ -n "$summary" ] || fail "no XCTest line 'Executed N tests'"
count=$(printf '%s\n' "$summary" | sed -E 's/^[[:space:]]*Executed ([0-9]+) tests?.*/\1/')
[ "$count" -gt 0 ] || fail "no test was executed"
case $summary in *"with 0 failures"*) ;; *) fail "tests failed: $summary" ;; esac
if printf '%s\n' "$output" | grep -Eq 'skipped|XCTSkip'; then fail "a test was skipped"; fi
echo "Swift: $count tests executed"

step "example of the page"
swift build "${flags[@]}"
bin=$(swift build "${flags[@]}" --show-bin-path)
mkdir -p target/swift/page
awk '
  /^## Example$/ { mark = 1; next }
  mark && /^## / { exit }
  mark && !code && $0 == "```swift" { code = 1; next }
  mark && code == 1 && $0 == "```" { code = 2; next }
  code == 1 { print > "target/swift/page/example.swift" }
  mark && code == 2 && $0 == "```text" { out = 1; next }
  out == 1 && $0 == "```" { exit }
  out == 1 { print > "target/swift/page/expected.txt" }
' swift/README.md
test -s target/swift/page/example.swift || fail "the page has no Swift example"
test -s target/swift/page/expected.txt || fail "the page has no example output"
diff -u target/swift/page/example.swift swift/Sources/RiceMathOutdoorSoundExample/main.swift \
  || fail "the example of the page is not the example program"
"$bin/RiceMathOutdoorSoundExample" > target/swift/page/actual.txt
diff -u target/swift/page/expected.txt target/swift/page/actual.txt \
  || fail "the output of the example is not the output of the page"
echo "Swift: the example ran and its output agrees with the page"
