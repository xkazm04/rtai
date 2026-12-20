// node --test tools/storage/prune.test.mjs - the retention pruner on throwaway repos: what goes, what every guard keeps.
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, rmSync, symlinkSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { isCited, main, parseArgs, safeToRemove } from './prune.mjs';

const DAY = 86400000;
const NOW = Date.now();

function repo(t) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-prune-'));
  const outside = mkdtempSync(join(tmpdir(), 'gtai-prune-outside-'));
  t.after(() => { rmSync(dir, { recursive: true, force: true }); rmSync(outside, { recursive: true, force: true }); });
  const git = (...a) => execFileSync('git', ['-C', dir, ...a], { encoding: 'utf8' });
  git('init', '-q');
  git('config', 'user.email', 'prune@test');
  git('config', 'user.name', 'prune');
  git('config', 'core.hooksPath', join(dir, 'no-hooks'));
  const put = (rel, body = 'x', ageDays = 0, base = dir) => {
    const abs = join(base, rel);
    mkdirSync(dirname(abs), { recursive: true });
    writeFileSync(abs, body);
    const when = new Date(NOW - ageDays * DAY);
    utimesSync(abs, when, when);
    return abs;
  };
  const age = (rel, ageDays) => { const when = new Date(NOW - ageDays * DAY); utimesSync(join(dir, rel), when, when); };
  const commit = (...paths) => { git('add', '-f', '--', ...paths); git('commit', '-q', '-m', 'track'); };
  const link = (rel) => { mkdirSync(dirname(join(dir, rel)), { recursive: true }); symlinkSync(outside, join(dir, rel), 'junction'); };
  return { dir, outside, put, age, commit, link, has: (rel) => existsSync(join(dir, rel)) };
}

const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };

