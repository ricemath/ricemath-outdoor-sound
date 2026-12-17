import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import test from 'node:test';
import { load } from '../../wasm/js/outdoor-sound.js';
import { engine, setEngine } from '../src/engine.ts';
import {
  molarConcentrationWaterVapour,
  relaxationFrequencyNitrogen,
  relaxationFrequencyOxygen,
  saturationPressureRatio,
} from '../src/functions.ts';

function wasmPath(): string {
  const path = process.env['RICEMATH_OUTDOOR_SOUND_WASM'];
  assert.ok(path !== undefined && path !== '', 'RICEMATH_OUTDOOR_SOUND_WASM is not set');
  return path;
}

await test('engine() before setEngine throws', (): void => {
  assert.throws(() => engine(), /setEngine/);
});

await test('functions equal the wrapper f64 members bit for bit', async (): Promise<void> => {
  const module = await load(await readFile(wasmPath()));
  setEngine(module);
  const f = module.f64;
  const same = (actual: number, expected: number): void => {
    assert.ok(Object.is(actual, expected), `${String(actual)} is not ${String(expected)}`);
  };
  same(saturationPressureRatio(293.15), f.saturationPressureRatio(293.15));
  same(
    molarConcentrationWaterVapour(50, 293.15, 101325),
    f.molarConcentrationWaterVapour(50, 293.15, 101325),
  );
  same(relaxationFrequencyOxygen(1.2, 101325), f.relaxationFrequencyOxygen(1.2, 101325));
  same(
    relaxationFrequencyNitrogen(1.2, 293.15, 101325),
    f.relaxationFrequencyNitrogen(1.2, 293.15, 101325),
  );
});

await test('an invalid input throws #NUM! naming the input', async (): Promise<void> => {
  setEngine(await load(await readFile(wasmPath())));
  assert.throws(() => saturationPressureRatio(-1), /#NUM! .*temperature/);
  assert.throws(() => molarConcentrationWaterVapour(101, 293.15, 101325), /relative_humidity/);
});
