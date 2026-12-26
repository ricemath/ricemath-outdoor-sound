// Given measured inputs, the JavaScript wrapper agrees with tests/data/uncertain_reference.tsv, keeps plain
// calls unchanged, rejects invalid inputs and reports limits, corners and unavailable outputs.
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { load, OutdoorSoundError } from '../js/outdoor-sound.js';

console.warn = () => {};
const m = await load(await readFile(process.argv[2] ?? 'target/wasm/ricemath_outdoor_sound_wasm.wasm'));
const camel = (s) => s.replace(/_([a-z0-9])/g, (_, c) => c.toUpperCase());
const rec = (value, stdDev) => ({ value, stdDev });
const bits = (x) => { const v = new DataView(new ArrayBuffer(8)); v.setFloat64(0, x); return v.getBigUint64(0); };
const close = (a, b, what) => assert.ok(Math.abs(a - b) <= 1e-9 * Math.max(Math.abs(b), 1e-12) + 1e-300, `${what}: ${a} vs ${b}`);

// Build the argument list in the original argument order from flat items.
function build(fn, items) {
  const [i0, i1, i2, i3, i4, i5] = items;
  switch (fn) {
    case 'barrier_path_difference': return [{ x: i0, y: i1 }, { x: i2, y: i3 }, { x: i4, y: i5 }];
    case 'two_ray_excess_attenuation': return [i0, i1, i2, i3, { re: i4, im: i5 }];
    case 'plane_wave_reflection_coefficient': return [{ re: i0, im: i1 }, i2];
    default: return items;
  }
}
const plainOf = (x) => (typeof x === 'number' ? x : x.value ?? { re: plainOf(x.re), im: plainOf(x.im), x: x.x && plainOf(x.x), y: x.y && plainOf(x.y) });
function plainArgs(fn, values) { return build(fn, values); }

// Scenario: JavaScript matches the uncertainty reference.
const lines = (await readFile('tests/data/uncertain_reference.tsv', 'utf8')).trimEnd().split('\n').filter((l) => !l.startsWith('#'));
let checked = 0;
for (const precision of ['f64']) {
  for (const line of lines) {
    const [label, vs, ss, gs, sd] = line.split('\t');
    const [fn, part] = label.split('.');
    const values = vs.split(',').map(Number);
    const stds = ss.split(',').map(Number);
    const member = camel(fn);
    const measured = values.map((v, i) => (i === 0 && stds[i] === 0 ? v : rec(v, stds[i])));
    const result = m[precision][member](...build(fn, measured));
    const out = part ? result[part] : result;
    const plain = m[precision][member](...plainArgs(fn, values));
    assert.equal(bits(out.value), bits(part ? plain[part] : plain), `${label} value bits`);
    close(out.stdDev, Number(sd), `${label} stdDev`);
    gs.split(',').forEach((g, i) => close(out.gradient[i], Number(g), `${label} gradient ${i}`));
    // Zero deviation inputs give zero output deviation and the same value.
    const exact = m[precision][member](...build(fn, values.map((v) => rec(v, 0))));
    assert.equal((part ? exact[part] : exact).stdDev, 0, `${label} exact stdDev`);
    checked += 1;
  }
}
assert.ok(checked >= 60, `rows checked: ${checked}`);

// Scenario: Plain JavaScript calls stay unchanged.
for (const precision of ['f64', 'f32']) {
  const p = m[precision];
  assert.equal(bits(p.kurzeAndersonAttenuation(2)), bits(p.call('kurze_anderson_attenuation', [2])));
  assert.equal(typeof p.kurzeAndersonAttenuation(2), 'number');
  assert.equal(p.delanyBazleyImpedance(1000, 20000).re, p.call('delany_bazley_impedance', [1000, 20000]).re);
  assert.equal(typeof p.barrierPathDifference({ x: 0, y: 0 }, { x: 10, y: 0.5 }, { x: 30, y: 1.5 }), 'number');
}

// Scenario: JavaScript rejects invalid inputs.
const rejects = (fn, pattern) => assert.throws(fn, (e) => e instanceof OutdoorSoundError && pattern.test(e.message), String(pattern));
for (const bad of [-1, Infinity, NaN]) rejects(() => m.f64.kurzeAndersonAttenuation(rec(2, bad)), /stdDev/);
rejects(() => m.f64.kurzeAndersonAttenuation({ constructor: { name: 'Uncertain' }, mean: 2, std: 1 }), /correlation/);
class Uncertain { constructor() { this.mean = 293; this.std = 1; } }
rejects(() => m.f64.kurzeAndersonAttenuation(new Uncertain()), /correlation/);
rejects(() => m.f64.molarConcentrationWaterVapour(50, rec(-5, 1), 101325), /temperature/);
rejects(() => m.f64.receiverLevel(rec(90, 1), 3, [1, 2]), /no uncertainty form/);
rejects(() => m.f64.divergenceBetween(rec(1, 0.1), rec(10, 1), { correlation: [[1, 0.5], [0.5, 2]] }), /correlation/);

// Scenario: JavaScript reports input limits.
const warned = [];
const original = () => {};
console.warn = (...a) => warned.push(a.join(' '));
const near = m.f64.molarConcentrationWaterVapour(50, rec(1, 1), 101325);
console.warn = original;
assert.deepEqual([...near.warnings], ['near_limit: temperature']);
assert.ok(warned.some((w) => w.includes('near_limit: temperature')), 'console.warn names the input');
assert.ok(Number.isFinite(near.stdDev) && near.gradient.length >= 1);

// Scenario: Corners preserve whole gradients (kurze_anderson at N = 0 is a corner).
{
  const corner = m.f64.kurzeAndersonAttenuation(rec(0, 0.1));
  assert.ok(corner.stdDev > 0 && corner.warnings.some((w) => w.startsWith('near_limit')));
  const zero = m.f64.kurzeAndersonAttenuation(rec(0, 0));
  assert.equal(zero.stdDev, 0);
}

// Correlated gradients use the covariance formula g^T C g.
{
  const indep = m.f64.divergenceBetween(rec(1, 0.05), rec(10, 1));
  const [g0, g1] = indep.gradient;
  close(indep.stdDev, Math.hypot(g0 * 0.05, g1 * 1), 'independent stdDev');
  const full = m.f64.divergenceBetween(rec(1, 0.05), rec(10, 1), { correlation: [[1, 1], [1, 1]] });
  close(full.stdDev, Math.abs(g0 * 0.05 + g1 * 1), 'correlated stdDev');
  const flat = m.f64.divergenceBetween(rec(1, 0.05), rec(10, 1), { correlation: [1, 1, 1, 1] });
  close(flat.stdDev, full.stdDev, 'flat correlation');
}

// Scenario: JavaScript reports jumps (an unavailable only output raises an error).
rejects(() => m.f64.barrierPathDifference({ x: rec(0, 0.1), y: 0 }, { x: 0, y: 0 }, { x: 30, y: 1.5 }), /unavailable/);
const lowLevel = m.f64.propagate('kurze_anderson_attenuation', [2], [0.5]);
assert.ok(lowLevel.stdDev > 0);
console.log(`uncertain.mjs ok (${checked} reference rows)`);
