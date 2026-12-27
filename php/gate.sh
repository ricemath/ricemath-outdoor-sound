#!/usr/bin/env bash
# Gate of the PHP package: generated files, the C library, syntax, tests and the example of the page.
set -euo pipefail
script_dir="${BASH_SOURCE[0]%/*}"
[ "$script_dir" = "${BASH_SOURCE[0]}" ] && script_dir=.
cd "$script_dir/.."

command -v php >/dev/null 2>&1 || { echo "SKIPPED: PHP: php is not installed, nothing was tested"; exit 0; }

if ! php -r 'exit(PHP_VERSION_ID >= 80200 ? 0 : 1);'; then
  echo "PHP: version $(php -r 'echo PHP_VERSION;') is older than 8.2" >&2
  exit 1
fi
if ! php -d ffi.enable=1 -r 'exit(extension_loaded("ffi") ? 0 : 1);'; then
  echo "PHP: the extension ffi is not loaded" >&2
  exit 1
fi

echo "PHP: generated files are current"
python3 -I tools/gen_php.py --check

echo "PHP: build the C library"
nice -n 10 cargo build --release --offline --locked -j 2 -p ricemath-outdoor-sound-capi
PHP_LIB="$PWD/target/release/libricemath_outdoor_sound_capi.so"
test -f "$PHP_LIB"

# The replay data is the committed data of the Java step (tests/fixtures/values.tsv and
# values_f32.tsv). No command of that step writes it, so nothing is made here.
mkdir -p target/php

echo "PHP: syntax of each file"
while IFS= read -r file; do
  php -l "$file" >/dev/null
done < <(find php -name '*.php' | sort)

export RICEMATH_OUTDOOR_SOUND_LIB="$PHP_LIB"
for test in coverage errors loader replay page; do
  echo "PHP: test $test"
  php -d ffi.enable=1 -d error_reporting=-1 "php/tests/${test}_test.php"
done
echo "PHP: gate passed"
