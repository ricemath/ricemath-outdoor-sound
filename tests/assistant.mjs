// Given the assistant catalog, check discovery, examples, rejection and the installed resource.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

const root = fileURLToPath(new URL('../', import.meta.url));
const python = process.env.ASSISTANT_PYTHON || `${root}target/wheel-venv/bin/python`;
function run(args) {
  const result = spawnSync(python, args, { cwd: root, encoding: 'utf8', timeout: 10000 });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stdout + result.stderr);
  return result.stdout;
}

test('given a missing function, wrong example or unmatched question, the checker names the fault', () => {
  assert.match(run(['tools/check_assistant.py', 'pyrmathoutdoorsound', '--self-test']), /assistant: good/);
});
test('given all questions and examples, their searches and stored results pass', () => {
  assert.match(run(['tools/check_assistant.py', 'pyrmathoutdoorsound']), /assistant: good/);
});
test('given the installed wheel, its assistant resource equals the documented catalog', () => {
  const data = run(['-c', 'from importlib.resources import files; import sys; sys.stdout.buffer.write(files("pyrmathoutdoorsound").joinpath("assistant.json").read_bytes())']);
  assert.equal(data, readFileSync(new URL('../docs/assistant/functions.json', import.meta.url), 'utf8'));
});

test('given complex fields and withdrawn functions, examples preserve fields and documented errors', () => {
  assert.match(run(['-c', `
import importlib.util
import json
from pathlib import Path
import pyrmathoutdoorsound as package
spec = importlib.util.spec_from_file_location("assistant_check", "tools/check_assistant.py")
check = importlib.util.module_from_spec(spec)
spec.loader.exec_module(check)
data = json.loads(Path(check.DATA).read_text())
entries = {e["function"]: e for e in data["functions"]}
assert check.simple(check.build(complex, {"re": 3.0, "im": -1.0})) == {"re": 3.0, "im": -1.0}
withdrawn = {line.split("\\t")[0] for line in Path("docs/withdrawn.txt").read_text().splitlines()}
assert len(withdrawn & entries.keys()) == 5
for name in withdrawn & entries.keys():
    entry = entries[name]
    assert "withdrawn" in entry["summary"]
    assert entry["example"]["result"]["error"] == "NoValueError"
    assert check.run(getattr(package, name), entry) == entry["example"]["result"]
for name in ("delany_bazley_impedance", "plane_wave_reflection_coefficient"):
    assert entries[name]["example"]["result"].keys() == {"re", "im"}
    assert [field["name"] for field in entries[name]["outputs"]] == ["re", "im"]
print("assistant: records and withdrawn errors checked")
`]), /records and withdrawn errors checked/);
});
