// Given wasm/js/README.md and docs/wasm.md, each JavaScript example imports '@ricemath/outdoor-sound', reads no file
// of the source repository, and, when a text block shows its result, prints that result from an installed package.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync } from 'node:fs';
import { readFile, rm, writeFile } from 'node:fs/promises';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { test } from 'node:test';
import { installPackage } from './installed-package.mjs';

const root = fileURLToPath(new URL('../../', import.meta.url));
const wasm = [join(root, 'target/wasm/ricemath_outdoor_sound_wasm.wasm'), join(root, 'wasm/js/outdoor-sound.wasm')].find(existsSync);

// Each js block, with the first text block after it (before the next js block) as its shown result.
export function examples(text) {
  const out = [];
  for (const m of text.matchAll(/^```(\w*)\n([\s\S]*?)^```/gm)) {
    if (m[1] === 'js') out.push({ code: m[2], shown: null });
    else if (m[1] === 'text' && out.length && out.at(-1).shown === null) out.at(-1).shown = m[2].trim();
  }
  return out;
}

// One message per example that imports a relative path or reads a file of target/.
export function pathProblems(text) {
  const problems = [];
  examples(text).forEach((ex, i) => {
    if (/from\s+['"]\.{1,2}\//.test(ex.code)) problems.push(`example ${i + 1}: imports a relative path`);
    if (/target\//.test(ex.code)) problems.push(`example ${i + 1}: reads from target/`);
  });
  return problems;
}

const files = ['wasm/js/README.md', 'docs/wasm.md'];
const texts = await Promise.all(files.map((f) => readFile(join(root, f), 'utf8')));

test('no example imports a relative path or reads from target/', () => {
  for (const [i, text] of texts.entries()) assert.deepEqual(pathProblems(text), [], files[i]);
});

test('a relative import or a read from target/ fails the check', () => {
  const bad = "```js\nimport { load } from './wasm/js/outdoor-sound.js';\nawait load(readFileSync('target/x.wasm'));\n```\n";
  const problems = pathProblems(bad);
  assert.ok(problems.some((m) => m.includes('relative')), JSON.stringify(problems));
  assert.ok(problems.some((m) => m.includes('target/')), JSON.stringify(problems));
});

test('each example that is not for a browser runs with only the installed package and prints the shown result', async (t) => {
  assert.ok(wasm, 'the built module is missing: build target/wasm/ricemath_outdoor_sound_wasm.wasm first');
  const dir = await installPackage(root, wasm);
  t.after(() => rm(dir, { recursive: true, force: true }));
  const found = examples(texts[0]).filter((ex) => !/fetch\(|document\.|compileStreaming/.test(ex.code));
  assert.ok(found.length >= 20, `Node examples found: ${found.length}`);
  for (const [i, ex] of found.entries()) {
    const file = join(dir, `example-${i}.mjs`);
    await writeFile(file, ex.code);
    const out = execFileSync('node', [file], { cwd: dir, encoding: 'utf8' }).trim();
    if (ex.shown !== null) assert.equal(out, ex.shown, `example ${i + 1}: printed result`);
  }
});
