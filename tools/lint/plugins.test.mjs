import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { CHECKS_DIR, loadPlugins, pluginFiles, runPlugins } from './plugins.mjs';

const fixture = (files) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-lintplug-'));
  for (const [name, src] of Object.entries(files)) writeFileSync(join(dir, name), src, 'utf8');
  return dir;
};

test('a fixture plug-in loads and its result reaches the check list with the scope it was given', async (t) => {
  const dir = fixture({
    'b_fixture.mjs': "export const name = 'fixture-check';\nexport function check({ scope }) { return { name, ok: scope === null, issues: [] }; }\n",
    'b_fixture.test.mjs': "throw new Error('a test file is not a plug-in');\n",
    'notes.md': '# not a plug-in\n',
  });
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const plugins = await loadPlugins(dir);
  assert.deepEqual(plugins.map((p) => p.name), ['fixture-check']);
  const [res] = runPlugins(plugins, { scope: null, root: dir });
  assert.deepEqual(res, { name: 'fixture-check', ok: true, issues: [] });
  assert.equal(runPlugins(plugins, { scope: { gd: [] }, root: dir })[0].ok, false);
});

test('a throwing, unimportable, async or malformed plug-in is a failing check, never a crash', async (t) => {
  const dir = fixture({
    'a_throws.mjs': "export const name = 'throws';\nexport function check() { throw new Error('boom'); }\n",
    'b_syntax.mjs': 'export const name = ;\n',
    'c_async.mjs': "export const name = 'async';\nexport async function check() { return { name, ok: true, issues: [] }; }\n",
    'd_shape.mjs': "export const name = 'shape';\nexport function check() { return { ok: 'yes' }; }\n",
    'e_nocheck.mjs': "export const name = 'nocheck';\n",
    'f_silent.mjs': "export const name = 'silent';\nexport function check() { return { name, ok: false, issues: [] }; }\n",
  });
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const results = runPlugins(await loadPlugins(dir), { scope: null, root: dir });
  assert.deepEqual(results.map((r) => [r.name, r.ok]), [
    ['throws', false], ['plugin:b_syntax', false], ['async', false], ['shape', false], ['plugin:e_nocheck', false], ['silent', false],
  ]);
  assert.match(results[0].issues[0], /a_throws\.mjs threw: Error: boom/);
  assert.match(results[1].issues[0], /b_syntax\.mjs: import failed/);
  assert.match(results[2].issues[0], /returned a promise/);
  assert.match(results[3].issues[0], /must return \{name, ok, issues\}/);
  assert.match(results[4].issues[0], /exports no check\(\) function/);
  assert.match(results[5].issues[0], /failed with no issue line/);
});

test('a missing checks dir is no plug-ins; the shipped dir holds only valid plug-ins', async () => {
  assert.deepEqual(pluginFiles(join(tmpdir(), 'gtai-no-such-checks-dir')), []);
  for (const p of await loadPlugins(CHECKS_DIR)) assert.equal(p.error, undefined, `${p.file}: ${p.error}`);
});

test('lint.mjs loads the plug-ins once and runs them after its own checks', () => {
  const src = readFileSync(join(import.meta.dirname, 'lint.mjs'), 'utf8');
  assert.match(src, /^const PLUGINS = await loadPlugins\(\);$/m);
  assert.ok(src.indexOf('runPlugins(PLUGINS') > src.indexOf('enemyRegisterCheck()'), 'plug-ins run after the built-in checks');
});
