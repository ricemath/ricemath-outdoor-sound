import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";
import test from "node:test";
import { load } from "../../wasm/js/outdoor-sound.js";
import { setEngine } from "../src/engine.ts";
import * as functions from "../src/functions.ts";
import { countFixtureRows, readResults, toBits, type ResultRow } from "./lib/fixtures.ts";

type Custom = (...args: unknown[]) => unknown;

const bound = new Map<string, Custom>(
  Object.entries(functions).filter((entry): entry is [string, Custom] => {
    return typeof entry[1] === "function";
  }),
);

function env(name: string): string {
  const value = process.env[name];
  assert.ok(value !== undefined && value !== "", `${name} is not set`);
  return value;
}

function camel(snake: string): string {
  return snake.replace(/_([a-z0-9])/g, (_, c: string) => c.toUpperCase());
}

/** Builds the custom function arguments from the flat argument list of a row. */
function build(name: string, a: number[]): unknown[] {
  switch (name) {
    case "barrier_path_difference":
      return [[a.slice(0, 2)], [a.slice(2, 4)], [a.slice(4, 6)]];
    case "receiver_level":
      return [a[0], a[1], [a.slice(2)]];
    case "a_weighted_level": {
      const n = a[0] ?? 0;
      return [[a.slice(1, 1 + n)], [a.slice(1 + n)]];
    }
    case "two_ray_excess_attenuation":
      return [...a.slice(0, 4), [a.slice(4, 6)]];
    case "plane_wave_reflection_coefficient":
      return [[a.slice(0, 2)], a[2]];
    default:
      return a;
  }
}

function mapped(status: number): string {
  const kind = status & 0xff;
  return kind === 1 || kind === 2 ? "#NUM!" : "#VALUE!";
}

const wasm = await readFile(env("RICEMATH_OUTDOOR_SOUND_WASM"));

await test("replay needs the results file", (): void => {
  env("RICEMATH_OUTDOOR_SOUND_RESULTS");
});

await test("every wrapper f64 member has one custom function", async (): Promise<void> => {
  const module = await load(wasm);
  const missing = Object.keys(module.f64).filter((m) => m !== "call" && !bound.has(m));
  assert.deepEqual(missing, [], `no custom function for member: ${missing.join(", ")}`);
});

await test("fixture files have the stated row counts", async (): Promise<void> => {
  assert.equal(await countFixtureRows("tests/fixtures/values.tsv"), 958);
  assert.equal(await countFixtureRows("tests/fixtures/values_f32.tsv"), 957);
});

await test("every R line of a bound function replays with equal bits", async (): Promise<void> => {
  const module = await load(wasm);
  setEngine(module);
  const rows: ResultRow[] = await readResults(env("RICEMATH_OUTDOOR_SOUND_RESULTS"));
  assert.equal(rows.length, 958, "f64 R line count");
  let replayed = 0;
  let unbound = 0;
  const differences: string[] = [];
  for (const row of rows) {
    const name = module.functionNames[row.fn];
    assert.ok(name !== undefined, `unknown function ${String(row.fn)}`);
    const custom = bound.get(camel(name));
    if (custom === undefined) {
      unbound += 1;
      continue;
    }
    replayed += 1;
    let actual: number[] = [];
    let error = "";
    try {
      const result = custom(...build(name, row.args));
      actual = typeof result === "number" ? [result] : (result as number[][]).flat();
    } catch (caught) {
      error = caught instanceof Error ? caught.message : String(caught);
    }
    const label = `${name} ${row.args.map(toBits).join(";")}`;
    if (row.status !== 0) {
      if (!error.startsWith(mapped(row.status))) {
        differences.push(`${label}: expected ${mapped(row.status)}, got ${error}`);
      }
    } else if (
      error !== "" ||
      actual.map(toBits).join(";") !== row.expected.map(toBits).join(";")
    ) {
      differences.push(
        `${label}: expected ${row.expected.join(";")}, got ${actual.join(";")} ${error}`,
      );
    }
  }
  console.log(`replayed ${String(replayed)} lines; ${String(unbound)} lines of unbound functions`);
  assert.deepEqual(differences.slice(0, 20), []);
  assert.equal(unbound, 0, "part 2 binds every function");
});
