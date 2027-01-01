// C form generation and the language coverage checks that read the C declarations.
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';

function run(program, args) {
  const result = spawnSync(program, args, { encoding: 'utf8', timeout: 15000 });
  assert.equal(result.status, 0, `${program} ${args.join(' ')}\n${result.stdout}\n${result.stderr}`);
}

function source(folder, ending) {
  return readdirSync(folder, { withFileTypes: true }).map((entry) => {
    const path = join(folder, entry.name);
    if (entry.isDirectory()) return source(path, ending);
    return path.endsWith(ending) ? readFileSync(path, 'utf8') : '';
  }).join('\n');
}

test('C forms and every generator that reads the C headers are current', () => {
  for (const tool of ['gen_capi_number_forms', 'gen_capi', 'gen_keep', 'gen_php',
    'gen_swift', 'gen_kotlin', 'gen_cobol_uncertain', 'gen_xll_uncertain',
    'matlab/gen_mex']) {
    run('python3', ['-I', `tools/${tool}.py`, '--check']);
  }
});

test('all indexed language folders cover each C name or explain its absence', () => {
  run('python3', ['-I', 'tools/check_language_functions.py']);
});

test('Kotlin, PHP and Swift exclude the new C names with a reason', () => {
  const header = source('capi/include', '.h');
  const names = new Set([...header.matchAll(/\b(rm_[a-z0-9_]+)\s*\(/g)].map((m) => m[1]));
  for (const [language, folder, ending] of [
    ['kotlin', 'kotlin/src/main', '.kt'],
    ['php', 'php/src', '.php'],
    ['swift', 'swift/Sources', '.swift'],
  ]) {
    const wrapper = source(folder, ending);
    const exceptions = new Map(readFileSync(`${language}/not-in-this-package.tsv`, 'utf8')
      .trim().split('\n').filter((line) => !line.startsWith('#'))
      .map((line) => line.split('\t')));
    for (const name of names) {
      assert.ok(wrapper.includes(name) || exceptions.get(name)?.trim(), `${language}: ${name}`);
    }
    for (const [name, reason] of exceptions) {
      assert.ok(names.has(name), `${language}: unknown exception ${name}`);
      assert.ok(reason.trim(), `${language}: empty reason ${name}`);
    }
  }
  run('php', ['-d', 'ffi.enable=1', 'php/tests/coverage_test.php']);
});

for (const language of ['java', 'csharp']) {
  test(`${language} documents each C ratio and integer form pending its own task`, () => {
    const header = readFileSync('capi/include/ricemath_outdoorsound.h', 'utf8');
    const readme = readFileSync(`${language}/README.md`, 'utf8');
    const names = new Set([...header.matchAll(/\b(rm_outdoorsound_\w+)\s*\(/g)]
      .map((match) => match[1]));
    const forms = [...names].filter((name) => /_(ratio|i64)$/.test(name)
      && names.has(name.replace(/_(ratio|i64)$/, '')));
    assert.ok(forms.length > 0, 'the C header must declare number forms');
    for (const name of forms) {
      assert.ok(names.has(name.replace(/_(ratio|i64)$/, '')), `${name}: missing plain function`);
      assert.ok(readme.includes(`Excluded C function: \`${name}\` — the forms of this language come with its own task`),
        `${language} has no reason for ${name}`);
    }
    for (const [, name] of readme.matchAll(/Excluded C function: `(rm_outdoorsound_\w+)`/g)) {
      assert.ok(names.has(name), `${language} excludes an unknown C function: ${name}`);
    }
  });
}
