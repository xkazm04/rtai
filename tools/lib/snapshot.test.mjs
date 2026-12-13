// Snapshot ownership (n39): a lease per user, the last one out removes it, a killed owner is reaped.
// Run: node --test tools/lib/snapshot.test.mjs
import assert from 'node:assert/strict';
import { execFileSync, spawn, spawnSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readdirSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';
import { ensureSnapshot, keepMinutes, leasesOf, markerInfo, markerOf, reapIdle, releaseSnapshot, snapshotPath } from './snapshot.mjs';

// The governor's env sets GTAI_SNAPSHOT_KEEP_MIN=15 for the lanes' film queues (n39 round 2). These tests are
// about the default (0: the last user out removes the snapshot), in this process and in the children it
// spawns, so the caller's value must not reach them: with it inherited five of them failed in every lane's
// full lint under the governor.
delete process.env.GTAI_SNAPSHOT_KEEP_MIN;

const LIB = fileURLToPath(new URL('./snapshot.mjs', import.meta.url)).replace(/\\/g, '/');
const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();

/** {root, base, sha}: a one-commit repo and an empty folder that stands in for the temp dir. */
function world(t) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-snap-'));
  t.after(() => { try { git(join(dir, 'repo'), 'worktree', 'prune'); } catch { /* gone */ } rmSync(dir, { recursive: true, force: true }); });
  const [root, base] = [join(dir, 'repo'), join(dir, 'tmp')];
  mkdirSync(root); mkdirSync(base);
  git(root, 'init', '-q', '-b', 'main');
  git(root, 'config', 'user.email', 't@t'); git(root, 'config', 'user.name', 't'); git(root, 'config', 'commit.gpgsign', 'false');
  writeFileSync(join(root, 'a.txt'), 'a');
  git(root, 'add', 'a.txt'); git(root, 'commit', '-q', '-m', 'one');
  return { root, base, sha: git(root, 'rev-parse', 'HEAD') };
}
const names = (base) => readdirSync(base).sort();

test('ensure writes a leased marker and this pid\'s lease; the last release removes checkout, marker and lease', (t) => {
  const { root, base, sha } = world(t);
  const snap = ensureSnapshot({ root, rev: 'HEAD', kind: 'film', base, own: false });
  assert.equal(snap.created, true);
  assert.deepEqual(markerInfo(snap.path), { sha, leased: true, keepMin: 0 });
  assert.deepEqual(leasesOf(snap.path).map((l) => [l.pid, l.alive]), [[process.pid, true]]);
  assert.equal(releaseSnapshot(root, snap.path, { base }), 'removed');
  assert.deepEqual(names(base), [], 'nothing is left in the temp dir');
  assert.ok(!git(root, 'worktree', 'list').includes('gtai-film-'), 'git no longer lists it');
});

test('a snapshot another live process holds is kept; when that lease is gone the next release removes it', (t) => {
  const { root, base } = world(t);
  const snap = ensureSnapshot({ root, rev: 'HEAD', kind: 'film', base, own: false });
  const other = `${markerOf(snap.path)}.lease-${process.ppid}`;
  writeFileSync(other, 'x');
  assert.match(releaseSnapshot(root, snap.path, { base }), new RegExp(`^kept: 1 other process\\(es\\) use it \\(pid ${process.ppid}\\)`));
  assert.ok(existsSync(join(snap.path, 'a.txt')));
  assert.equal(releaseSnapshot(root, snap.path, { base, pid: process.ppid }), 'removed');
  assert.deepEqual(names(base), []);
});

test('GTAI_SNAPSHOT_KEEP_MIN keeps an idle snapshot for reuse, and the reaper takes it once the time is up', (t) => {
  const { root, base } = world(t);
  assert.equal(keepMinutes({}), 0);
  assert.equal(keepMinutes({ GTAI_SNAPSHOT_KEEP_MIN: '20' }), 20);
  assert.equal(keepMinutes({ GTAI_SNAPSHOT_KEEP_MIN: 'yes' }), 0);
  const snap = ensureSnapshot({ root, rev: 'HEAD', kind: 'film', base, own: false, keepMin: 20 });
  assert.equal(releaseSnapshot(root, snap.path, { base }), 'kept: idle for up to 20 min (GTAI_SNAPSHOT_KEEP_MIN)');
  assert.deepEqual(reapIdle(root, base), [], 'still inside its keep time');
  const again = ensureSnapshot({ root, rev: 'HEAD', kind: 'film', base, own: false });
  assert.equal(again.created, false, 'the kept snapshot is reused');
  releaseSnapshot(root, snap.path, { base });
  assert.deepEqual(reapIdle(root, base, { now: Date.now() + 21 * 60000 }), [snap.path]);
  assert.deepEqual(names(base), []);
});

