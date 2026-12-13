// When the full lint may skip its tool tests (n39 inner loop): the hook's scope rule over everything
// that changed since they last passed. Run: node --test tools/lint/tool_test_stamp.test.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { changedSince, decide, save, treeState } from './tool_test_stamp.mjs';

function repo(t) {
  const root = mkdtempSync(join(tmpdir(), 'gtai-test-toolstamp-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const env = Object.fromEntries(Object.entries(process.env).filter(([k]) => !/^GIT_/i.test(k)));
  const git = (...a) => execFileSync('git', ['-C', root, '-c', 'user.email=t@t', '-c', 'user.name=t', '-c', 'core.autocrlf=false', ...a], { env, stdio: ['ignore', 'pipe', 'pipe'] });
  const write = (rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };
  write('.gitignore', '/build/\n');
  write('project/features/hud/vitals.gd', 'extends Node\n');
  write('project/data/tables/t.json', '{}\n');
  write('tools/a.mjs', 'export const a = 1;\n');
  git('init', '-q'); git('add', '.'); git('commit', '-qm', 'base');
  const dir = join(root, 'build', 'lint-cache');
  const ask = (tier = 'all', inputs = new Set()) => { const d = decide(dir, { root, tier, inputs, allGd: ['project/features/hud/vitals.gd'] }); return [d.skip, d.reason]; };
  const green = (tier = 'all') => save(dir, treeState(root), tier);
  return { root, dir, git, write, ask, green };
}

test('no record runs them; after a green run an untouched tree, a docs-only change and a feature script change do not', (t) => {
  const { git, write, ask, green } = repo(t);
  assert.deepEqual(ask(), [false, 'no record of a green run']);
  green();
  assert.equal(ask()[0], true);
  assert.match(ask()[1], /^nothing a tool test reads changed since they passed at [0-9a-f]{9}$/);
  write('docs/night/2026-12-12/n39-x/JOURNAL.md', 'notes\n');
  assert.match(ask()[1], /^nothing a tool test reads changed/);
  write('project/features/hud/vitals.gd', 'extends Node\n# edited\n');
  assert.match(ask()[1], /^1 path\(s\) changed since they passed at [0-9a-f]{9}, none under tools\/ or read by a tool test$/);
  assert.equal(ask()[0], true);
  git('add', '.'); git('commit', '-qm', 'feature');
  assert.equal(ask()[0], true, 'the same change, committed: HEAD moving alone runs nothing');
});

test('a path under tools/, a root file, a data table, a dev script or a literal input each run them, and the reason names it', (t) => {
  const { git, write, ask, green } = repo(t);
  green();
  write('tools/a.mjs', 'export const a = 2;\n');
  assert.deepEqual(ask(), [false, 'tools/a.mjs changed since they passed']);
  git('add', '.'); git('commit', '-qm', 'tool');
  assert.deepEqual(ask(), [false, 'tools/a.mjs changed since they passed'], 'committed since the green run');
  write('tools/b.mjs', 'export const b = 1;\n');
  green();
  git('add', '.'); git('commit', '-qm', 'the bytes the tests passed on');
  assert.equal(ask()[0], true, 'committing what they passed on is no change');
  assert.match(ask()[1], /^nothing a tool test reads changed/);
  green();
  write('AGENTS.md', 'rows\n');
  assert.deepEqual(ask(), [false, 'AGENTS.md changed since they passed']);
  green();
  write('project/data/tables/t.json', '{"a": 1}\n');
  assert.deepEqual(ask(), [false, 'a tool-test input changed since they passed (project/data/tables/t.json)']);
  green();
  write('project/dev/x/probe.gd', 'extends Node\n');
  assert.match(ask()[1], /^a tool-test input changed since they passed \(project\/dev\/x\/probe\.gd\)$/);
  green();
  write('project/features/hud/vitals.gd', 'extends Node\n# read by a test\n');
  assert.deepEqual(ask('all', new Set(['project/features/hud/vitals.gd'])), [false, 'a tool-test input changed since they passed (project/features/hud/vitals.gd)']);
  assert.equal(ask('all', new Set())[0], true);
});

test('a file put back to the bytes of the green run is no change; a deleted tool file is one', (t) => {
  const { root, write, ask, green } = repo(t);
  write('tools/a.mjs', 'export const a = 2;\n');
  green();
  write('tools/a.mjs', 'export const a = 3;\n');
  assert.equal(ask()[0], false);
  write('tools/a.mjs', 'export const a = 2;\n');
  assert.equal(ask()[0], true, 'dirty with the same bytes as then');
  rmSync(join(root, 'tools/a.mjs'));
  assert.deepEqual(ask(), [false, 'tools/a.mjs changed since they passed']);
  assert.equal(changedSince({ head: 'x' }, treeState(root), root), null, 'a record without the dirty map cannot be compared');
});

test('a green fast tier does not vouch for the full one; another Node runs them; a broken record runs them', (t) => {
  const { dir, ask, green, root } = repo(t);
  green('fast');
  assert.deepEqual(ask('all'), [false, 'the last green run was the fast tier only']);
  assert.equal(ask('fast')[0], true);
  green('all');
  assert.equal(ask('fast')[0], true);
  assert.equal(ask('all')[0], true);
  assert.match(decide(dir, { root, tier: 'all', node: 'v0.0.1' }).reason, /^Node changed \(v\d+.* -> v0\.0\.1\)$/);
  writeFileSync(join(dir, 'tool-tests.json'), '{ half');
  assert.deepEqual(ask(), [false, 'no record of a green run']);
  assert.equal(decide(dir, { root, tier: 'all', state: () => null }).reason, 'git could not describe the tree');
});
