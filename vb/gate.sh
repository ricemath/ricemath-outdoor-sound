#!/usr/bin/env bash
# Visual Basic: build the example and the tests over the C# assembly, run both, compare the page.
set -euo pipefail
command -v dotnet >/dev/null 2>&1 || { echo "SKIPPED: Visual Basic: dotnet is not installed, nothing was tested"; exit 0; }
cd "$(dirname "${BASH_SOURCE[0]}")/.."

cargo build --release --offline --locked -p ricemath-outdoor-sound-capi
lib="$PWD/target/release/libricemath_outdoor_sound_capi.so"
mkdir -p target/vb/nosrc
# The replay data is in tests/fixtures and tests/data: the C# step reads the same files.

for project in vb/example/Example.vbproj vb/tests/RiceMath.OutdoorSound.Vb.Tests.vbproj; do
  dotnet restore "$project" --nologo -p:RestoreSources="$PWD/target/vb/nosrc"
  dotnet build "$project" -c Release --nologo --no-restore -warnaserror
done

export RICEMATH_OUTDOOR_SOUND_LIB="$lib"
dotnet target/vb/bin/RiceMath.OutdoorSound.Vb.Tests/Release/net10.0/RiceMath.OutdoorSound.Vb.Tests.dll
dotnet target/vb/bin/RiceMath.OutdoorSound.Vb.Example/Release/net10.0/RiceMath.OutdoorSound.Vb.Example.dll > target/vb/example-actual.txt

# The example and its output come from the page; the page output must equal the program output.
python3 -I - vb/README.md target/vb/example-actual.txt <<'PYTHON'
import re, sys
page = open(sys.argv[1], encoding="utf-8").read()
actual = open(sys.argv[2], encoding="utf-8").read()
blocks = re.findall(r"```vb\n(.*?)```", page, re.S)
outputs = re.findall(r"Output:\n\n```text\n(.*?)```", page, re.S)
source = open("vb/example/Program.vb", encoding="utf-8").read()
assert blocks and blocks[0] == source, "the first vb block of the page is not vb/example/Program.vb"
assert outputs and outputs[0] == actual, "page output differs from the example output:\n" + actual
print("vb page example: output equal")
PYTHON
echo "Visual Basic: gate passed"
