import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import test from 'node:test';

const gate = fileURLToPath(new URL('../tools/gate.sh', import.meta.url));
const source = readFileSync(gate, 'utf8');
const mavenPath = new URL('../.github/workflows/maven.yml', import.meta.url);
const releasePath = new URL('../.github/workflows/c-release.yml', import.meta.url);

function checkWorkflow(t, contents) {
  const root = mkdtempSync(join(tmpdir(), 'maven-workflow-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  mkdirSync(join(root, '.github/workflows'), { recursive: true });
  writeFileSync(join(root, '.github/workflows/ci.yml'), contents);
  const title = 'step "workflow actions are pinned by full commit hash"';
  const start = source.indexOf(title);
  assert.ok(start >= 0, 'workflow pin check exists');
  const end = source.indexOf('\nstep ', start + title.length);
  assert.ok(end > start, 'workflow pin check has a following step');
  return spawnSync('/bin/bash', ['-c', `set -euo pipefail\nstep() { :; }\n${source.slice(start, end)}`], {
    cwd: root, encoding: 'utf8', timeout: 5000,
  });
}

test('given Maven workflow, when inspected, then only v tags publish with pinned actions', (t) => {
  const workflow = readFileSync(mavenPath, 'utf8');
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
  const workflow = readFileSync(mavenPath, 'utf8');
  const release = readFileSync(releasePath, 'utf8');
  const matrix = (text) => [...text.matchAll(/- target: (\S+)\n\s+os: (\S+)(?:\n\s+shared: \S+\n\s+static: \S+\n\s+level: (\S+))?/g)]
    .filter((m) => m[3] === undefined || m[3] === 'baseline')
    .filter((m) => m[1] !== 'aarch64-pc-windows-msvc')
    .map((m) => [m[1], m[2]]);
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
  const root = fileURLToPath(new URL('..', import.meta.url));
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
