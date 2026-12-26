// Given native fixture results, every WebAssembly status, detail field and result bit agrees.
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { load, OutdoorSoundError } from '../js/outdoor-sound.js';

const module = await WebAssembly.compile(await readFile(process.argv[3] ?? 'target/wasm/ricemath_outdoor_sound_wasm.wasm'));
assert.deepEqual(WebAssembly.Module.imports(module), [], 'module has no imports');
const m = await load(module);
const view = new DataView(new ArrayBuffer(8));
function number(hex) {
  assert.match(hex, /^[0-9a-f]{16}$/);
  view.setBigUint64(0, BigInt(`0x${hex}`));
  return view.getFloat64(0);
}
function bits(value) {
  view.setFloat64(0, value);
  return view.getBigUint64(0).toString(16).padStart(16, '0');
}
const list = (text) => text === '-' ? [] : text.split(';').map(number);
const packed = (value) => (typeof value === 'number' ? [value] : [value.re, value.im]).map(bits).join(';');
const lines = (await readFile(process.argv[2] ?? 'target/wasm/fixture_results.tsv', 'utf8')).trimEnd().split('\n');
const end = lines.pop();
assert.equal(end, `END ${lines.length}`, 'END count');
const counts = { f64: 0, f32: 0 };
const seen = { f64: new Set(), f32: new Set() };
let differences = 0;
for (const line of lines) {
  const columns = line.split('\t');
  assert.equal(columns.length, 8);
  const [tag, precision, fn, id, args, expected, status, field] = columns;
  assert.equal(tag, 'R');
  assert.ok(Object.hasOwn(counts, precision));
  assert.match(fn, /^(0|[1-9][0-9]*)$/);
  const name = m.functionNames[Number(fn)];
  assert.ok(name, `unknown function ${fn}`);
  counts[precision] += 1;
  assert.match(id, new RegExp(`^${counts[precision]}:(-|re|im)$`));
  seen[precision].add(Number(fn));
  let actual = '-', actualStatus = 0, actualField = '-';
  try {
    actual = packed(m[precision].call(name, list(args)));
  } catch (error) {
    if (!(error instanceof OutdoorSoundError)) throw error;
    actualStatus = error.status;
    actualField = error.input || '-';
  }
  if (actual !== expected || String(actualStatus) !== status || actualField !== field) {
    differences += 1;
    if (differences <= 20) console.error(`${precision} ${name} ${id}: expected ${expected}/${status}/${field}, got ${actual}/${actualStatus}/${actualField}`);
  }
}
assert.deepEqual(counts, { f64: 728, f32: 728 }, 'every fixture row is present');
for (const precision of ['f64', 'f32']) {
  assert.equal(seen[precision].size, m.functionNames.length - 5, `${precision}: every function that stays has a row (5 withdrawn have none)`);
  const api = m[precision];
  // Scalar, point, and two-slice members exercise the wrapper's argument forms.
  for (const [member, name, args, flat] of [
    ['pointSourceLevel', 'point_source_level', [90, 2, 10], [90, 2, 10]],
    ['barrierPathDifference', 'barrier_path_difference', [{ x: 0, y: 1 }, { x: 5, y: 3 }, { x: 10, y: 1 }], [0, 1, 5, 3, 10, 1]],
    ['aWeightedLevel', 'a_weighted_level', [[60, 70], [-3, 1]], [2, 60, 70, -3, 1]],
  ]) assert.equal(packed(api[member](...args)), packed(api.call(name, flat)), member);
}
assert.equal(differences, 0, `${differences} fixture differences`);
console.log(`wasm replay: ${lines.length} fixture rows with equal bits`);
