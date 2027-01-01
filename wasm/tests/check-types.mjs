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
// A member may have an overload for measured inputs; the plain signature comes first.
const signatures = [...body.matchAll(/^\s*(\w+)\s*\(([^)]*)\)/gm)];
const members = [...new Set(signatures.map((m) => m[1]))].sort();
for (const name of members.filter((n) => n !== 'call' && n !== 'propagate')) {
  const own = signatures.filter((m) => m[1] === name);
  assert.ok(own.length <= 2, `${name}: at most a plain and an uncertain signature`);
  if (/RatioInput|RatioComplex/.test(own[0][2])) {
    assert.ok(name.endsWith('Ratio'), `${name}: exact input member ending`);
  } else {
    assert.ok(!/Input|Measured|Uncertain/.test(own[0][2]), `${name}: plain signature first`);
  }
}
const m = await api.load(await readFile(process.argv[2] ?? 'target/wasm/ricemath_outdoor_sound_wasm.wasm'));
assert.equal(typeof m.f64.propagate, 'function', 'propagate exists but is not enumerable');
assert.ok(!Object.keys(m.f64).includes('propagate'), 'propagate is not listed as a function member');
members.splice(members.indexOf('propagate'), 1);
assert.deepEqual(members,Object.keys(m.f64).sort(), 'Functions members');
assert.deepEqual(members, Object.keys(m.f32).sort(), 'f32 members');
assert.ok(!('private' in pkg), 'the package is public');
for (const key of ['dependencies', 'devDependencies', 'peerDependencies', 'optionalDependencies']) {
  assert.equal(Object.keys(pkg[key] ?? {}).length, 0, key);
}
console.log(`types check: ${names(js).length} value exports, ${members.length} Functions members`);
await import('./check-readme.mjs');
