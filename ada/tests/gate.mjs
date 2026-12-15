// Gate scenarios use isolated tool stubs to cover optional Ada tools offline.
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readFileSync, readdirSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { spawnSync } from 'node:child_process';
import test from 'node:test';

const source = readFileSync(new URL('../../tools/gate.sh', import.meta.url), 'utf8');
const start = source.indexOf('export ADA_BUILD_ROOT=');
const end = source.indexOf('# Ada gate end', start);
assert.ok(start > 0 && end > start);
const block = source.slice(start, end);
const tools = ['gprbuild', 'gnatformat', 'gnatcheck', 'gnatprove'];

function run(t, { missing, failure, aunit = true, testFailure = false } = {}) {
  mkdirSync('target/ada', { recursive: true });
  const root = mkdtempSync(resolve('target/ada/gate-test-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const bin = join(root, 'bin');
  mkdirSync(bin);
  mkdirSync(join(root, 'target/ada/bin'), { recursive: true });
  writeFileSync(join(root, 'Cargo.toml'), '[package]\nversion = "0.1.1"\n');
  writeFileSync(join(root, 'target/ada/bin/ada_tests'), `#!/bin/bash\nprintf "AUNIT: %s\\n" "$1"\nexit ${testFailure ? 9 : 0}\n`, { mode: 0o755 });
  for (const tool of ['nice', 'sed', 'head', 'timeout', 'mkdir']) symlinkSync(`/usr/bin/${tool}`, join(bin, tool));
  for (const tool of [...tools, 'gprls']) {
    if (tool === missing) continue;
    const probe = tool === 'gprls' ? `exit ${aunit ? 0 : 1}\n` : '';
    writeFileSync(join(bin, tool), `#!/bin/bash\n${probe}printf 'CALLED: ${tool} %s\\n' "$*"\nexit ${tool === failure ? 7 : 0}\n`, { mode: 0o755 });
  }
  return spawnSync('/bin/bash', ['-c', `set -euo pipefail\nstep() { :; }\n${block}\nprintf 'GATE GREEN\\n'`], {
    cwd: root, env: { PATH: bin }, encoding: 'utf8', timeout: 5000,
  });
}

test('Given no gprbuild, when Ada gate runs, then all five steps skip and end green', (t) => {
  const result = run(t, { missing: 'gprbuild' });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  assert.deepEqual(result.stdout.trim().split('\n'), [
    ...tools.map((tool) => `SKIPPED: ${tool}`), 'SKIPPED: AUnit', 'GATE GREEN',
  ]);
});
for (const tool of tools.slice(1)) {
  test(`Given no ${tool}, when Ada gate runs, then only that step skips`, (t) => {
    const result = run(t, { missing: tool });
    assert.equal(result.status, 0, result.stderr);
    assert.match(result.stdout, new RegExp(`SKIPPED: ${tool}`));
    assert.match(result.stdout, /AUNIT: 0\.1\.1/);
  });
}
for (const tool of tools) {
  test(`Given failing ${tool}, when Ada gate runs, then it fails`, (t) => {
    const result = run(t, { failure: tool });
    assert.equal(result.status, 7, result.stderr);
    assert.doesNotMatch(result.stdout, /GATE GREEN/);
  });
}
test('Given missing AUnit, when Ada gate runs, then tests skip', (t) => {
  const result = run(t, { aunit: false });
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /SKIPPED: AUnit/);
});
test('Given all Ada tools, when gate runs, then strict checks and AUnit run', (t) => {
  const result = run(t);
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /gprbuild -p -j2/);
  assert.match(result.stdout, /gnatformat --check/);
  assert.match(result.stdout, /gnatcheck .* -rules -from=ada\/gnatcheck.rules/);
  assert.match(result.stdout, /gnatprove .*--level=2 --mode=silver --warnings=error --checks-as-errors=on/);
  assert.match(result.stdout, /AUNIT: 0\.1\.1/);
});
test('Given gprbuild, when building Ada tests, then no file is left under ada', (t) => {
  if (spawnSync('gprbuild', ['--version']).error) return t.skip('gprbuild missing');
  const output = mkdtempSync(resolve('target/ada/clean-build-'));
  t.after(() => rmSync(output, { recursive: true, force: true }));
  for (const folder of ['obj', 'tests', 'bin']) mkdirSync(join(output, folder));
  const env = { ...process.env, ADA_BUILD_ROOT: output };
  if (spawnSync('gprls', ['-P', 'ada/tests.gpr', '-s'], { env }).status !== 0) return t.skip('AUnit missing');
  const before = readdirSync('ada', { recursive: true }).sort();
  const result = spawnSync('nice', ['-n', '10', 'gprbuild', '-p', '-j2', '-P', 'ada/tests.gpr'], {
    encoding: 'utf8', timeout: 30000, env,
  });
  assert.equal(result.status, 0, result.stdout + result.stderr);
  assert.deepEqual(readdirSync('ada', { recursive: true }).sort(), before);
});

test('Given Cargo version, when Alire metadata is read, then versions agree', () => {
  const cargo = readFileSync('Cargo.toml', 'utf8').match(/^version = "([^"]+)"/m)[1];
  const alire = readFileSync('ada/alire.toml', 'utf8');
  assert.equal(alire.match(/^version = "([^"]+)"/m)[1], cargo);
  assert.match(alire, /^name = "ricemath_outdoor_sound"$/m);
  assert.match(alire, /^licenses = "MIT OR Apache-2.0"$/m);
});

test('Given a failing AUnit test, when gate runs, then it fails', (t) => {
  const result = run(t, { testFailure: true });
  assert.equal(result.status, 9, result.stderr);
  assert.doesNotMatch(result.stdout, /GATE GREEN/);
});

test('Given the Ada crate, when units are counted, then the six-file budget holds', () => {
  const files = readdirSync('ada', { recursive: true, withFileTypes: true })
    .filter((entry) => entry.isFile())
    .map((entry) => join(entry.parentPath ?? entry.path, entry.name));
  const units = new Set(files.map((file) => file.replace(/\.ad[bs]$/, '.ada')));
  assert.ok(units.size <= 6, `Ada logical files: ${units.size}`);
});
