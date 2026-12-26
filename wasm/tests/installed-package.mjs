// Makes a consumer folder with the package installed the way npm installs it: node_modules/@ricemath/outdoor-sound
// holds the package files and the .wasm file that load() reads with no argument. Used by the README checks.
import { copyFile, mkdir, mkdtemp, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

export async function installPackage(root, wasm) {
  const dir = await mkdtemp(join(tmpdir(), 'osp-consumer-'));
  const pkgDir = join(dir, 'node_modules/@ricemath/outdoor-sound');
  await mkdir(pkgDir, { recursive: true });
  await writeFile(join(dir, 'package.json'), '{"name":"consumer","private":true,"type":"module"}\n');
  for (const name of ['package.json', 'outdoor-sound.js', 'outdoor-sound.d.ts']) await copyFile(join(root, 'wasm/js', name), join(pkgDir, name));
  await copyFile(wasm, join(pkgDir, 'outdoor-sound.wasm'));
  return dir;
}
