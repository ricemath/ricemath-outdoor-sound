// Given the number-form catalogue, every supported wasm form exists and preserves its numeric contract.
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { test } from 'node:test';
import { load } from '../js/outdoor-sound.js';

const root = new URL('../../', import.meta.url);
const bytes = await readFile(new URL('target/wasm/ricemath_outdoor_sound_wasm.wasm', root));
const m = await load(bytes);
const text = await readFile(new URL('docs/number-forms.tsv', root), 'utf8');
const [header, ...lines] = text.trimEnd().split('\n').map((line) => line.split('\t'));
const rows = lines.map((line) => Object.fromEntries(header.map((key, i) => [key, line[i] ?? ''])));
const camel = (name) => name.replace(/_([a-z0-9])/g, (_, c) => c.toUpperCase());

function checkCoverage(api, page) {
  for (const row of rows) {
    for (const [kind, suffix] of [['f32', 'F32'], ['ratio', 'Ratio'], ['integer', 'I64']]) {
      if (row[kind] === '-') continue;
      const member = camel(row.function) + suffix;
      if (typeof api[member] !== 'function') assert.ok(page.includes('`' + member + '`'), `missing ${member} or page reason`);
    }
  }
}

test('catalogue coverage names every available form or its page exception', async () => {
  const page = await readFile(new URL('wasm/js/README.md', root), 'utf8');
  checkCoverage(m.f64, page);
  checkCoverage(m.f32, page);
});

test('coverage fails when a generated form disappears', async () => {
  const page = await readFile(new URL('wasm/js/README.md', root), 'utf8');
  for (const ending of ['F32', 'Ratio', 'I64']) {
    const incomplete = { ...m.f64 };
    const member = 'pointSourceLevel' + ending;
    delete incomplete[member];
    assert.throws(() => checkCoverage(incomplete, page), new RegExp(`missing ${member}`));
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

// Parse only the literal example syntax in the catalogue, without executing its text.
function example(text) {
  const json = '[' + text.replace(/Complex::new\(([^,()]+),\s*([^()]+)\)/g, '{"re":$1,"im":$2}')
    .replace(/_f(?:32|64)/g, '').replaceAll('_', '').replace(/&(?=\[)/g, '') + ']';
  return JSON.parse(json);
}
function mapComponents(value, convert) {
  if (Array.isArray(value)) return value.map((v) => mapComponents(v, convert));
  if (value !== null && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, v]) => [key, mapComponents(v, convert)]));
  return convert(value);
}
function asRatio(value) {
  const [whole, decimals = ''] = String(value).split('.');
  return decimals ? { num: BigInt(whole + decimals), den: 10n ** BigInt(decimals.length) } : BigInt(value);
}
for (const row of rows.filter((r) => r.example && m.functionNames.includes(r.function))) {
  const member = camel(row.function);
  for (const precision of ['f64', 'f32']) {
    test(`${precision}.${member} forms use the catalogue example`, () => {
      const api = m[precision];
      const args = example(row.example);
      if (row.f32 !== '-') {
        assert.equal(typeof api[member + 'F32'], 'function');
        const rounded = mapComponents(args, Math.fround);
        assert.deepEqual(api[member + 'F32'](...args), m.f32[member](...rounded));
      }
      if (typeof api[member + 'Ratio'] === 'function') {
        const exactArgs = mapComponents(args, asRatio);
        const actual = api[member + 'Ratio'](...exactArgs);
        if (row.ratio === 'exact') assert.deepEqual(actual, { num: 4n, den: 1n });
        else assert.deepEqual(actual, api[member](...args));
      }
      if (typeof api[member + 'I64'] === 'function') {
        // Whole inputs use the nearest integer, with a nonzero fraction rounded away from zero.
        const wholeArgs = mapComponents(args, (x) => x === 0 ? 0 : Math.sign(x) * Math.ceil(Math.abs(x)));
        const integerArgs = mapComponents(wholeArgs, BigInt);
        const actual = api[member + 'I64'](...integerArgs);
        if (row.ratio === 'exact') assert.deepEqual(actual, { num: 2n, den: 1n });
        else assert.deepEqual(actual, api[member](...wholeArgs));
      }
    });
  }
}

test('exact-input forms validate component types, endpoints and complex inputs', () => {
  for (const invalid of [1, '1', null, { num: 1n, den: 2 }, { num: 1, den: 2n }, { num: 1n, den: 1n << 63n }, -(1n << 63n) - 1n]) {
    assert.throws(() => m.f64.fresnelNumberRatio(invalid, 1n));
  }
  assert.throws(() => m.f64.fresnelNumberI64({ num: 1n, den: 1n }, 1n));
  assert.deepEqual(m.f64.fresnelNumberRatio(-(1n << 63n), 2n), { num: -(1n << 63n), den: 1n });
  assert.throws(() => m.f64.fresnelNumberRatio((1n << 63n) - 1n, 1n));
  assert.throws(() => m.f64.fresnelNumberRatio(1n, -1n));
  assert.deepEqual(m.f64.planeWaveReflectionCoefficientRatio({ re: 1n, im: 0n }, 1n), m.f64.planeWaveReflectionCoefficient({ re: 1, im: 0 }, 1));
  assert.throws(() => m.f64.planeWaveReflectionCoefficientRatio({ re: 1n, im: { num: 1n, den: 0n } }, 1n));
});

test('catalogue-disabled forms are absent and available forms are exercised', () => {
  for (const row of rows.filter((r) => m.functionNames.includes(r.function))) {
    const member = camel(row.function);
    for (const [kind, suffix] of [['f32', 'F32'], ['ratio', 'Ratio'], ['integer', 'I64']]) {
      if (row[kind] === '-') assert.equal(m.f64[member + suffix], undefined, member + suffix);
      // The closed functions have no value example; every active member must have one.
      if (typeof m.f64[member + suffix] === 'function' && row.ratio !== '-') assert.ok(row.example, member + suffix);
    }
  }
});

test('rounded ratio conversion checks integers after reduction', () => {
  assert.throws(() => m.f64.pointSourceLevelRatio({ num: -9007199254740993n, den: -1n }, 1n, 1n), RangeError);
  assert.equal(m.f64.pointSourceLevelRatio({ num: 4n, den: 2n }, 1n, 1n), m.f64.pointSourceLevel(2, 1, 1));
  const exactlyRepresentable = 1n << 60n;
  assert.equal(m.f64.pointSourceLevelI64(exactlyRepresentable, 1n, 1n), m.f64.pointSourceLevel(Number(exactlyRepresentable), 1, 1));
  assert.throws(() => m.f64.pointSourceLevelRatio(90n, 1n, 1n, 1n), TypeError);
});
