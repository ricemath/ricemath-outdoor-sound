//! Tests of the add-in tool (metadata, manifest check) and of the association map.
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { cp, mkdtemp, readFile, rm, writeFile } from "node:fs/promises";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";
import { associations } from "../src/register.ts";

const excel = fileURLToPath(new URL("..", import.meta.url));

/** Runs the tool in a temporary copy of `excel/` with one text of one file replaced. */
async function runChanged(
  file: string,
  from: string,
  to: string,
  args: string[],
): Promise<{ status: number | null; stderr: string }> {
  const root = await mkdtemp(join(tmpdir(), "addin-"));
  try {
    await cp(excel, join(root, "excel"), { recursive: true });
    const path = join(root, "excel", file);
    const text = await readFile(path, "utf8");
    assert.ok(text.includes(from), `${file} does not hold ${from}`);
    await writeFile(path, text.replace(from, to));
    const tool = join(root, "excel/tools/addin.mjs");
    return spawnSync(process.execPath, [tool, ...args], { encoding: "utf8" });
  } finally {
    await rm(root, { recursive: true, force: true });
  }
}

/** Runs the tool on an unchanged copy. */
const runSame = (args: string[]): Promise<{ status: number | null; stderr: string }> =>
  runChanged("package.json", "private", "private", args);

await test("functions.json matches the JSDoc and holds 25 functions", async (): Promise<void> => {
  const run = await runSame(["functions-json", "--check"]);
  assert.equal(run.status, 0, run.stderr);
  const json = await readFile(join(excel, "generated/functions.json"), "utf8");
  const list = (JSON.parse(json) as { functions: { id: string }[] }).functions;
  assert.equal(list.filter((f) => !f.id.endsWith("_U")).length, 25);
  assert.ok(json.endsWith("}\n"));
});

await test("a changed @param text fails --check naming the function", async (): Promise<void> => {
  const args = ["functions-json", "--check"];
  const run = await runChanged("src/functions.ts", "Wavelength in m", "Wave length in m", args);
  assert.equal(run.status, 1);
  assert.match(run.stderr, /FRESNEL_NUMBER.*line \d+/);
});

await test("a missing @param text or description names the function", async (): Promise<void> => {
  const faults = [
    ["@param fresnelNumber Fresnel number, finite.", "@param fresnelNumber"],
    ["* Barrier attenuation by the Kurze-Anderson formula.", "*"],
  ] as const;
  for (const [from, to] of faults) {
    const run = await runChanged("src/functions.ts", from, to, ["functions-json"]);
    assert.equal(run.status, 1);
    assert.match(run.stderr, /KURZE_ANDERSON_ATTENUATION/);
  }
});

await test("check-manifest passes, and fails on each fault", async (): Promise<void> => {
  const good = await runSame(["check-manifest"]);
  assert.equal(good.status, 0, good.stderr);
  const faults: [string, string, RegExp][] = [
    ['DefaultValue="OUTDOORSOUND"', 'DefaultValue="OTHER"', /namespace/],
    ["functions.json", "missing.json", /missing\.json/],
    ["<Version>0.1.0.0", "<Version>0.2.0.0", /Version/],
    ["<Id>", "<Id>x", /GUID/],
    ["</Hosts>", "</Host>", /well formed/],
  ];
  for (const [from, to, message] of faults) {
    const run = await runChanged("manifest.xml", from, to, ["check-manifest"]);
    assert.equal(run.status, 1, to);
    assert.match(run.stderr, message);
  }
});

await test("the association map holds every id of functions.json only", async (): Promise<void> => {
  const json = await readFile(join(excel, "generated/functions.json"), "utf8");
  const { functions } = JSON.parse(json) as { functions: { id: string }[] };
  assert.deepEqual(Object.keys(associations).sort(), functions.map((f) => f.id).sort());
});
