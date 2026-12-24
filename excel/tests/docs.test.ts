//! Tests that docs/excel.md equals the example output and source, and names every function.
import assert from "node:assert/strict";
import { spawnSync } from "node:child_process";
import { readFile } from "node:fs/promises";
import test from "node:test";
import { fileURLToPath } from "node:url";

const root = fileURLToPath(new URL("../..", import.meta.url));
const MARKER = "<!-- expected output of excel/examples/example.ts -->";

function wasmPath(): string {
  const path = process.env.RICEMATH_OUTDOOR_SOUND_WASM;
  assert.ok(path !== undefined && path !== "", "RICEMATH_OUTDOOR_SOUND_WASM is not set");
  return path;
}

/** The text of the first fenced block with `lang` after `from`. */
function block(text: string, from: number, lang: string): string {
  const open = `\`\`\`${lang}\n`;
  const start = text.indexOf(open, from);
  assert.ok(start >= 0, `no ${lang} block after offset ${String(from)}`);
  const end = text.indexOf("\n```", start + open.length);
  assert.ok(end >= 0, `the ${lang} block is not closed`);
  return text.slice(start + open.length, end);
}

await test("the example output equals the block after the marker", async (): Promise<void> => {
  const doc = await readFile(`${root}docs/excel.md`, "utf8");
  const at = doc.indexOf(MARKER);
  assert.ok(at >= 0, "docs/excel.md has no marker");
  const expected = block(doc, at, "text").split("\n");
  const run = spawnSync(
    process.execPath,
    ["--experimental-strip-types", "--no-warnings", `${root}excel/examples/example.ts`, wasmPath()],
    { encoding: "utf8" },
  );
  assert.equal(run.status, 0, run.stderr);
  const actual = run.stdout.replace(/\n$/, "").split("\n");
  for (let i = 0; i < Math.max(actual.length, expected.length); i += 1) {
    assert.equal(actual[i], expected[i], `output line ${String(i + 1)} differs`);
  }
});

await test("the ts block equals the source of the example", async (): Promise<void> => {
  const doc = await readFile(`${root}docs/excel.md`, "utf8");
  const source = await readFile(`${root}excel/examples/example.ts`, "utf8");
  const shown = block(doc, doc.indexOf(MARKER), "ts");
  assert.equal(`${shown}\n`, source);
});

await test("the document names every function and has its sections", async (): Promise<void> => {
  const doc = await readFile(`${root}docs/excel.md`, "utf8");
  const json = await readFile(`${root}excel/generated/functions.json`, "utf8");
  const ids = (JSON.parse(json) as { functions: { id: string }[] }).functions.map((f) => f.id);
  assert.equal(ids.filter((id) => !id.endsWith("_U")).length, 25);
  for (const id of ids) {
    const wanted = id.endsWith("_U") ? `\`OUTDOORSOUND.${id}\`` : `### \`OUTDOORSOUND.${id}\``;
    assert.ok(doc.includes(wanted), `docs/excel.md lacks ${id}`);
  }
  const sections = ["Status", "Install", "Quick start", "Functions", "Errors", "Number types"];
  sections.push("Accuracy", "Release notes", "Help", "Technical notes", "How it works");
  sections.push("Lint and tests", "Example");
  for (const name of sections) {
    assert.ok(new RegExp(`^#+ ${name}$`, "m").test(doc), `docs/excel.md lacks section ${name}`);
  }
  assert.ok(!doc.includes("TODO"), "docs/excel.md has a TODO");
  assert.ok(doc.includes("owner step"), "the sideload steps are not marked as owner steps");
});
