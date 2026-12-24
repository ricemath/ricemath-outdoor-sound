// Add-in tool (standard library only): functions-json [--check], check-manifest, build <out>.
import { execFileSync } from "node:child_process";
import { copyFileSync, existsSync, mkdirSync } from "node:fs";
import { readFileSync, readdirSync, writeFileSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const excel = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const root = resolve(excel, "..");
const METADATA = join(excel, "generated/functions.json");
const HOST = "https://localhost:3000/";
const WASM = "ricemath_outdoor_sound_wasm.wasm";
const TYPES = new Map([
  ["number", "scalar"],
  ["N", "scalar"],
  ["number[][]", "matrix"],
  ["R", "matrix"],
  ["U", "matrix"],
]);

const read = (path) => readFileSync(path, "utf8");
const sources = () =>
  readdirSync(join(excel, "src"))
    .filter((f) => f.endsWith(".ts"))
    .sort();

function valueType(type, name) {
  const dimensionality = TYPES.get(type.trim());
  if (dimensionality === undefined) throw new Error(`${name}: unsupported type ${type.trim()}`);
  return { type: "number", dimensionality };
}

/** Reads one `@customfunction` block and the signature after it. */
function entry(comment, code) {
  const lines = comment.split("\n").map((l) => l.replace(/^\s*\*? ?/, "").trim());
  const sections = lines
    .join("\n")
    .trim()
    .split(/\n(?=@)/);
  const description = sections[0].startsWith("@") ? "" : sections[0].replace(/\s+/g, " ").trim();
  const id = /@customfunction[ \t]+(\S+)/.exec(comment)?.[1];
  const signature = /^\s*export function \w+\(([^)]*)\)\s*:\s*([^{]+)\{/.exec(code);
  if (id === undefined || signature === null) {
    throw new Error(`${id ?? "@customfunction"}: needs an id and an exported function after it`);
  }
  if (description === "") throw new Error(`${id}: no description`);
  const texts = new Map();
  for (const section of sections) {
    const param = /^@param\s+(\w+)([\s\S]*)$/.exec(section);
    if (param) texts.set(param[1], param[2].replace(/\s+/g, " ").trim());
  }
  const parameters = signature[1]
    .split(",")
    .filter((p) => p.trim() !== "")
    .map((p) => {
      const [name, type = ""] = p.split(":").map((s) => s.trim());
      if (!texts.get(name)) throw new Error(`${id}: @param ${name} has no text`);
      return { name, description: texts.get(name), ...valueType(type, id) };
    });
  return { id, name: id, description, parameters, result: valueType(signature[2], id) };
}

function metadata() {
  const functions = [];
  for (const file of sources()) {
    const text = read(join(excel, "src", file));
    for (const match of text.matchAll(/\/\*\*((?:(?!\*\/)[\s\S])*)\*\//g)) {
      const comment = match[1];
      if (!/^\s*\*?\s*@customfunction\b/m.test(comment)) continue;
      if (comment.includes("Reserved ABI member")) continue;
      functions.push(entry(comment, text.slice(match.index + match[0].length)));
    }
  }
  return `${JSON.stringify({ functions }, null, 2)}\n`;
}

function functionsJson(check) {
  const wanted = metadata();
  if (!check) {
    mkdirSync(dirname(METADATA), { recursive: true });
    writeFileSync(METADATA, wanted);
    return;
  }
  const actual = existsSync(METADATA) ? read(METADATA) : "";
  if (actual === wanted) return;
  const want = wanted.split("\n");
  const have = actual.split("\n");
  let line = 0;
  while (line < want.length && want[line] === have[line]) line += 1;
  const ids = want
    .slice(0, line + 1)
    .join("\n")
    .match(/"id": "[^"]+"/g);
  throw new Error(
    `functions.json is stale at ${ids?.at(-1) ?? "file start"}, line ${line + 1}: ` +
      `expected ${want[line] ?? "end of file"}, found ${have[line] ?? "end of file"}`,
  );
}

/** Returns the XML without comments; throws when the tags do not nest. */
function wellFormed(xml) {
  const fail = (what) => {
    throw new Error(`manifest.xml is not well formed: ${what}`);
  };
  const body = xml.replace(/<!--[\s\S]*?-->/g, "").replace(/^\s*<\?xml[^?]*\?>/, "");
  if (/&(?!(amp|lt|gt|quot|apos|#\d+|#x[0-9a-fA-F]+);)/.test(body)) fail("bare &");
  const tag = /<(\/?)([A-Za-z_][\w:.-]*)((?:\s+[\w:.-]+\s*=\s*"[^"<]*")*)\s*(\/?)>/g;
  if (body.replace(tag, "").includes("<")) fail("bad tag");
  const open = [];
  let roots = 0;
  for (const [, close, name, attributes, empty] of body.matchAll(tag)) {
    if (close) {
      if (open.pop() !== name || attributes || empty) fail(`unexpected </${name}>`);
      continue;
    }
    if (open.length === 0) roots += 1;
    if (!empty) open.push(name);
  }
  if (open.length > 0 || roots !== 1) fail("unclosed element or more than one root");
  return body;
}

/** The paths, relative to the output folder, of the resource URLs of the manifest. */
function resources(xml) {
  return [...xml.matchAll(/DefaultValue="(https?:[^"]*)"/g)].map(([, url]) => {
    if (!url.startsWith(HOST)) throw new Error(`resource URL is not on ${HOST}: ${url}`);
    return url.slice(HOST.length);
  });
}

function checkManifest() {
  const xml = wellFormed(read(join(excel, "manifest.xml")));
  const id = /<Id>([^<]*)<\/Id>/.exec(xml)?.[1] ?? "";
  if (!/^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/i.test(id)) throw new Error("Id is not a GUID");
  const version = `${JSON.parse(read(join(excel, "package.json"))).version}.0`;
  if (/<Version>([^<]*)<\/Version>/.exec(xml)?.[1] !== version) {
    throw new Error(`Version must be ${version}`);
  }
  const resid = /<Namespace resid="([^"]+)"/.exec(xml)?.[1];
  const strings = [...xml.matchAll(/<bt:String id="([^"]+)" DefaultValue="([^"]*)"/g)];
  if (strings.find((m) => m[1] === resid)?.[2] !== "OUTDOORSOUND") {
    throw new Error("namespace must be OUTDOORSOUND");
  }
  const written = new Set([
    ...sources().map((f) => `excel/src/${f.replace(/ts$/, "js")}`),
    "excel/src/functions.html",
    "functions.json",
    "manifest.xml",
  ]);
  const paths = resources(xml);
  if (paths.length === 0) throw new Error("no resource URL");
  for (const path of paths) {
    if (!written.has(path)) throw new Error(`the build does not write ${path}`);
  }
}

function build(out) {
  const tsconfig = join(excel, "tsconfig.json");
  const options = ["-p", tsconfig, "--noEmit", "false", "--outDir", out, "--rootDir", root];
  execFileSync("tsc", options, { stdio: "inherit" });
  const copy = (from, to) => {
    mkdirSync(dirname(join(out, to)), { recursive: true });
    copyFileSync(join(root, from), join(out, to));
  };
  copy("wasm/js/outdoor-sound.js", "wasm/js/outdoor-sound.js");
  copy("excel/src/functions.html", "excel/src/functions.html");
  copy("excel/generated/functions.json", "functions.json");
  copy("excel/manifest.xml", "manifest.xml");
  const wasm = `target/wasm/${WASM}`;
  if (existsSync(join(root, wasm))) copy(wasm, `excel/src/${WASM}`);
  else console.log(`${wasm} is not built: the module is left out of the add-in build`);
  for (const path of resources(read(join(out, "manifest.xml")))) {
    if (!existsSync(join(out, path))) throw new Error(`manifest file is missing: ${path}`);
  }
}

const [command, argument] = process.argv.slice(2);
try {
  if (command === "functions-json") functionsJson(argument === "--check");
  else if (command === "check-manifest") checkManifest();
  else if (command === "build" && argument) build(resolve(argument));
  else throw new Error("usage: addin.mjs functions-json [--check] | check-manifest | build <out>");
} catch (error) {
  console.error(error.message);
  process.exitCode = 1;
}
