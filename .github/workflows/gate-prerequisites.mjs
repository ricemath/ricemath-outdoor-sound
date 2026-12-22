import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

const gate = fileURLToPath(new URL('../../tools/gate.sh', import.meta.url));
const tools = ['c++', 'cargo', 'clang-tidy', 'cppcheck', 'g++', 'gcc', 'maturin', 'node', 'ruff', 'rustup', 'tsc'];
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
    assert.match(line, /SKIPPED: no C files|SKIPPED: no ARM64 emulator/);
  }
});

function checkRelease(t, change = () => {}) {
  const root = sandbox(t);
  mkdirSync(join(root, 'docs'));
  for (const name of ['CITATION.cff', '.zenodo.json']) {
    const contents = readFileSync(new URL(`../../${name}`, import.meta.url), 'utf8');
    writeFileSync(join(root, name), contents);
  }
  change(root);
  const title = 'step "release files: CITATION.cff and .zenodo.json"';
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
      const path = join(root, '.zenodo.json');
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
    const result = checkRelease(t, (root) => writeFileSync(join(root, '.zenodo.json'), contents));
    assert.ifError(result.error);
    assert.equal(result.status, 1, result.stderr);
    assert.match(result.stderr, /gate: ERROR: release files:/);
  });
}

const packageTitle = 'step "crates.io package: file list and size"';
let repositoryList;
function packageList() {
  if (repositoryList === undefined) {
    const root = fileURLToPath(new URL('../..', import.meta.url));
    const result = spawnSync('cargo', ['package', '--list', '--allow-dirty', '--offline'], {
      cwd: root, encoding: 'utf8', timeout: 30000,
      env: { ...process.env, PATH: `${process.env.HOME}/.cargo/bin:${process.env.PATH}` },
    });
    assert.ifError(result.error);
    assert.equal(result.status, 0, result.stderr);
    repositoryList = result.stdout.split('\n').filter((line) => line !== '');
  }
  return repositoryList;
}

function checkPackage(t, { list = packageList(), exitCode = 0 } = {}) {
  const root = sandbox(t);
  const bin = join(root, 'bin');
  mkdirSync(bin);
  writeFileSync(join(root, 'list.txt'), `${list.join('\n')}\n`);
  writeFileSync(join(bin, 'cargo'), `#!/bin/bash\ncat "${join(root, 'list.txt')}"\nexit ${exitCode}\n`, { mode: 0o755 });
  const start = source.indexOf(packageTitle);
  assert.ok(start >= 0, 'crates.io package check exists');
  const end = source.indexOf('\nstep ', start + packageTitle.length);
  assert.ok(end > start, 'crates.io package check has a following step');
  return spawnSync('/bin/bash', ['-c', `set -euo pipefail\nstep() { :; }\n${source.slice(start, end)}`], {
    cwd: root, encoding: 'utf8', timeout: 5000, env: { PATH: `${bin}:/usr/bin:/bin` },
  });
}

test('given the package list of this repository, when checked, then it passes with count and size', (t) => {
  const result = checkPackage(t);
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /^crates\.io package: \d+ files, archive \d+ bytes$/m);
});

test('given a package list with tools/gate.sh, when checked, then it fails and names the path', (t) => {
  const result = checkPackage(t, { list: [...packageList(), 'tools/gate.sh'] });
  assert.ifError(result.error);
  assert.equal(result.status, 1, result.stderr);
  assert.match(result.stderr, /gate: ERROR: crates\.io package: path not allowed in the package: tools\/gate\.sh/);
});

test('given a package list without LICENSE-MIT, when checked, then it fails', (t) => {
  const result = checkPackage(t, { list: packageList().filter((path) => path !== 'LICENSE-MIT') });
  assert.ifError(result.error);
  assert.equal(result.status, 1, result.stderr);
  assert.match(result.stderr, /gate: ERROR: crates\.io package: required path missing from the package: LICENSE-MIT/);
});

