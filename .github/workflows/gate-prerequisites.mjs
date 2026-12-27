import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readdirSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

const gate = fileURLToPath(new URL('../../tools/gate.sh', import.meta.url));
const tools = ['c++', 'cargo', 'clang-tidy', 'cppcheck', 'dotnet', 'g++', 'gcc', 'maturin', 'node', 'ruff', 'rustup', 'tsc'];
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
  assert.match(workflow, /^on:\n  push:\n    branches: \[main, 'dev-\*', 'release\/\*\*'\]\n    tags: \['\*\*'\]\n  pull_request:$/m);
  assert.match(workflow, /^permissions:\n  contents: read$/m);
  assert.match(workflow, /^  gate:\n    runs-on: ubuntu-24\.04$/m);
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

// Release workflow: trusted publishing, no stored token, check job without the gate.
function assertReleaseWorkflow(workflow) {
  assert.match(workflow, /^# Publishes to crates\.io when a v\* tag is pushed\./m);
  assert.match(workflow, /^name: release$/m);
  assert.match(workflow, /^on:\n  push:\n    tags: \["v\*"\]\n  workflow_dispatch:\n/m);
  assert.doesNotMatch(workflow, /pull_request|schedule|branches:/);
  assert.doesNotMatch(workflow, /secrets\./);
  const checkJob = workflow.slice(workflow.indexOf('\n  check:\n'), workflow.indexOf('\n  publish-crate:\n'));
  const publishJob = workflow.slice(workflow.indexOf('\n  publish-crate:\n'));
  assert.ok(checkJob.length > 0 && publishJob.length > 0, 'both jobs exist');
  assert.doesNotMatch(checkJob, /tools\/gate\.sh|gate-setup\.sh/);
  for (const command of ['cargo fetch --locked', 'cargo test --workspace --locked --release', 'cargo package --locked']) {
    assert.ok(checkJob.includes(command), command);
  }
  assert.match(publishJob, /^    needs: check$/m);
  assert.match(publishJob, /^    if: startsWith\(github\.ref, 'refs\/tags\/v'\)$/m);
  assert.match(publishJob, /^    environment: crates-io$/m);
  assert.match(publishJob, /^      contents: read\n      id-token: write$/m);
  assert.match(publishJob, /id: exists/);
  assert.match(publishJob, /https:\/\/index\.crates\.io\/\$\{LIB_CRATE_INDEX_PATH\}/);
  assert.match(publishJob, /rust-lang\/crates-io-auth-action@3268eb413133e2960fa4ae0e963ca76380c54cd9 # v1\.0\.6/);
  assert.match(publishJob, /^      - run: cargo publish --locked\n        if: steps\.exists\.outputs\.found == 'false'\n        env:\n          CARGO_REGISTRY_TOKEN: \$\{\{ steps\.auth\.outputs\.token \}\}\n?$/m);
  assert.equal(publishJob.match(/if: steps\.exists\.outputs\.found == 'false'/g).length, 2);
  for (const line of workflow.split('\n').filter((line) => /^\s*(?:-\s+)?uses:/.test(line))) {
    assert.match(line, /@[0-9a-f]{40} # \S.*$/);
  }
}

test('given the release workflow, when inspected, then it publishes by trusted publishing from a v tag only', () => {
  const workflow = readFileSync(new URL('./release.yml', import.meta.url), 'utf8');
  assertReleaseWorkflow(workflow);
});

test('given a secret reference in the release workflow, when inspected, then the check fails', () => {
  const workflow = readFileSync(new URL('./release.yml', import.meta.url), 'utf8');
  const withSecret = workflow.replace('CARGO_REGISTRY_TOKEN: ${{ steps.auth.outputs.token }}',
    'CARGO_REGISTRY_TOKEN: ${{ secrets.CARGO_REGISTRY_TOKEN }}');
  assert.notEqual(withSecret, workflow);
  assert.throws(() => assertReleaseWorkflow(withSecret));
});

test('given tools/gate.sh in the release check job, when inspected, then the check fails', () => {
  const workflow = readFileSync(new URL('./release.yml', import.meta.url), 'utf8');
  const withGate = workflow.replace('      - run: cargo package --locked\n', '      - run: nice -n 10 tools/gate.sh\n      - run: cargo package --locked\n');
  assert.notEqual(withGate, workflow);
  assert.throws(() => assertReleaseWorkflow(withGate));
});

// Gate job: runs in the shared tool image by digest, with a full checkout and the safe.directory line.
const gateImage = 'ghcr.io/ricemath/ricemath-gate@sha256:a4e8213b5523a5cd964912e30b0a91e267bc463c813272a43bc2542c72945046';
test('given CI workflow, when inspected, then the gate job uses the shared image by its sha256 digest', () => {
  const workflow = readFileSync(new URL('./ci.yml', import.meta.url), 'utf8');
  assert.ok(workflow.includes(`    container:\n      image: ${gateImage}\n`), 'gate job runs in the pinned image');
  assert.doesNotMatch(workflow, /image: ghcr\.io\/ricemath\/ricemath-gate:/);
});

test('given CI workflow, when inspected, then the checkout has fetch-depth 0 and safe.directory is set', () => {
  const workflow = readFileSync(new URL('./ci.yml', import.meta.url), 'utf8');
  assert.match(workflow, /uses: actions\/checkout@3d3c42e5aac5ba805825da76410c181273ba90b1 # v7\.0\.1\n\s+with:\n\s+fetch-depth: 0\n/);
  assert.ok(workflow.includes('- run: git config --global --add safe.directory "$GITHUB_WORKSPACE"'), 'safe.directory line exists');
});

test('given CI workflow, when inspected, then no step installs a tool or language', () => {
  const workflow = readFileSync(new URL('./ci.yml', import.meta.url), 'utf8');
  assert.doesNotMatch(workflow, /apt-get|rustup|setup-node|setup-python|dtolnay|npm install|pip install|cargo install/);
});

test('given gate-setup.sh, when inspected, then it installs no tool', () => {
  const setup = readFileSync(new URL('./gate-setup.sh', import.meta.url), 'utf8');
  assert.doesNotMatch(setup, /apt-get|\bapt\s|rustup|npm\s+(?:install|i)\b|pip3?\s+install|python3? -m pip|\binstall\s|maturin|\bruff\b|clang|cppcheck|typescript/);
  assert.match(setup, /cargo fetch --locked --manifest-path "\$folder\/Cargo\.toml"/);
});

test('given release-ci.yml, when inspected, then each job tests the unpacked package', () => {
  const workflow = readFileSync(new URL('./release-ci.yml', import.meta.url), 'utf8');
  const jobs = workflow.split(/^jobs:\n/m)[1].split(/^  (?=[a-z]+:\n)/m).filter(Boolean);
  const byName = Object.fromEntries(jobs.map((job) => [job.split(':')[0], job]));
  for (const name of ['native', 'musl', 'emulated']) {
    assert.ok(byName[name], `job ${name} exists`);
    assert.match(byName[name], /cargo package --no-verify --allow-dirty --locked/, `${name} packages the crate`);
    assert.match(byName[name], /tar -xzf /, `${name} unpacks the .crate file`);
    assert.match(byName[name], /package-test/, `${name} tests in the unpacked folder`);
  }
  for (const name of ['native', 'musl']) {
    assert.match(byName[name], /expected exactly one \.crate file/, `${name} checks for exactly one .crate file`);
  }
  assert.match(byName.native, /RUNNER_OS" = Windows \]; then pkg_dir="\$\(cygpath -u "\$pkg_dir"\)"/, 'the Windows path goes through cygpath');
  assert.match(byName.emulated, /cross test --release --target \$\{\{ matrix\.target \}\}/, 'the emulated job runs cross in the unpacked folder');
  assert.match(byName.emulated, /CROSS_CONFIG: \$\{\{ github\.workspace \}\}\/\.github\/cross\.toml/, 'cross reads .github/cross.toml');
});

// Licence files of the wheels: every step that runs maturin build stages and checks its wheels.
// Returns one message per problem.
function licenceProblems(text) {
  const lines = text.split('\n');
  const problems = [];
  const jobs = text.split(/^  (?=[a-z][a-z0-9_-]*:\s*(?:#.*)?$)/m);
  for (const job of jobs) {
    if (!job.startsWith('wheels:') && !job.startsWith('freethreaded:')) continue;
    const linesInJob = job.split('\n');
    const steps = [];
    let current = [];
    for (let i = 0; i < linesInJob.length; i += 1) {
      if (/^      - /.test(linesInJob[i])) {
        if (current.length > 0) steps.push(current.join('\n'));
        current = [linesInJob[i]];
      } else {
        current.push(linesInJob[i]);
      }
    }
    if (current.length > 0) steps.push(current.join('\n'));
    for (const step of steps.filter((value) => value.includes('maturin build'))) {
      if (!step.includes('stage_licences.sh')) {
        problems.push('maturin build step has no call of stage_licences.sh');
      }
      if (!step.includes('check_wheel_licences.py')) {
        problems.push('maturin build step has no call of check_wheel_licences.py');
      }
    }
    const upload = linesInJob.findIndex((line) => line.includes('path: wheelhouse/*.whl'));
    if (upload >= 0 && !linesInJob.slice(0, upload).some((line) => line.includes('check_wheel_licences.py'))) {
      problems.push('wheel upload has no call of check_wheel_licences.py before it');
    }
  }
  return problems;
}

const wheelsWorkflow = readFileSync(new URL('./wheels.yml', import.meta.url), 'utf8');

test('given wheels.yml, when inspected, then every maturin build stages the licence files and every wheel upload checks them', () => {
  assert.ok(wheelsWorkflow.split('maturin build').length > 3, 'the workflow has maturin build steps');
  assert.deepEqual(licenceProblems(wheelsWorkflow), []);
});

test('given a maturin build step without stage_licences.sh, when inspected, then the check refuses it', () => {
  const changed = wheelsWorkflow.replace('          bash tools/python/stage_licences.sh\n          (cd python && python -m maturin build',
    '          (cd python && python -m maturin build');
  assert.notEqual(changed, wheelsWorkflow);
  assert.ok(licenceProblems(changed).some((p) => p.includes('stage_licences.sh')));
});

test('given a maturin build step without a wheel check, when inspected, then the check refuses it', () => {
  const changed = wheelsWorkflow.replace('          python3 tools/python/check_wheel_licences.py wheelhouse\n', '');
  assert.notEqual(changed, wheelsWorkflow);
  assert.ok(licenceProblems(changed).some((p) => p.includes('check_wheel_licences.py')));
});

test('given a wheel job without check_wheel_licences.py, when inspected, then the check refuses it', () => {
  const changed = wheelsWorkflow.replaceAll('python3 tools/python/check_wheel_licences.py wheelhouse', 'python3 true');
  assert.notEqual(changed, wheelsWorkflow);
  assert.ok(licenceProblems(changed).some((p) => p.includes('check_wheel_licences.py')));
});

function wheelWith(t, notice, { crlf = false } = {}) {
  const root = sandbox(t);
  const repo = fileURLToPath(new URL('../../', import.meta.url));
  const licence = readFileSync(join(repo, 'LICENSE-MIT'));
  const wheel = join(root, 'pkg-0.1.0-py3-none-any.whl');
  const body = Buffer.from(notice);
  const script = `import sys, zipfile
with zipfile.ZipFile(sys.argv[1], 'w') as z:
    z.writestr('pkg-0.1.0.dist-info/licenses/LICENSE-MIT', open(sys.argv[2], 'rb').read())
    z.writestr('pkg-0.1.0.dist-info/licenses/NOTICE', open(sys.argv[3], 'rb').read())
`;
  const noticeFile = join(root, 'notice.txt');
  const licenceFile = join(root, 'licence.txt');
  writeFileSync(licenceFile, crlf ? licence.toString('utf8').replace(/\n/g, '\r\n') : licence);
  writeFileSync(noticeFile, body);
  const made = spawnSync('python3', ['-I', '-c', script, wheel, licenceFile, noticeFile]);
  assert.equal(made.status, 0, made.stderr.toString());
  return root;
}

function runWheelCheck(folder) {
  const script = fileURLToPath(new URL('../../tools/python/check_wheel_licences.py', import.meta.url));
  return spawnSync('python3', ['-I', script, folder], { encoding: 'utf8' });
}

test('given a wheel whose NOTICE is the root file, when checked, then it passes', (t) => {
  const repo = fileURLToPath(new URL('../../', import.meta.url));
  const root = wheelWith(t, readFileSync(join(repo, 'NOTICE')));
  const result = runWheelCheck(root);
  assert.equal(result.status, 0, result.stderr);
});

test('given a wheel whose NOTICE is a changed copy, when checked, then it is refused and named', (t) => {
  const root = wheelWith(t, 'a changed notice\n');
  const result = runWheelCheck(root);
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /NOTICE differs from the root file/);
});

test('given a wheel with CRLF line ends in the licence text, when checked, then it passes', (t) => {
  const repo = fileURLToPath(new URL('../../', import.meta.url));
  const root = wheelWith(t, readFileSync(join(repo, 'NOTICE')).toString('utf8').replace(/\n/g, '\r\n'), { crlf: true });
  const result = runWheelCheck(root);
  assert.equal(result.status, 0, result.stderr);
});

test('given a folder with no wheel, when checked, then it fails', (t) => {
  const result = runWheelCheck(sandbox(t));
  assert.notEqual(result.status, 0);
});

test('given a root with no NOTICE, when staged, then the script stops and copies nothing', (t) => {
  const root = sandbox(t);
  mkdirSync(join(root, 'tools/python'), { recursive: true });
  mkdirSync(join(root, 'python'));
  const repo = fileURLToPath(new URL('../../', import.meta.url));
  writeFileSync(join(root, 'tools/python/stage_licences.sh'), readFileSync(join(repo, 'tools/python/stage_licences.sh')));
  writeFileSync(join(root, 'LICENSE-MIT'), readFileSync(join(repo, 'LICENSE-MIT')));
  const result = spawnSync('bash', [join(root, 'tools/python/stage_licences.sh')], { encoding: 'utf8' });
  assert.notEqual(result.status, 0);
  assert.match(result.stderr, /NOTICE is missing/);
  assert.equal(readFileSync(join(repo, 'LICENSE-MIT')).length > 0, true);
  assert.deepEqual(readdirSync(join(root, 'python')), []);
});
