// The per-file pass cache of gdformat/gdlint (n39 inner loop).
// Run: node --test tools/lint/pass_cache.test.mjs
import assert from 'node:assert/strict';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { cacheDir, configKey, fileKey, load, partition, save } from './pass_cache.mjs';
import { cachedTool, clearSpill, skipNote, toolTestEnv } from './lint.mjs';

function root(t, files) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-lintcache-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  for (const [f, text] of Object.entries(files)) { mkdirSync(dirname(join(dir, f)), { recursive: true }); writeFileSync(join(dir, f), text); }
  return dir;
}

test('keys: a file\'s key moves with its bytes and its path; a check\'s key with version, flags or an rc file', () => {
  assert.equal(fileKey('project/a.gd', 'x'), fileKey('project\\a.gd', 'x'), 'one key on both slashes');
  assert.notEqual(fileKey('project/a.gd', 'x'), fileKey('project/a.gd', 'y'));
  assert.notEqual(fileKey('project/a.gd', 'x'), fileKey('project/b.gd', 'x'));
  const base = ['gdlint', 'gdlint', [], 'gdlint 4.5.0', 'rules'];
  assert.equal(configKey(base), configKey([...base]));
  for (const other of [['gdlint', 'gdlint', [], 'gdlint 4.6.0', 'rules'], ['gdlint', 'gdlint', ['--x'], 'gdlint 4.5.0', 'rules'], ['gdlint', 'gdlint', [], 'gdlint 4.5.0', 'rules2']]) {
    assert.notEqual(configKey(base), configKey(other));
  }
  assert.equal(cacheDir('/r', {}), join('/r', 'build', 'lint-cache'));
  assert.equal(cacheDir('/r', { GTAI_LINT_CACHE_DIR: '/elsewhere' }), '/elsewhere', 'the hook\'s index export uses its worktree\'s cache');
});

test('load and save: a round trip; another config, a missing or a broken file are an empty set; partition judges what is new or unreadable', (t) => {
  const dir = root(t, { 'a.gd': 'a', 'b.gd': 'b' });
  const cache = join(dir, 'build', 'lint-cache');
  assert.equal(load(cache, 'gdlint', 'k').size, 0);
  save(cache, 'gdlint', 'k', new Set([fileKey('a.gd', 'a')]));
  assert.deepEqual([...load(cache, 'gdlint', 'k')], [fileKey('a.gd', 'a')]);
  assert.equal(load(cache, 'gdlint', 'other-config').size, 0);
  writeFileSync(join(cache, 'gdformat.json'), '{ half a json');
  assert.equal(load(cache, 'gdformat', 'k').size, 0);
  const p = partition(['a.gd', 'b.gd', 'gone.gd'], load(cache, 'gdlint', 'k'), dir);
  assert.deepEqual(p.todo, ['b.gd', 'gone.gd']);
  assert.deepEqual([...p.keys.keys()], ['a.gd', 'b.gd']);
});

test('cachedTool: a green run is not repeated; an edit judges that file alone; a red batch is never cached; a new version or rc judges all', (t) => {
  const dir = root(t, { 'a.gd': 'a', 'b.gd': 'b', 'c.gd': 'c', 'gdlintrc': 'rules: 1' });
  const files = ['a.gd', 'b.gd', 'c.gd'];
  const judged = [];
  let bad = new Set();
  /** Stands in for lint's `tool`: one batch per file, a file in `bad` fails. */
  const runTool = (name, cmd, flags, list, env, onPass) => {
    judged.push([...list]);
    for (const f of list) if (!bad.has(f)) onPass([f]);
    const red = list.filter((f) => bad.has(f));
    return { name, ok: !red.length, issues: red.map((f) => `${f}:1: Error`) };
  };
  // `dir` is given: the default follows GTAI_LINT_CACHE_DIR, which the commit hook sets for its lint child.
  const opts = (version = 'gdlint 4.5.0') => ({ root: dir, dir: join(dir, 'build', 'lint-cache'), version: () => version, runTool });
  const first = cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts());
  assert.deepEqual([first.ok, first.cached, judged.at(-1)], [true, 0, files]);
  assert.ok(existsSync(join(dir, 'build', 'lint-cache', 'gdlint.json')));
  const second = cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts());
  assert.deepEqual([second.ok, second.cached, judged.at(-1)], [true, 3, []]);
  writeFileSync(join(dir, 'b.gd'), 'b edited and broken');
  bad = new Set(['b.gd']);
  const red = cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts());
  assert.deepEqual([red.ok, red.cached, judged.at(-1), red.issues], [false, 2, ['b.gd'], ['b.gd:1: Error']]);
  const still = cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts());
  assert.deepEqual([still.ok, judged.at(-1)], [false, ['b.gd']], 'the failure is reported again, not remembered as a pass');
  bad = new Set();
  assert.equal(cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts()).ok, true);
  assert.deepEqual(judged.at(-1), ['b.gd']);
  writeFileSync(join(dir, 'b.gd'), 'b');
  cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts());
  assert.deepEqual(judged.at(-1), [], 'a file put back to bytes that passed before is not judged again');
  cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts('gdlint 4.6.0'));
  assert.deepEqual(judged.at(-1), files, 'a new gdtoolkit starts from nothing');
  cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts('gdlint 4.6.0'));
  assert.deepEqual(judged.at(-1), []);
  writeFileSync(join(dir, 'gdlintrc'), 'rules: 2');
  cachedTool('gdlint', 'gdlint', [], files, ['gdlintrc'], opts('gdlint 4.6.0'));
  assert.deepEqual(judged.at(-1), files, 'a changed rc file starts from nothing');
  assert.equal(JSON.parse(readFileSync(join(dir, 'build', 'lint-cache', 'gdlint.json'), 'utf8')).schema, 'gtai.lint-pass-cache/1');
});

test('skipNote: says how many files each cached check skipped, and nothing when none did', () => {
  assert.equal(skipNote([{ name: 'gdformat', cached: 0 }, { name: 'layers' }]), '');
  assert.equal(skipNote([{ name: 'gdformat', cached: 3329 }, { name: 'tool-tests', note: 'not run: nothing a tool test reads changed since they passed at abc' }]),
    ' (gdformat: 3329 file(s) unchanged since they passed; tool-tests not run: nothing a tool test reads changed since they passed at abc; --no-cache judges everything)');
});

test('the tool tests never inherit the hook\'s lint cache or its GIT_* variables', () => {
  const env = toolTestEnv({ PATH: 'p', GIT_DIR: 'x', git_index_file: 'y', GTAI_LINT_CACHE_DIR: 'C:/lane/build/lint-cache', GTAI_CAP_STATUS: 's' });
  assert.deepEqual(env, { PATH: 'p', GTAI_CAP_STATUS: 's' });
});

test('a green check removes its spill file from an earlier red run; a red one keeps it', (t) => {
  const dir = root(t, { 'tool-tests.txt': 'FAILED tools/x.test.mjs:1:1 old\n', 'gdlint.txt': 'a.gd:1: Error\n' });
  clearSpill({ name: 'tool-tests', ok: true }, dir);
  clearSpill({ name: 'gdlint', ok: false }, dir);
  clearSpill({ name: 'layers', ok: true }, dir);
  assert.equal(existsSync(join(dir, 'tool-tests.txt')), false);
  assert.equal(existsSync(join(dir, 'gdlint.txt')), true);
});
