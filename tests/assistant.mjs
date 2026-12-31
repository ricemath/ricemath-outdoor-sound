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
