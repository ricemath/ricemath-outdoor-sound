// Given wasm/js/README.md (the npm page), its first Node example runs on the package files and prints
// the output that its comments give; the sections are in order; every link starts with https://;
// no line names the old repository.
// Run: node --test wasm/tests/readme.mjs   (the gate builds target/wasm/ricemath_outdoor_sound_wasm.wasm first)
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { copyFile, mkdir, mkdtemp, readFile, rm, writeFile } from 'node:fs/promises';
import { existsSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { test } from 'node:test';

const root = fileURLToPath(new URL('../../', import.meta.url));
const OLD_NAME = 'ricemath-outdoor-sound-rust';
const SECTIONS = ['## Install', '## Example (Node)', '## Example (browser)', '## Functions', '## Errors', '## Numbers and accuracy', '## Documentation', '## Licence'];

// Returns one message per failed check. A message about a line starts with "line N:".
export function readmeProblems(text) {
  const problems = [];
  const lines = text.split('\n');
  // The sections appear in the order of the row. Other sections may sit between them.
  let at = -1;
  for (const heading of SECTIONS) {
    const next = lines.indexOf(heading, at + 1);
    if (next < 0) problems.push(`section missing or out of order: ${heading}`);
    else at = next;
  }
  if (lines[0] !== '# @ricemath/outdoor-sound') problems.push('line 1: the title must be "# @ricemath/outdoor-sound"');
  let fence = false;
  lines.forEach((line, i) => {
    if (line.startsWith('```')) fence = !fence;
    if (line.includes(OLD_NAME)) problems.push(`line ${i + 1}: names the old repository ${OLD_NAME}`);
    if (fence) return;
    // A link is absolute. A link to a heading of the same page (starts with #) is the only other form.
    for (const m of line.matchAll(/\]\(([^)\s]*)\)/g)) {
      if (!m[1].startsWith('https://') && !m[1].startsWith('#')) problems.push(`line ${i + 1}: link does not start with https://: ${m[1]}`);
    }
    for (const m of line.matchAll(/(?<![\](`])\b(?:http|ftp):\/\/[^\s)]+/g)) problems.push(`line ${i + 1}: link does not start with https://: ${m[0]}`);
  });
  return problems;
}

// The first code block after "## Example (Node)", and the outputs that its "// prints:" comments give.
export function firstNodeExample(text) {
  const after = text.split(/^## Example \(Node\)$/m)[1];
  assert.ok(after, 'section Example (Node) exists');
  const code = after.match(/```js\n([\s\S]*?)```/)?.[1];
  assert.ok(code, 'the section has a js code block');
  const expected = [...code.matchAll(/\/\/ prints: (.*)$/gm)].map((m) => m[1].trim());
  assert.ok(expected.length >= 2, 'the example gives at least two outputs in comments');
  return { code, expected };
}

const readme = await readFile(join(root, 'wasm/js/README.md'), 'utf8');

test('the first Node example runs on the package files and prints the output of its comments', async (t) => {
  const wasm = [join(root, 'target/wasm/ricemath_outdoor_sound_wasm.wasm'), join(root, 'wasm/js/outdoor-sound.wasm')].find(existsSync);
  assert.ok(wasm, 'the built module is missing: build target/wasm/ricemath_outdoor_sound_wasm.wasm first');
  const dir = await mkdtemp(join(tmpdir(), 'osp-readme-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  const pkgDir = join(dir, 'node_modules/@ricemath/outdoor-sound');
  await mkdir(pkgDir, { recursive: true });
  await writeFile(join(dir, 'package.json'), '{"name":"consumer","private":true,"type":"module"}\n');
  for (const name of ['package.json', 'outdoor-sound.js', 'outdoor-sound.d.ts']) await copyFile(join(root, 'wasm/js', name), join(pkgDir, name));
  await copyFile(wasm, join(pkgDir, 'outdoor-sound.wasm'));
  const { code, expected } = firstNodeExample(readme);
  await writeFile(join(dir, 'example.mjs'), code);
  const out = execFileSync('node', ['example.mjs'], { cwd: dir, encoding: 'utf8' });
  assert.deepEqual(out.trim().split('\n'), expected);
});

test('the sections are in order, every link starts with https:// and no line names the old repository', () => {
  assert.deepEqual(readmeProblems(readme), []);
});

test('a line that names the old repository fails the check and the message names the line', () => {
  const lines = readme.split('\n');
  lines.splice(9, 0, `See https://github.com/ricemath/${OLD_NAME} for the source.`);
  const problems = readmeProblems(lines.join('\n'));
  assert.ok(problems.some((m) => m.startsWith('line 10:') && m.includes(OLD_NAME)), JSON.stringify(problems));
});

test('a relative link and a missing section fail the check', () => {
  const bad = readme.replace('## Licence', '## Licence text').replace('https://github.com/ricemath/ricemath-outdoor-sound/blob/HEAD/docs/wasm.md.', '[guide](docs/wasm.md).');
  const problems = readmeProblems(bad);
  assert.ok(problems.some((m) => m.includes('Licence')), JSON.stringify(problems));
  assert.ok(problems.some((m) => m.includes('docs/wasm.md')), JSON.stringify(problems));
});
