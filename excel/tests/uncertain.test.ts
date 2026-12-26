//! Tests of the _U functions: the reference table, the bits of the value, empty cells, notes and errors.
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";
import { load } from "../../wasm/js/outdoor-sound.js";
import { setEngine } from "../src/engine.ts";
import * as functions from "../src/functions.ts";
import * as uncertain from "../src/functions_u.ts";

const wasmFile =
  process.env.RICEMATH_OUTDOOR_SOUND_WASM ??
  new URL("../../target/wasm/ricemath_outdoor_sound_wasm.wasm", import.meta.url);
setEngine(await load(await readFile(wasmFile)));

const camel = (snake: string): string =>
  snake.replace(/_([a-z0-9])/g, (_, c: string) => c.toUpperCase());
const numbers = (text: string): number[] => text.split(",").map(Number);
/** Cell arguments of a row, as the plain function takes them. */
const shapes: Record<string, (a: number[]) => unknown[]> = {
  barrier_path_difference: (a) => [[a.slice(0, 2)], [a.slice(2, 4)], [a.slice(4, 6)]],
  two_ray_excess_attenuation: (a) => [...a.slice(0, 4), [a.slice(4, 6)]],
  plane_wave_reflection_coefficient: (a) => [[a.slice(0, 2)], a[2]],
};
const shape = (name: string, a: number[]): unknown[] => shapes[name]?.(a) ?? a;
type Fn = (...a: unknown[]) => unknown;
const pick = (table: object, key: string): Fn => {
  const found = (table as Record<string, Fn | undefined>)[key];
  if (found === undefined) throw new Error(`missing ${key}`);
  return found;
};
const plain = (name: string): Fn => pick(functions, camel(name));
const withStd = (name: string): Fn => pick(uncertain, `${camel(name)}U`);
const same = (a: number, b: number): boolean => Object.is(a, b);

await test("every row of the reference table agrees with the _U function", async (): Promise<void> => {
  const text = await readFile(
    new URL("../../tests/data/uncertain_reference.tsv", import.meta.url),
    "utf8",
  );
  let checked = 0;
  for (const line of text.split("\n").filter((l) => l !== "" && !l.startsWith("#"))) {
    const [label = "", values = "", devs = "", , want = ""] = line.split("\t");
    const [name = "", part] = label.split(".");
    const v = numbers(values);
    const s = numbers(devs);
    const rows = withStd(name)(...shape(name, v), ...shape(name, s)) as number[][];
    const row = rows[part === "im" ? 1 : 0] ?? [];
    const expected = Number(want);
    const got = row[1] ?? Number.NaN;
    assert.ok(
      Math.abs(got - expected) <= 1e-9 * Math.abs(expected) + 1e-15,
      `${label}: ${String(got)} vs ${want}`,
    );
    const base = plain(name)(...shape(name, v));
    const value =
      typeof base === "number" ? base : ((base as number[][])[0] ?? [])[part === "im" ? 1 : 0];
    assert.ok(same(row[0] ?? Number.NaN, value ?? Number.NaN), `${label}: value bits differ`);
    checked += 1;
  }
  assert.equal(checked, 60);
});

await test("an empty standard deviation cell counts as 0 and an exact input gives std_dev 0", (): void => {
  const rows = uncertain.fresnelNumberU(
    0.5,
    0.25,
    "" as unknown as number,
    "" as unknown as number,
  );
  assert.deepEqual(rows, [[functions.fresnelNumber(0.5, 0.25), 0, ""]]);
});

await test("a result with two outputs has two rows", (): void => {
  const rows = uncertain.delanyBazleyImpedanceU(1000, 1e6, 10, 1e4);
  assert.equal(rows.length, 2);
  assert.equal(rows[0]?.length, 3);
});

await test("near_limit gives the full result and a note that names the input", (): void => {
  const rows = uncertain.molarConcentrationWaterVapourU(50, 1, 101325, 2, 0.6, 300);
  const row = rows[0] ?? [];
  assert.equal(typeof row[0], "number");
  assert.match(String(row[2]), /near_limit: temperature/);
});

await test("a bad standard deviation is an error that names std_dev", (): void => {
  for (const bad of [-1, Number.NaN, Number.POSITIVE_INFINITY]) {
    assert.throws(
      () => uncertain.molarConcentrationWaterVapourU(50, 293.15, 101325, 2, bad, 300),
      /std_dev/,
    );
  }
});

await test("a nominal value outside the range is an error as in the plain call", (): void => {
  assert.throws(() => uncertain.molarConcentrationWaterVapourU(50, -5, 101325, 2, 1, 300), /#NUM!/);
  assert.throws(() => functions.molarConcentrationWaterVapour(50, -5, 101325), /#NUM!/);
});
