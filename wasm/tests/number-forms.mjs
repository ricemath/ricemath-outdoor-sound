// Given the number-form catalogue, every supported wasm form exists and preserves its numeric contract.
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import { load } from '../js/outdoor-sound.js';

const root = new URL('../../', import.meta.url);
const bytes = await readFile(new URL('target/wasm32-unknown-unknown/release/ricemath_outdoor_sound_wasm.wasm', root));
const m = await load(bytes);
const text = await readFile(new URL('docs/number-forms.tsv', root), 'utf8');
const [header, ...lines] = text.trimEnd().split('\n').map((line) => line.split('\t'));
const rows = lines.map((line) => Object.fromEntries(header.map((key, i) => [key, line[i] ?? ''])));
const camel = (name) => name.replace(/_([a-z0-9])/g, (_, c) => c.toUpperCase());

test('catalogue coverage names every available form or its page exception', async () => {
  const page = await readFile(new URL('wasm/js/README.md', root), 'utf8');
  for (const row of rows) {
    for (const [kind, suffix] of [['f32', 'F32'], ['ratio', 'Ratio'], ['integer', 'I64']]) {
      if (row[kind] === '-') continue;
      const member = camel(row.function) + suffix;
      if (typeof m.f64[member] !== 'function') assert.ok(page.includes('`' + member + '`'), `missing ${member} or page reason`);
    }
  }
});

test('rounded forms reject integers above the safe number range and invalid ratios', () => {
  assert.throws(() => m.f64.pointSourceLevelRatio(9007199254740993n, 1n, 1n));
  assert.throws(() => m.f64.pointSourceLevelI64(9007199254740993n, 1n, 1n));
  assert.throws(() => m.f64.pointSourceLevelRatio(90n, { num: 1n, den: 0n }, 1n));
  assert.throws(() => m.f64.pointSourceLevelRatio(1n << 63n, 1n, 1n));
});

test('exact ratios retain 2^53 + 1 and normalize the result', () => {
  assert.deepEqual(m.f64.fresnelNumberRatio(9007199254740993n, 2n), { num: 9007199254740993n, den: 1n });
  assert.deepEqual(m.f64.fresnelNumberRatio({ num: -1n, den: -2n }, { num: 1n, den: 4n }), { num: 4n, den: 1n });
  assert.throws(() => m.f64.fresnelNumberRatio(1n, { num: 1n, den: 0n }));
  assert.throws(() => m.f64.fresnelNumberRatio(1n, 0n));
});

test('F32 rounds inputs and result and rejects input overflow through core validation', () => {
  assert.equal(m.f64.fresnelNumberF32(0.1, 0.3), m.f32.fresnelNumber(Math.fround(0.1), Math.fround(0.3)));
  assert.throws(() => m.f64.pointSourceLevelF32(90, 1, 1e40));
});
