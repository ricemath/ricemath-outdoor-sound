# Language gate scripts stop with status 1 and name their tool when the tool is not installed.
# Each script runs with a PATH that holds only bash, dirname and readlink, so every tool is missing.
lang_tools_bin="$PWD/target/language-gate-tools/bin"
mkdir -p "$lang_tools_bin"
for lang_prog in bash dirname readlink; do
  ln -sf "$(command -v "$lang_prog")" "$lang_tools_bin/$lang_prog"
done

lang_red=0
lang_check() {
  local script=$1 tool=$2 out status=0
  out=$(PATH="$lang_tools_bin" "$lang_tools_bin/bash" "$script" 2>&1) || status=$?
  if [ "$status" -ne 1 ]; then
    echo "language gate tools: $script ended with status $status, expected 1" >&2
    lang_red=1
  fi
  if ! grep -Fxq "MISSING TOOL: $tool" <<<"$out"; then
    echo "language gate tools: $script does not print the line MISSING TOOL: $tool" >&2
    lang_red=1
  fi
}
lang_check kotlin/gate.sh kotlinc
lang_check php/gate.sh php
lang_check swift/gate.sh swift
lang_check vb/gate.sh dotnet

if grep -n 'S[K]IPPED' kotlin/gate.sh php/gate.sh swift/gate.sh vb/gate.sh >&2; then
  echo "language gate tools: a gate script still has a skipped check" >&2
  lang_red=1
fi

if [ "$lang_red" -ne 0 ]; then
  exit 1
fi
echo "language gate tools: the four language gate scripts stop on a missing tool"