test('build: an old folder goes whole; young, protected, pinned, linked and tracked folders stay; dry run changes nothing', (t) => {
  const r = repo(t);
  r.put('build/old-run/a.bin', 'x'.repeat(4096), 10);
  r.put('build/young-run/old.bin', 'x', 10);
  r.put('build/young-run/new.bin', 'x', 2);
  r.put('build/evidence/scenarios.json', '{}', 30);
  r.put('build/export/game.exe', 'x', 30);
  r.put('build/pinned/.keep', '', 30);
  r.put('build/pinned/a.bin', 'x', 30);
  r.put('build/linked/a.bin', 'x', 30);
  r.link('build/linked/out');
  r.put('precious.txt', 'keep me', 0, r.outside);
  r.put('build/tracked/manifest.json', '{}', 30);
  r.commit('build/tracked/manifest.json');
  r.age('build/tracked/manifest.json', 30);
  for (const d of ['old-run', 'young-run', 'pinned', 'linked', 'tracked']) r.age(`build/${d}`, 10);

  const dry = say();
  assert.equal(main([], { ...dry, root: r.dir, now: NOW }), 0);
  assert.ok(r.has('build/old-run/a.bin'), 'a dry run removes nothing');
  assert.match(dry.lines.at(-1), /^prune: DRY RUN: build 1 of 5 folder\(s\) older than 7 d, 0 MB; media 0 of 0 /);
  assert.ok(dry.lines.some((l) => /kept: young .* build\/young-run\/$/.test(l)), dry.lines.join('\n'));
  assert.ok(dry.lines.some((l) => /kept: holds a link .* build\/linked\/$/.test(l)), dry.lines.join('\n'));
  assert.ok(dry.lines.some((l) => /kept: holds a tracked file .* build\/tracked\/$/.test(l)));
  assert.ok(dry.lines.some((l) => /kept: pinned \(\.keep\) .* build\/pinned\/$/.test(l)));
  assert.ok(!dry.lines.some((l) => /build\/(evidence|export)\//.test(l)), 'build/evidence and build/export are never listed');

  const real = say();
  assert.equal(main(['--apply'], { ...real, root: r.dir, now: NOW }), 0);
  assert.ok(!r.has('build/old-run'), 'the stale folder is gone');
  for (const p of ['build/young-run/new.bin', 'build/evidence/scenarios.json', 'build/export/game.exe', 'build/pinned/a.bin', 'build/linked/a.bin', 'build/tracked/manifest.json']) assert.ok(r.has(p), `${p} stays`);
  assert.ok(existsSync(join(r.outside, 'precious.txt')), 'a link target outside the repo is never touched');
  assert.match(real.lines.at(-1), /; removed 1, 0 MB freed$/);
});

test('media: only old, untracked, uncited, unpinned evidence media goes; text evidence is never touched', (t) => {
  const r = repo(t);
  r.put('evidence/n1/old.png', 'x', 20);
  r.put('evidence/n1/new.png', 'x', 3);
  r.put('evidence/n1/tracked.png', 'x', 20);
  r.put('evidence/n1/cited.png', 'x', 20);
  r.put('evidence/n1/old.json', '{}', 20);
  r.put('evidence/n2/rel.png', 'x', 20);
  r.put('evidence/n2/REPORT.md', '# r\n![the shot](rel.png)\n');
  r.put('evidence/n3/take/a.mp4', 'x', 20);
  r.put('evidence/n4/.keep', '');
  r.put('evidence/n4/deep/b.jpg', 'x', 20);
  r.put('docs/report.md', 'see `evidence/n1/cited.png`, and the whole `evidence/n3/` folder.\n');
  r.link('evidence/n5/link');
  r.put('far.png', 'x', 40, r.outside);
  r.commit('evidence/n1/tracked.png', 'evidence/n2/REPORT.md', 'docs/report.md');
  r.age('evidence/n1/tracked.png', 20);

  const dry = say();
  assert.equal(main([], { ...dry, root: r.dir, now: NOW }), 0);
  assert.match(dry.lines.at(-1), /media 1 of 6 untracked file\(s\) older than 14 d, 0 MB \(kept: 3 cited, 1 pinned, 1 young\); --apply removes what is stale$/);

  assert.equal(main(['--apply'], { ...say(), root: r.dir, now: NOW }), 0);
  assert.ok(!r.has('evidence/n1/old.png'), 'the stale file is gone');
  for (const p of ['evidence/n1/new.png', 'evidence/n1/tracked.png', 'evidence/n1/cited.png', 'evidence/n1/old.json', 'evidence/n2/rel.png', 'evidence/n3/take/a.mp4', 'evidence/n4/deep/b.jpg']) assert.ok(r.has(p), `${p} stays`);
  assert.ok(existsSync(join(r.outside, 'far.png')), 'media behind a junction is never followed');
});

test('a tighter window takes more; the guard refuses a link, a shallow path and anything outside build/ or evidence/', (t) => {
  const r = repo(t);
  r.put('evidence/n1/a.png', 'x', 5);
  r.put('build/run/a.bin', 'x', 3);
  r.age('build/run', 3);
  r.link('build/out');
  assert.equal(main(['--apply', '--build-days=2', '--media-days=4'], { ...say(), root: r.dir, now: NOW }), 0);
  assert.ok(!r.has('evidence/n1/a.png') && !r.has('build/run'), 'both are past the tighter windows');
  assert.ok(r.has('build/out'), 'a link folder in build/ is never removed');
  assert.equal(safeToRemove(r.dir, join(r.dir, 'build', 'out')), false);
  assert.equal(safeToRemove(r.dir, join(r.dir, 'build')), false);
  assert.equal(safeToRemove(r.dir, join(r.dir, 'docs', 'report.md')), false);
  assert.equal(safeToRemove(r.dir, r.outside), false);
});

test('arguments, citation folders and a root that is not a repo', (t) => {
  assert.deepEqual(parseArgs([]), { apply: false, buildDays: 7, mediaDays: 14 });
  assert.deepEqual(parseArgs(['--apply', '--build-days=3', '--media-days=9']), { apply: true, buildDays: 3, mediaDays: 9 });
  for (const bad of [['--build-days=0'], ['--media-days=x'], ['--force']]) assert.equal(main(bad, { ...say(), root: tmpdir() }), 2, bad.join(' '));
  const cited = new Set(['evidence/n3']);
  assert.ok(isCited('evidence/n3/take/a.mp4', cited));
  assert.ok(!isCited('evidence/n33/a.mp4', cited), 'a folder name prefix is not a citation');
  const bare = mkdtempSync(join(tmpdir(), 'gtai-prune-bare-'));
  t.after(() => rmSync(bare, { recursive: true, force: true }));
  const e = say();
  assert.equal(main([], { ...e, root: bare }), 2);
  assert.match(e.lines[0], /is not a git repository/);
});
