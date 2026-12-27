#!/usr/bin/env bash
# Kotlin package gate: wrappers are current, tests pass, and the example of the page runs.
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."

command -v kotlinc >/dev/null 2>&1 || { echo "SKIPPED: Kotlin: kotlinc is not installed, nothing was tested"; exit 0; }
for tool in javac java python3 cargo; do
  command -v "$tool" >/dev/null 2>&1 || { echo "Kotlin: $tool is not installed" >&2; exit 1; }
done
KOTLIN_BIN=$(readlink -f "$(command -v kotlinc)")
STDLIB="$(dirname "$KOTLIN_BIN")/../lib/kotlin-stdlib.jar"
[ -f "$STDLIB" ] || { echo "Kotlin: kotlin-stdlib.jar is not in $(dirname "$KOTLIN_BIN")/../lib" >&2; exit 1; }
STDLIB=$(readlink -f "$STDLIB")

echo "Kotlin: generated files are current"
python3 -I tools/gen_kotlin.py --check

echo "Kotlin: build the C library"
cargo build --release --offline --locked -p ricemath-outdoor-sound-capi
LIB="$PWD/target/release/libricemath_outdoor_sound_capi.so"
[ -f "$LIB" ] || { echo "Kotlin: $LIB was not built" >&2; exit 1; }

# The replay data is in tests/fixtures; the Java step reads the same files.
OUT=target/kotlin
mkdir -p "$OUT/java" "$OUT/classes" "$OUT/test" "$OUT/example"
javac --release 22 -Xlint:all -Werror -d "$OUT/java" java/src/main/java/com/ricemath/outdoorsound/*.java
kotlinc -Werror -jvm-target 22 -cp "$OUT/java" -d "$OUT/classes" \
  kotlin/src/main/kotlin/com/ricemath/outdoorsound/kotlin/*.kt
kotlinc -Werror -jvm-target 22 -cp "$OUT/java:$OUT/classes" -d "$OUT/test" kotlin/src/test/kotlin/*.kt

run() {
  java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$LIB" \
    -cp "$OUT/java:$OUT/classes:$OUT/test:$STDLIB" "$@"
}
for name in coverage replay errors page; do
  echo "Kotlin: test $name"
  run TestMainKt "$name"
done

echo "Kotlin: example of the page"
python3 -I - "$OUT/example" <<'PY'
import re
import sys
from pathlib import Path

text = Path("kotlin/README.md").read_text(encoding="utf-8")
section = text.split("\n## Example", 1)[1].split("\n## ", 1)[0]
code = re.search(r"```kotlin\n(.*?)```", section, re.DOTALL)
output = re.search(r"Output:\n\n```text\n(.*?)```", section, re.DOTALL)
if not code or not output:
    sys.exit("Kotlin: the page has no example with its output")
Path(sys.argv[1], "Example.kt").write_text(code[1], encoding="utf-8")
Path(sys.argv[1], "expected.txt").write_text(output[1], encoding="utf-8")
PY
kotlinc -Werror -jvm-target 22 -cp "$OUT/java:$OUT/classes" -d "$OUT/example/classes" "$OUT/example/Example.kt"
java --enable-native-access=ALL-UNNAMED -Dricemath.outdoor-sound.lib="$LIB" \
  -cp "$OUT/java:$OUT/classes:$OUT/example/classes:$STDLIB" ExampleKt > "$OUT/example/actual.txt"
diff -u "$OUT/example/expected.txt" "$OUT/example/actual.txt"
echo "Kotlin: all checks passed"
