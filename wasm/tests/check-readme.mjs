// Given wasm/js/README.md, each public function has a full section and its example prints the shown output.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { readFile, writeFile, mkdtemp } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const root = fileURLToPath(new URL('../../', import.meta.url));
const readme = await readFile(join(root, 'wasm/js/README.md'), 'utf8');
const declarations = await readFile(join(root, 'wasm/js/outdoor-sound.d.ts'), 'utf8');
const wasm = resolve(process.argv[2] ?? join(root, 'target/wasm/ricemath_outdoor_sound_wasm.wasm'));
const lines = readme.split('\n');

// Page frame: title, language bar, required parts in order, footer and marker.
assert.match(lines[0], /^# \S/, 'title');
assert.match(lines[2], /^\*\*Languages:\*\* /, 'language bar');
let at = 0;
for (const heading of ['## Install', '## Quick start', '## Functions', '## Errors', '## Number types', '## Accuracy', '## Release notes', '## Help', '## Technical notes']) {
  const next = lines.indexOf(heading, at);
  assert.ok(next >= at && next >= 0, `heading in order: ${heading}`);
  at = next;
}
assert.ok(lines.includes('<!-- user-page -->'), 'user-page marker');
assert.ok(readme.trimEnd().endsWith('<!-- user-page -->'), 'marker is last');
assert.ok(readme.includes('**[justanyone.com](https://justanyone.com)** is the home page of Kevin J. Rice'), 'footer');
for (const heading of ['## Status', '## Why this route', '## Lint and tests']) assert.ok(!lines.includes(heading), heading);
const main = readme.split(/^## Technical notes$/m)[0].toLowerCase();
for (const word of ['factory-progress', 'dev-0', 'plan.md', 'mutants', 'lint standard', 'fixture', 'route o', 'route x', 'not yet published', 'names no overlap']) {
  assert.ok(!main.includes(word), `banned text: ${word}`);
}

// Every public function of the declarations has its own section with the seven fields.
const body = declarations.match(/export interface Functions\s*\{([^}]+)\}/)[1];
const functions = [...new Set([...body.matchAll(/^\s*(\w+)\s*\(/gm)].map((m) => m[1]))].filter((n) => n !== 'call' && n !== 'propagate');
assert.equal(functions.length, 25, 'function count');
const parts = readme.split(/^### `(\w+)`\n/m);
const sections = new Map();
for (let i = 1; i < parts.length; i += 2) sections.set(parts[i], parts[i + 1].split(/^## /m)[0]);
assert.deepEqual([...sections.keys()].sort(), [...functions].sort(), 'one section per function');
const dir = await mkdtemp(join(tmpdir(), 'readme-'));
for (const [name, text] of sections) {
  for (const field of ['In plain words', 'Call', 'Inputs', 'Result', 'Errors', 'Example', 'Method']) {
    assert.ok(text.includes(`**${field}:**`), `${name}: ${field}`);
  }
  assert.match(text, /\| Name \| Type \| Unit \| Meaning \| Limits \|/, `${name}: inputs table`);
  assert.ok(readme.includes(`](#${name.toLowerCase()})`), `${name}: index link`);
  const blocks = [...text.matchAll(/```(\w+)\n([\s\S]*?)```/g)];
  const code = blocks.find((b) => b[1] === 'js')[2];
  const shown = blocks.find((b) => b[1] === 'text')[2].trim();
  const file = join(dir, `${name}.mjs`);
  const source = code
    .replace("'./wasm/js/outdoor-sound.js'", JSON.stringify(join(root, 'wasm/js/outdoor-sound.js')))
    .replace(/'target\/[^']+\.wasm'/, JSON.stringify(wasm));
  await writeFile(file, source);
  assert.equal(execFileSync('node', [file], { encoding: 'utf8' }).trim(), shown, `${name}: example output`);
}
console.log(`readme check: ${sections.size} function sections`);