test('a killed owner leaves a dead lease: the next ensure of any commit reaps that snapshot', (t) => {
  const { root, base, sha } = world(t);
  const child = spawnSync(process.execPath, ['--input-type=module', '-e',
    `import { ensureSnapshot } from 'file:///${LIB}'; ensureSnapshot({ root: process.argv[1], rev: 'HEAD', kind: 'film', base: process.argv[2] }); process.kill(process.pid, 'SIGKILL');`,
    root, base], { encoding: 'utf8' });
  assert.notEqual(child.status, 0);
  const dead = snapshotPath('film', sha, base);
  assert.ok(existsSync(dead), `the killed child left its snapshot: ${child.stderr}`);
  assert.equal(leasesOf(dead).length, 1);
  assert.equal(leasesOf(dead)[0].alive, false);
  writeFileSync(join(root, 'b.txt'), 'b');
  git(root, 'add', 'b.txt'); git(root, 'commit', '-q', '-m', 'two');
  const next = ensureSnapshot({ root, rev: 'HEAD', kind: 'gate', base, own: false });
  assert.equal(existsSync(dead), false, 'reaped by the next ensure');
  releaseSnapshot(root, next.path, { base });
  assert.deepEqual(names(base), []);
});

test('a process that ensures a snapshot and simply exits removes it on the way out', (t) => {
  const { root, base } = world(t);
  const child = spawnSync(process.execPath, ['--input-type=module', '-e',
    `import { ensureSnapshot } from 'file:///${LIB}'; const s = ensureSnapshot({ root: process.argv[1], rev: 'HEAD', kind: 'film', base: process.argv[2] }); console.log(s.path); process.exit(3);`,
    root, base], { encoding: 'utf8' });
  assert.equal(child.status, 3, child.stderr);
  assert.match(child.stdout, /gtai-film-/);
  assert.deepEqual(names(base), [], 'exit ran the release');
});

test('two processes on one snapshot: the first to exit leaves it for the second', async (t) => {
  const { root, base, sha } = world(t);
  const holder = spawn(process.execPath, ['--input-type=module', '-e',
    `import { ensureSnapshot } from 'file:///${LIB}'; ensureSnapshot({ root: process.argv[1], rev: 'HEAD', kind: 'film', base: process.argv[2] }); console.log('held'); process.stdin.on('data', () => process.exit(0));`,
    root, base], { stdio: ['pipe', 'pipe', 'inherit'] });
  t.after(() => holder.kill());
  await new Promise((done) => holder.stdout.once('data', done));
  const mine = ensureSnapshot({ root, rev: 'HEAD', kind: 'film', base, own: false });
  assert.equal(mine.created, false);
  assert.match(releaseSnapshot(root, mine.path, { base }), /^kept: 1 other process/);
  const closed = new Promise((done) => holder.once('close', done));
  holder.stdin.write('go\n');
  await closed;
  assert.equal(existsSync(snapshotPath('film', sha, base)), false, 'the holder was the last one out');
  assert.deepEqual(names(base), []);
});

test('a snapshot from before leases (one-line marker) is neither reaped nor removed by a release', (t) => {
  const { root, base, sha } = world(t);
  const path = snapshotPath('film', sha, base);
  git(root, 'worktree', 'add', '--quiet', '--detach', path, sha);
  writeFileSync(markerOf(path), `${sha}\n`);
  const old = new Date(Date.now() - 86400000);
  utimesSync(markerOf(path), old, old);
  assert.deepEqual(reapIdle(root, base), []);
  const snap = ensureSnapshot({ root, rev: 'HEAD', kind: 'film', base, own: false });
  assert.equal(snap.created, false);
  assert.match(releaseSnapshot(root, path, { base }), /^kept: made by a tool without leases/);
  assert.ok(existsSync(join(path, 'a.txt')));
  git(root, 'worktree', 'remove', '--force', path);
  rmSync(markerOf(path));
});

test('a leased marker whose checkout is gone is tidied away with its dead leases', (t) => {
  const { root, base, sha } = world(t);
  const path = snapshotPath('film', sha, base);
  writeFileSync(markerOf(path), `${sha}\nleased\nkeep_min=0\n`);
  writeFileSync(`${markerOf(path)}.lease-999999`, 'x');
  assert.deepEqual(reapIdle(root, base, { alive: () => false }), [path]);
  assert.deepEqual(names(base), []);
});
