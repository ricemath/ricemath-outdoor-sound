import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

const gate = fileURLToPath(new URL('../../tools/gate.sh', import.meta.url));
const tools = ['c++', 'cargo', 'clang-tidy', 'cppcheck', 'g++', 'gcc', 'node', 'ruff', 'rustup', 'tsc'];
const target = 'thumbv7em-none-eabihf';
const source = readFileSync(gate, 'utf8');

function sandbox(t) {
  const root = mkdtempSync(join(tmpdir(), 'gate-prerequisites-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  return root;
}

function runGate(t, { missing, targets = target, rustupFails = false, component } = {}) {
  const root = sandbox(t);
  const bin = join(root, 'bin');
  mkdirSync(bin);
  symlinkSync('/usr/bin/dirname', join(bin, 'dirname'));
  for (const tool of tools) {
    if (tool === missing) continue;
    let body = 'exit 0';
    if (tool === 'cargo') {
      body = component
        ? `if [ "$2" = --version ]; then\n  if [ "$1" = "${component}" ]; then exit 9; fi\n  exit 0\nfi\n`
        : '';
      body += 'echo "unexpected cargo invocation" >&2\nexit 73';
    }
    if (tool === 'rustup') body = rustupFails ? 'exit 9' : `printf '%s\\n' '${targets}'`;
    writeFileSync(join(bin, tool), `#!/bin/bash\n${body}\n`, { mode: 0o755 });
  }
  return spawnSync('/bin/bash', [gate], {
    env: { HOME: root, PATH: bin }, encoding: 'utf8', timeout: 5000,
  });
}

function rejected(result, message) {
  assert.ifError(result.error);
  assert.equal(result.status, 1, result.stdout + result.stderr);
  assert.ok(result.stderr.includes(`gate: ERROR: ${message}`), result.stderr);
  assert.doesNotMatch(result.stdout + result.stderr, /SKIPPED|GATE GREEN|unexpected cargo invocation/);
}

for (const tool of tools) {
  test(`missing required tool ${tool} fails before cargo`, (t) => {
    rejected(runGate(t, { missing: tool }), `required tool ${tool} is not installed`);
  });
}
test('missing required Rust target fails before cargo', (t) => {
  rejected(runGate(t, { targets: 'x86_64-unknown-linux-gnu' }),
    `required Rust target ${target} is not installed (rustup target add ${target})`);
});
test('rustup failure is reported before cargo', (t) => {
  rejected(runGate(t, { rustupFails: true }), 'cannot list installed Rust targets');
});
for (const component of ['fmt', 'clippy']) {
  test(`missing ${component} component fails in prerequisites`, (t) => {
    rejected(runGate(t, { component }), `required Rust component ${component === 'fmt' ? 'rustfmt' : 'clippy'} is not installed`);
  });
}

function checkWorkflow(t, contents) {
  const root = sandbox(t);
  if (contents !== undefined) {
    mkdirSync(join(root, '.github/workflows'), { recursive: true });
    writeFileSync(join(root, '.github/workflows/ci.yml'), contents);
  }
  const title = 'step "workflow actions are pinned by full commit hash"';
  const start = source.indexOf(title);
  assert.ok(start >= 0, 'workflow pin check exists');
  const end = source.indexOf('\nstep ', start + title.length);
  assert.ok(end > start, 'workflow pin check has a following step');
  return spawnSync('/bin/bash', ['-c', `set -euo pipefail\nstep() { :; }\n${source.slice(start, end)}`], {
    cwd: root, encoding: 'utf8', timeout: 5000,
  });
}
for (const contents of [undefined, '', '    - uses: actions/checkout@0123456789abcdef0123456789abcdef01234567 # v4\n',
  '      uses: owner/repo/path@0123456789ABCDEF0123456789ABCDEF01234567 # v1\n']) {
  test(`workflow pin check accepts ${contents === undefined ? 'absent directory' : JSON.stringify(contents)}`, (t) => {
    const result = checkWorkflow(t, contents);
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stderr);
  });
}
for (const contents of ['    - uses: actions/checkout@v4\n',
  '      uses: actions/checkout@0123456789abcdef0123456789abcdef01234567\n']) {
  test(`workflow pin check rejects ${JSON.stringify(contents)}`, (t) => {
    const result = checkWorkflow(t, contents);
    assert.ifError(result.error);
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stderr, /gate: ERROR:.*ci.yml.*uses:/);
  });
}
test('lint and microcontroller steps have no optional prerequisite paths', () => {
  assert.doesNotMatch(source, /\bhave\b/);
  assert.doesNotMatch(source, /SKIPPED:.*(?:installed|target)/);
  assert.match(source, /cargo build --offline --locked \$J --no-default-features --target thumbv7em-none-eabihf/);
  for (const line of source.split('\n').filter((line) => line.includes('SKIPPED:'))) {
    assert.match(line, /SKIPPED: no C files/);
  }
});