test('given a cargo that exits 1, when checked, then it fails', (t) => {
  const result = checkPackage(t, { exitCode: 1 });
  assert.ifError(result.error);
  assert.equal(result.status, 1, result.stderr);
  assert.match(result.stderr, /gate: ERROR: crates\.io package: cargo package --list failed \(exit 1\)/);
});

function assertTokenOnlyInPublishStep(publishJob, workflow) {
  assert.equal(workflow.match(/secrets\./g).length, 1);
  assert.match(publishJob, /^      - if: steps\.exists\.outputs\.found == 'false'\n        run: cargo publish --locked\n        env:\n          CARGO_REGISTRY_TOKEN: \$\{\{ secrets\.CARGO_REGISTRY_TOKEN \}\}\n?$/m);
}

test('given the release workflow, when inspected, then it publishes with the organisation token from a v tag only', (t) => {
  const workflow = readFileSync(new URL('./release.yml', import.meta.url), 'utf8');
  assert.match(workflow, /^# Publishes to crates\.io when a v\* tag is pushed\./m);
  assert.match(workflow, /^name: release$/m);
  assert.match(workflow, /^on:\n  push:\n    tags: \["v\*"\]\npermissions:\n  contents: read\njobs:$/m);
  assert.doesNotMatch(workflow, /pull_request|workflow_dispatch|schedule|branches:/);
  assert.doesNotMatch(workflow, /id-token|crates-io-auth-action/);
  const checkJob = workflow.slice(workflow.indexOf('\n  check:\n'), workflow.indexOf('\n  publish-crate:\n'));
  const publishJob = workflow.slice(workflow.indexOf('\n  publish-crate:\n'));
  assert.ok(checkJob.length > 0 && publishJob.length > 0, 'both jobs exist');
  assert.match(publishJob, /^    needs: check$/m);
  assert.match(publishJob, /^    environment: crates-io$/m);
  for (const command of ['bash .github/workflows/gate-setup.sh', 'nice -n 10 tools/gate.sh',
    'test "${GITHUB_REF_NAME}" = "v${v}"', 'cargo publish --dry-run --locked']) {
    assert.ok(checkJob.includes(command), command);
  }
  assert.match(publishJob, /id: exists/);
  assert.match(publishJob, /https:\/\/index\.crates\.io\/ri\/ce\/ricemath-outdoor-sound/);
  assertTokenOnlyInPublishStep(publishJob, workflow);
  assert.equal(publishJob.match(/if: steps\.exists\.outputs\.found == 'false'/g).length, 1);
  for (const line of workflow.split('\n').filter((line) => /^\s*(?:-\s+)?uses:/.test(line))) {
    assert.match(line, /@[0-9a-f]{40} # v\S+$/);
  }
  const result = checkWorkflow(t, workflow);
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
});

test('given the token at job level or in a second step, when the release workflow is checked, then the check fails', () => {
  const workflow = readFileSync(new URL('./release.yml', import.meta.url), 'utf8');
  const token = 'CARGO_REGISTRY_TOKEN: ${{ secrets.CARGO_REGISTRY_TOKEN }}';
  const jobLevel = workflow.replace('    environment: crates-io\n', `    environment: crates-io\n    env:\n      ${token}\n`);
  const secondStep = `${workflow}      - run: echo second\n        env:\n          ${token}\n`;
  for (const bad of [jobLevel, secondStep]) {
    assert.notEqual(bad, workflow);
    assert.throws(() => assertTokenOnlyInPublishStep(bad.slice(bad.indexOf('\n  publish-crate:\n')), bad));
  }
  assertTokenOnlyInPublishStep(workflow.slice(workflow.indexOf('\n  publish-crate:\n')), workflow);
});

test('given Maven workflow, when inspected, then only v tags publish with pinned actions', (t) => {
  const workflow = readFileSync(new URL('./maven.yml', import.meta.url), 'utf8');
  assert.match(workflow, /^on:\n  push:\n    tags: \['v\*'\]\n  workflow_dispatch:/m);
  const publish = workflow.slice(workflow.indexOf('\n  publish:\n'));
  assert.match(publish, /needs: replay/);
  assert.match(publish, /if: github.event_name == 'push' && github.ref_type == 'tag' && startsWith\(github.ref_name, 'v'\)/);
  assert.match(publish, /environment: maven-central/);
  assert.match(publish, /python java\/ci.py central/);
  assert.match(publish, /maven-central secret \$name is required/);
  assert.match(publish, /if: steps.central.outputs.exists == 'false'/);
  assert.match(publish, /-Pcentral deploy/);
  assert.doesNotMatch(workflow, /uses:.*ricemath\/|uses:.*\.github\/workflows\//);
  const result = checkWorkflow(t, workflow);
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
});

test('given Maven workflow, when its matrix is checked, then native and replay runners match C release', () => {
  const workflow = readFileSync(new URL('./maven.yml', import.meta.url), 'utf8');
  const release = readFileSync(new URL('./c-release.yml', import.meta.url), 'utf8');
  const matrix = (text) => [...text.matchAll(/- target: (\S+)\n\s+os: (\S+)/g)].map((m) => [m[1], m[2]]);
  assert.deepEqual(matrix(workflow), matrix(release));
  const replay = workflow.slice(workflow.indexOf('\n  replay:\n'), workflow.indexOf('\n  publish:\n'));
  const runners = replay.match(/os: \[(.*)\]/)[1].split(', ');
  assert.deepEqual(runners, matrix(release).map((entry) => entry[1]));
  for (const name of ['linux-x86_64', 'linux-aarch64', 'macos-x86_64', 'macos-aarch64', 'windows-x86_64']) {
    assert.ok(workflow.includes(`platform: ${name}`));
  }
  assert.match(workflow, /pattern: native-\*\n\s+merge-multiple: true\n\s+path: java\/src\/main\/resources\/native/);
  assert.match(workflow, /needs: package/);
  assert.match(workflow, /name: java-jars/);
  assert.match(workflow, /unset RICEMATH_OUTDOOR_SOUND_LIB LD_LIBRARY_PATH DYLD_LIBRARY_PATH/);
  assert.match(workflow, /java --enable-native-access=ALL-UNNAMED -Djava.library.path= -cp .* com.ricemath.outdoorsound.BindingTest/);
});

test('given Central responses, when checking the version, then only 404 permits publishing', () => {
  const root = fileURLToPath(new URL('../..', import.meta.url));
  const script = `
import contextlib, os, runpy, tempfile, urllib.error
from unittest.mock import patch
module = runpy.run_path('java/ci.py')
version = __import__('xml.etree.ElementTree', fromlist=['parse']).parse('java/pom.xml').getroot().findtext('{*}version')
with tempfile.TemporaryDirectory() as folder:
    output = os.path.join(folder, 'output')
    with patch.dict(os.environ, {'GITHUB_REF_NAME': 'v' + version, 'GITHUB_OUTPUT': output}):
        for code, expected in [(200, 'true'), (404, 'false'), (401, None), (429, None), (500, None)]:
            def response(*args, **kwargs):
                if code != 200:
                    raise urllib.error.HTTPError('test', code, 'test response', {}, None)
                return contextlib.nullcontext()
            try:
                with patch('urllib.request.urlopen', response):
                    module['central']()
            except urllib.error.HTTPError as error:
                assert expected is None and error.code == code
            else:
                assert expected is not None
                with open(output) as stream:
                    assert stream.read().splitlines()[-1] == 'exists=' + expected
        with patch.dict(os.environ, {'GITHUB_REF_NAME': 'vWRONG'}), patch('urllib.request.urlopen') as request:
            try:
                module['central']()
            except ValueError:
                pass
            else:
                raise AssertionError('mismatched tag accepted')
            request.assert_not_called()
print('CENTRAL CHECK GREEN: existing version, 404, auth/rate/server errors, mismatched tag')
`;
  const result = spawnSync('python3', ['-I', '-c', script], { cwd: root, encoding: 'utf8', timeout: 5000 });
  assert.ifError(result.error);
  assert.equal(result.status, 0, result.stderr);
  assert.match(result.stdout, /CENTRAL CHECK GREEN/);
});
