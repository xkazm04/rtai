import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { decide, save } from './import_stamp.mjs';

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
  assert.match(decide(out, { root, cacheStale: fresh }).reason, /HEAD moved/);
});