function checkRelease(t, change = () => {}) {
  const root = sandbox(t);
  mkdirSync(join(root, 'docs'));
  for (const name of ['CITATION.cff', 'docs/zenodo.json']) {
    const contents = readFileSync(new URL(`../../${name}`, import.meta.url), 'utf8');
    writeFileSync(join(root, name), contents);
  }
  change(root);
  const title = 'step "release files: CITATION.cff and docs/zenodo.json"';
  const start = source.indexOf(title);
  assert.ok(start >= 0, 'release file check exists');
  const end = source.indexOf('\nstep ', start + title.length);
  assert.ok(end > start, 'release file check has a following step');
  return spawnSync('/bin/bash', ['-c', `set -euo pipefail\nstep() { :; }\n${source.slice(start, end)}`], {
    cwd: root, encoding: 'utf8', timeout: 1000,
  });
}

test('given real release files, when validated, then empty owner fields pass', (t) => {
  const result = checkRelease(t);
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
});

for (const field of ['doi', 'publication_date', 'orcid', 'title', 'license']) {
  test(`given Zenodo with filled or incorrect ${field}, when validated, then it fails`, (t) => {
    const result = checkRelease(t, (root) => {
      const path = join(root, 'docs/zenodo.json');
      const data = JSON.parse(readFileSync(path, 'utf8'));
      if (field === 'orcid') data.creators.push({ name: 'Additional creator', orcid: 'filled' });
      else data[field] = 'filled';
      writeFileSync(path, JSON.stringify(data));
    });
    assert.ifError(result.error);
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stderr, /gate: ERROR: release files:/);
  });
}
for (const field of ['doi', 'date-released', 'orcid']) {
  test(`given CFF with filled ${field}, when validated, then it fails`, (t) => {
    const result = checkRelease(t, (root) => {
      const path = join(root, 'CITATION.cff');
      writeFileSync(path, `${readFileSync(path, 'utf8')}\n${field}: "filled"\n`);
    });
    assert.ifError(result.error);
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stderr, /gate: ERROR: release files:/);
  });
}
test('given CFF with explicitly empty owner fields, when validated, then it passes', (t) => {
  const result = checkRelease(t, (root) => {
    const path = join(root, 'CITATION.cff');
    writeFileSync(path, `${readFileSync(path, 'utf8')}\norcid: ""\ndoi: ""\ndate-released: ""\n`);
  });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
});

test('given CI workflow, when inspected, then both events run setup, tests and the gate with pinned actions', (t) => {
  const workflow = readFileSync(new URL('./ci.yml', import.meta.url), 'utf8');
  assert.match(workflow, /^name: gate$/m);
  assert.match(workflow, /^on: \[push, pull_request\]$/m);
  assert.match(workflow, /^permissions:\n  contents: read$/m);
  assert.match(workflow, /^  gate:\n    runs-on: ubuntu-24\.04$/m);
  assert.match(workflow, /rustup toolchain install 1\.100\.1 --profile minimal --component clippy,rustfmt\n\s+rustup default 1\.100\.1/);
  assert.doesNotMatch(workflow, /dtolnay\/rust-toolchain/);
  assert.match(workflow, /node-version: 22/);
  const commands = [
    'bash .github/workflows/gate-setup.sh',
    'node --test .github/workflows/gate-prerequisites.mjs',
    'nice -n 10 tools/gate.sh',
  ];
  let previous = -1;
  for (const command of commands) {
    const position = workflow.indexOf(`- run: ${command}`);
    assert.ok(position > previous, `${command} runs in order`);
    previous = position;
  }
  const result = checkWorkflow(t, workflow);
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
});

for (const [label, contents] of [
  ['malformed JSON', '{'],
  ['missing fields', '{}'],
]) {
  test(`given Zenodo with ${label}, when validated, then it fails`, (t) => {
    const result = checkRelease(t, (root) => writeFileSync(join(root, 'docs/zenodo.json'), contents));
    assert.ifError(result.error);
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stderr, /gate: ERROR: release files:/);
  });
}
