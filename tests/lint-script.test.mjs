// Isolated regression tests for the shared language lint entry point.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { chmodSync, copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, symlinkSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

const source = resolve(dirname(fileURLToPath(import.meta.url)), '../tools/lint.sh');
function setup(t) {
  if (!existsSync(dirname(source))) {
    console.log('tools/ is absent from this package; lint script test does not apply');
    return null;
  }
  assert.ok(existsSync(source), 'tools/lint.sh is missing');
  const root = mkdtempSync(join(tmpdir(), 'outdoorsound-lint-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  for (const name of ['tools', 'wasm', 'capi', 'bin', 'home']) mkdirSync(join(root, name));
  copyFileSync(source, join(root, 'tools/lint.sh'));
  // Only shell utilities and git are real: no installed language tool can affect a scenario.
  for (const name of ['dirname', 'mktemp', 'rm', 'git', 'cut', 'sort', 'grep', 'cat', 'touch', 'find', 'sed', 'tr', 'nice', 'mkdir']) {
    symlinkSync(`/usr/bin/${name}`, join(root, 'bin', name));
  }
  const env = { PATH: join(root, 'bin'), HOME: join(root, 'home'), LC_ALL: 'C' };
  function git(...args) {
    const out = spawnSync('/usr/bin/git', args, { cwd: root, env, encoding: 'utf8' });
    assert.equal(out.status, 0, out.stderr);
  }
  writeFileSync(join(root, 'wasm/kept.js'), '// tracked\n');
  writeFileSync(join(root, 'capi/kept.c'), '/* tracked */\n');
  git('init', '-q');
  git('add', '.');
  git('-c', 'user.name=Lint test', '-c', 'user.email=lint@example.invalid', '-c', 'commit.gpgsign=false', 'commit', '-qm', 'initial');
  git('update-ref', 'refs/remotes/origin/main', 'HEAD');
  const run = (...args) => spawnSync('/bin/sh', ['tools/lint.sh', ...args], { cwd: root, env, encoding: 'utf8', timeout: 10000 });
  const linter = (status) => {
    const path = join(root, 'bin/node');
    writeFileSync(path, `#!/bin/sh\necho fake-node\nexit ${status}\n`);
    chmodSync(path, 0o755);
  };
  return { root, run, git, linter };
}

test('Given a clean shared branch, when lint runs, then no language is named', (t) => {
  const s = setup(t); if (!s) return;
  const out = s.run();
  assert.equal(out.status, 0, out.stdout + out.stderr);
  assert.equal(out.stdout, '');
});

test('Given an untracked language file, when lint runs, then only that language is linted', (t) => {
  const s = setup(t); if (!s) return;
  s.linter(0);
  writeFileSync(join(s.root, 'wasm/new.js'), '// new\n');
  const out = s.run();
  assert.equal(out.status, 0, out.stdout + out.stderr);
  assert.equal(out.stdout, 'lint: wasm is done\n');
});

test('Given a finding, when lint runs, then exit 1 names the language', (t) => {
  const s = setup(t); if (!s) return;
  s.linter(0);
  writeFileSync(join(s.root, 'bin/node'), '#!/bin/sh\ncase "$2" in *new.js) echo fake-node; exit 7;; esac\n');
  writeFileSync(join(s.root, 'wasm/new.js'), '// new\n');
  const out = s.run();
  assert.equal(out.status, 1, out.stdout + out.stderr);
  assert.match(out.stdout, /fake-node/);
  assert.match(out.stdout, /lint: wasm has findings/);
});

test('Given a missing tool, when lint needs it, then it fails', (t) => {
  const s = setup(t); if (!s) return;
  const out = s.run('wasm');
  assert.equal(out.status, 1, out.stdout + out.stderr);
  assert.match(out.stdout, /node: not found/);
  assert.match(out.stdout, /lint: wasm has findings/);
});

test('Given committed or tracked changes, when lint runs, then only that language is linted', (t) => {
  const s = setup(t); if (!s) return;
  s.linter(0);
  writeFileSync(join(s.root, 'wasm/kept.js'), '// changed\n');
  assert.equal(s.run().stdout, 'lint: wasm is done\n');
  s.git('add', 'wasm/kept.js');
  s.git('-c', 'user.name=Lint test', '-c', 'user.email=lint@example.invalid', '-c', 'commit.gpgsign=false', 'commit', '-qm', 'change');
  const out = s.run();
  assert.equal(out.status, 0, out.stdout + out.stderr);
  assert.equal(out.stdout, 'lint: wasm is done\n');
});

test('Given --all or --list, when lint runs, then every present language is selected', (t) => {
  const s = setup(t); if (!s) return;
  const listed = s.run('--list');
  assert.equal(listed.status, 0, listed.stderr);
  assert.equal(listed.stdout, 'capi\nwasm\n');
  s.linter(0);
  const out = s.run('--all');
  assert.equal(out.status, 1, out.stdout + out.stderr);
  assert.match(out.stdout, /lint: capi has findings/);
  assert.match(out.stdout, /lint: wasm is done/);
});

// These checks moved from the Ada gate; keep their strict flags and failure coverage.
for (const tool of ['gnatformat', 'gnatcheck']) {
  test(`Given failing or missing ${tool}, when Ada lint runs, then it fails`, (t) => {
    const s = setup(t); if (!s) return;
    mkdirSync(join(s.root, 'ada'));
    for (const name of ['gnatformat', 'gnatcheck']) {
      const path = join(s.root, 'bin', name);
      writeFileSync(path, `#!/bin/sh\necho CALLED: ${name} "$*"\nexit ${name === tool ? 7 : 0}\n`);
      chmodSync(path, 0o755);
    }
    const out = s.run('ada');
    assert.equal(out.status, 1, out.stdout + out.stderr);
    assert.match(out.stdout, /lint: ada has findings/);
    assert.match(out.stdout, /gnatformat --check --no-project/);
    if (tool === 'gnatcheck') assert.match(out.stdout, /gnatcheck .* -rules -from=.*ada\/gnatcheck.rules/);
    rmSync(join(s.root, 'bin', tool));
    const missing = s.run('ada');
    assert.equal(missing.status, 1, missing.stdout + missing.stderr);
    assert.match(missing.stdout, /lint: ada has findings/);
  });
}

test('Given missing git, when selecting changed languages, then it fails', (t) => {
  const s = setup(t); if (!s) return;
  rmSync(join(s.root, 'bin/git'));
  const out = s.run();
  assert.equal(out.status, 1, out.stdout + out.stderr);
  assert.match(out.stderr, /required tool git is not installed/);
});

test('Given the Excel ESLint configuration, when the gate is inspected, then its strict lint step remains', () => {
  if (!existsSync(dirname(source))) {
    console.log('tools/ is absent from this package; gate lint test does not apply');
    return;
  }
  const gate = readFileSync(join(dirname(source), 'gate.sh'), 'utf8');
  assert.ok(existsSync(join(dirname(source), '../excel/eslint.config.mjs')));
  assert.ok(gate.includes('require_tool eslint'));
  assert.ok(gate.includes('require_tool prettier'));
  assert.ok(gate.includes('eslint --config excel/eslint.config.mjs --max-warnings 0 excel/src excel/tests'));
  assert.ok(gate.includes('prettier --config excel/package.json --check excel'));
});
