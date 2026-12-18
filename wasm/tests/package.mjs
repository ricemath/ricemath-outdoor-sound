// Given the npm package built by wasm/build-npm.sh, an installed tarball loads the packaged module
// with no argument, loads bytes as before, matches a recorded fixture result, and holds only the listed files.
// Run: node --test wasm/tests/package.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdtemp, readFile, readdir, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { test } from 'node:test';

const root = fileURLToPath(new URL('../../', import.meta.url));
const pkgDir = join(root, 'wasm/js');
const env = { ...process.env, CARGO_NET_OFFLINE: 'true' };
const run = (cmd, args, cwd, extra = {}) => execFileSync(cmd, args, { cwd, env: { ...env, ...extra }, encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'], maxBuffer: 1 << 26 });

const pkg = JSON.parse(await readFile(join(pkgDir, 'package.json'), 'utf8'));
const cargoVersion = (await readFile(join(root, 'Cargo.toml'), 'utf8')).match(/^version = "([^"]+)"/m)[1];

test('package.json is public, versioned like the crate, and lists its files', () => {
  assert.ok(!('private' in pkg), 'no private key');
  assert.equal(pkg.name, '@ricemath/outdoor-sound');
  assert.equal(pkg.version, cargoVersion);
  assert.deepEqual([...pkg.files].sort(), ['LICENSE-APACHE', 'LICENSE-MIT', 'NOTICE', 'README.md', 'outdoor-sound.d.ts', 'outdoor-sound.js', 'outdoor-sound.wasm']);
  assert.deepEqual(pkg.publishConfig, { access: 'public' });
  assert.equal(pkg.repository.directory, 'wasm/js');
  assert.deepEqual(pkg.engines, { node: '>=22' });
});

test('npm tarball installs, loads with no argument, loads bytes, and holds only listed files', async (t) => {
  run('bash', [join(root, 'wasm/build-npm.sh')], root);
  for (const name of pkg.files) await readFile(join(pkgDir, name));

  const packed = JSON.parse(run('npm', ['pack', '--json', '--pack-destination', await mkdtemp(join(tmpdir(), 'osp-pack-')), '--ignore-scripts'], pkgDir));
  const tarball = join(packed[0].filename.startsWith('/') ? '' : '', packed[0].filename);
  const listed = packed[0].files.map((f) => f.path);
  assert.ok(listed.includes('outdoor-sound.wasm'), 'tarball lists the .wasm file');
  const allowed = new Set([...pkg.files, 'package.json']);
  for (const path of listed) assert.ok(allowed.has(path), `unexpected file in tarball: ${path}`);
  for (const name of pkg.files) assert.ok(listed.includes(name), `tarball lacks ${name}`);

  const dir = await mkdtemp(join(tmpdir(), 'osp-install-'));
  t.after(() => rm(dir, { recursive: true, force: true }));
  await writeFile(join(dir, 'package.json'), '{"name":"consumer","private":true,"type":"module"}\n');
  const tgz = packed[0].filename.startsWith('/') ? packed[0].filename : join(pkgDir, packed[0].filename);
  assert.ok(tarball.length > 0);
  run('npm', ['install', '--offline', '--no-audit', '--no-fund', tgz], dir);
  assert.ok((await readdir(join(dir, 'node_modules/@ricemath/outdoor-sound'))).includes('outdoor-sound.wasm'));

  // One recorded fixture row: the first f64 row with status 0.
  const tsv = run('cargo', ['run', '--offline', '--locked', '--quiet', '-p', 'ricemath-outdoor-sound-wasm', '--example', 'fixture_results'], root);
  const row = tsv.split('\n').map((l) => l.split('\t')).find((c) => c[0] === 'R' && c[1] === 'f64' && c[6] === '0' && !c[3].endsWith(':im'));
  assert.ok(row, 'a fixture row exists');
  const script = `
    import { load } from '@ricemath/outdoor-sound';
    import { readFile } from 'node:fs/promises';
    const view = new DataView(new ArrayBuffer(8));
    const num = (h) => { view.setBigUint64(0, BigInt('0x' + h)); return view.getFloat64(0); };
    const bits = (v) => { view.setFloat64(0, v); return view.getBigUint64(0).toString(16).padStart(16, '0'); };
    const [fn, args, expected] = JSON.parse(process.argv[2]);
    const list = args === '-' ? [] : args.split(';').map(num);
    const first = await load();
    const second = await load(await readFile(new URL(import.meta.resolve('@ricemath/outdoor-sound')).pathname.replace(/outdoor-sound\\.js$/, 'outdoor-sound.wasm')));
    const out = [first, second].map((m) => { const r = m.f64.call(m.functionNames[Number(fn)], list); return (typeof r === 'number' ? [r] : [r.re, r.im]).map(bits).join(';'); });
    console.log(JSON.stringify({ out, expected }));
  `;
  await writeFile(join(dir, 'check.mjs'), script);
  const result = JSON.parse(run('node', ['check.mjs', JSON.stringify([row[2], row[4], row[5]])], dir));
  assert.equal(result.out[0], result.expected, 'load() with no argument matches the fixture');
  assert.equal(result.out[1], result.expected, 'load(bytes) matches the fixture');
  void pathToFileURL;
});
