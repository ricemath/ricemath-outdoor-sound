// Given declarations and a built module, their value exports and precision members agree.
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import * as api from '../js/outdoor-sound.js';

const read = (path) => readFile(new URL(path, import.meta.url), 'utf8');
const js = await read('../js/outdoor-sound.js');
const declarations = await read('../js/outdoor-sound.d.ts');
const pkg = JSON.parse(await read('../js/package.json'));
const names = (text) => [...text.matchAll(/^export\s+(?:async\s+)?(?:const|let|var|class|function)\s+(\w+)/gm)].map((m) => m[1]).sort();
assert.doesNotMatch(js, /\bexport\s*(?:\{|default\b)/);
assert.deepEqual(names(js), Object.keys(api).sort(), 'JavaScript value exports');
assert.deepEqual(names(declarations), Object.keys(api).sort(), 'declared value exports');
const body = declarations.match(/export interface Functions\s*\{([^}]+)\}/)?.[1];
assert.ok(body, 'Functions interface exists');
const members = [...body.matchAll(/^\s*(\w+)\s*\(/gm)].map((m) => m[1]).sort();
const m = await api.load(await readFile(process.argv[2] ?? 'target/wasm/ricemath_outdoor_sound_wasm.wasm'));
assert.deepEqual(members, Object.keys(m.f64).sort(), 'Functions members');
assert.deepEqual(members, Object.keys(m.f32).sort(), 'f32 members');
assert.ok(!('private' in pkg), 'the package is public');
for (const key of ['dependencies', 'devDependencies', 'peerDependencies', 'optionalDependencies']) {
  assert.equal(Object.keys(pkg[key] ?? {}).length, 0, key);
}
console.log(`types check: ${names(js).length} value exports, ${members.length} Functions members`);
await import('./check-readme.mjs');
