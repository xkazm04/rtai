import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { changedSince, currentStamp, decide, importBlind, save } from './import_stamp.mjs';

const fresh = () => ({ stale: false });

test('the import is skipped only while HEAD and project/ match the last successful import', (t) => {
  const root = mkdtempSync(join(tmpdir(), 'gtai-import-stamp-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const env = Object.fromEntries(Object.entries(process.env).filter(([k]) => !/^GIT_/i.test(k)));
  const git = (...a) => execFileSync('git', ['-C', root, '-c', 'user.email=t@t', '-c', 'user.name=t', ...a], { env });
  mkdirSync(join(root, 'project'));
  writeFileSync(join(root, 'project', 'a.gd'), 'extends Node\n');
  git('init', '-q'); git('add', '.'); git('commit', '-qm', 'a');
  const out = join(root, 'out');
  mkdirSync(out);
  assert.deepEqual(decide(out, { root, cacheStale: fresh }), { skip: false, reason: 'no import stamp yet' });
  save(out, root);
  assert.equal(decide(out, { root, cacheStale: fresh }).skip, true);
  assert.equal(decide(out, { root, cacheStale: fresh, force: true }).skip, false, '--import forces it');
  assert.match(decide(out, { root, cacheStale: () => ({ stale: true, reason: 'x' }) }).reason, /class cache stale/);
  writeFileSync(join(root, 'project', 'b.png'), 'new asset');
  assert.match(decide(out, { root, cacheStale: fresh }).reason, /project\/ changed/);
  save(out, root);
  git('add', '.'); git('commit', '-qm', 'b');
  assert.match(decide(out, { root, cacheStale: fresh }).reason, /^import skipped \(HEAD moved to [0-9a-f]{9}, the files are as the last import left them\)$/, 'committing what was imported is no reason to import again');
  writeFileSync(join(root, 'project', 'b.png'), 'another asset');
  assert.match(decide(out, { root, cacheStale: fresh }).reason, /project\/ changed since the last import \(project\/b\.png\)/);
});

// n39: an import reads assets and the class list, not script bodies or data tables. Measured on a leaf
// script edit: run_unit --changed 33.6 s (import 20.1 s) -> 13.9 s.
function repo(t) {
  const root = mkdtempSync(join(tmpdir(), 'gtai-import-stamp-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const env = Object.fromEntries(Object.entries(process.env).filter(([k]) => !/^GIT_/i.test(k)));
  const git = (...a) => execFileSync('git', ['-C', root, '-c', 'user.email=t@t', '-c', 'user.name=t', ...a], { env });
  const write = (rel, text) => { mkdirSync(join(root, rel, '..'), { recursive: true }); writeFileSync(join(root, rel), text); };
  write('project/a.gd', 'extends Node\n');
  write('project/data/tables/t.json', '{}\n');
  write('project/art/a.png', 'png');
  git('init', '-q'); git('add', '.'); git('commit', '-qm', 'a');
  const out = join(root, 'out');
  mkdirSync(out);
  save(out, root);
  return { root, out, git, write };
}

test('importBlind: scripts anywhere under project/ and JSON under project/data/ only', () => {
  for (const p of ['project/features/hud/hud_vitals.gd', 'project/tests/unit/test_x.gd', 'project/data/tables/launch_flags.json']) assert.equal(importBlind(p), true, p);
  for (const p of ['project/art/a.png', 'project/art/a.png.import', 'project/a.gd.uid', 'project/x.json', 'project/data/loc/ui.csv', 'project/dev/a.tscn', 'project/project.godot', 'tools/a.gd']) assert.equal(importBlind(p), false, p);
});

test('an edited script or data table skips the import, also after it is committed; a stale class cache still imports', (t) => {
  const { root, out, git, write } = repo(t);
  write('project/a.gd', 'extends Node\n# edited\n');
  write('project/data/tables/t.json', '{"a": 1}\n');
  const d = decide(out, { root, cacheStale: fresh });
  assert.deepEqual(d, { skip: true, reason: 'import skipped (only scripts and data tables changed since the last import: 2 file(s); class cache fresh)' });
  assert.match(decide(out, { root, cacheStale: () => ({ stale: true, reason: 'class Foo is not in the cache' }) }).reason, /^class cache stale: class Foo/);
  git('add', '.'); git('commit', '-qm', 'edit');
  assert.equal(decide(out, { root, cacheStale: fresh }).skip, true, 'HEAD moved over scripts only: still no import');
  write('project/b.gd', 'extends Node\n');
  assert.equal(decide(out, { root, cacheStale: fresh }).skip, true, 'a new script without a class_name');
  assert.deepEqual(changedSince(JSON.parse(readFileSync(join(out, 'import-stamp.json'), 'utf8')), currentStamp(root), root), ['project/a.gd', 'project/b.gd', 'project/data/tables/t.json']);
});

test('an asset, a scene, a uid file or project.godot among the changes imports and is named; so does a stamp from before n39', (t) => {
  const { root, out, write } = repo(t);
  write('project/a.gd', 'extends Node\n# edited\n');
  write('project/art/a.png', 'png edited');
  assert.deepEqual(decide(out, { root, cacheStale: fresh }), { skip: false, reason: 'project/ changed since the last import (project/art/a.png and 1 more)' });
  save(out, root);
  assert.equal(decide(out, { root, cacheStale: fresh }).reason.startsWith('import skipped (stamp '), true);
  write('project/art/a.png', 'png');
  assert.equal(decide(out, { root, cacheStale: fresh }).skip, false, 'an asset put back is still a change since that import');
  const old = currentStamp(root);
  delete old.dirty;
  writeFileSync(join(out, 'import-stamp.json'), JSON.stringify({ ...old, tree: 'other' }));
  assert.deepEqual(decide(out, { root, cacheStale: fresh }), { skip: false, reason: 'project/ changed since the last import' });
});

test('a HEAD git no longer knows imports', (t) => {
  const { root, out } = repo(t);
  const s = currentStamp(root);
  writeFileSync(join(out, 'import-stamp.json'), JSON.stringify({ ...s, head: '0'.repeat(40) }));
  assert.match(decide(out, { root, cacheStale: fresh }).reason, /^HEAD moved \(000000000 -> /);
});
