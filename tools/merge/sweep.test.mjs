import assert from 'node:assert/strict';
import { existsSync, mkdirSync, mkdtempSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, join } from 'node:path';
import test from 'node:test';
import { main, parseArgs, survey, verdict } from './sweep.mjs';

test('verdict: live, locked and lock-held rows are kept; only old idle ones are stale', () => {
  const base = { ageH: 10, registered: false, locked: false, live: false, lockAlive: false };
  assert.equal(verdict(base), 'stale');
  assert.match(verdict({ ...base, live: true }), /live run/);
  assert.match(verdict({ ...base, locked: true }), /locked/);
  assert.match(verdict({ ...base, lockAlive: true }), /mutate lock/);
  assert.match(verdict({ ...base, ageH: 1 }), /younger/);
});

test('survey lists gtai-* dirs only, ages them, and never calls a live run root stale', (t) => {
  const tmp = mkdtempSync(join(tmpdir(), 'gtai-sweeptest-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));
  for (const d of ['gtai-gate-old', 'gtai-mutate-live', 'gtai-fresh', 'other-dir']) mkdirSync(join(tmp, d));
  const now = Date.now();
  const old = (now - 12 * 3600000) / 1000;
  utimesSync(join(tmp, 'gtai-gate-old'), old, old);
  utimesSync(join(tmp, 'gtai-mutate-live'), old, old);
  const rows = survey({ tmp, root: tmp, now, runs: [{ worktree: join(tmp, 'gtai-mutate-live') }] });
  const by = Object.fromEntries(rows.map((r) => [basename(r.path), r.verdict]));
  assert.deepEqual(Object.keys(by).sort(), ['gtai-fresh', 'gtai-gate-old', 'gtai-mutate-live']);
  assert.equal(by['gtai-gate-old'], 'stale');
  assert.match(by['gtai-mutate-live'], /live run/);
  assert.match(by['gtai-fresh'], /younger/);
});

// n39: ownership. A folder is never stale while a live process holds a lease on it or names it on its
// command line, whatever its age; --older picks the age; orphan markers go with the sweep.
function temp(t) {
  const tmp = mkdtempSync(join(tmpdir(), 'gtai-sweeptest-'));
  t.after(() => rmSync(tmp, { recursive: true, force: true }));
  const age = (name, minutes) => { const at = (Date.now() - minutes * 60000) / 1000; utimesSync(join(tmp, name), at, at); };
  return { tmp, age };
}

test('a snapshot with a live lease, and a folder a running process names, are kept at any age; a dead lease is not an owner', (t) => {
  const { tmp, age } = temp(t);
  for (const d of ['gtai-film-leased', 'gtai-film-dead', 'gtai-film-named']) { mkdirSync(join(tmp, d)); age(d, 600); }
  writeFileSync(join(tmp, `gtai-film-leased.gtai-snapshot.lease-${process.pid}`), 'x');
  writeFileSync(join(tmp, 'gtai-film-dead.gtai-snapshot.lease-999999'), 'x');
  const cmds = [`godot.exe --headless --path ${join(tmp, 'gtai-film-named', 'project')} -- --seed=1`];
  const rows = survey({ tmp, root: tmp, runs: [], cmds, alive: (pid) => pid === process.pid });
  const by = Object.fromEntries(rows.map((r) => [basename(r.path), r.verdict]));
  assert.equal(by['gtai-film-leased'], `keep: leased by pid ${process.pid}`);
  assert.equal(by['gtai-film-named'], 'keep: a running process names it');
  assert.equal(by['gtai-film-dead'], 'stale');
});

test('--older=<minutes> sets the age; the dry run removes nothing; --apply removes stale folders with their marker and orphans', (t) => {
  const { tmp, age } = temp(t);
  for (const d of ['gtai-film-old', 'gtai-gate-young']) mkdirSync(join(tmp, d));
  for (const f of ['gtai-film-old.gtai-snapshot', 'gtai-film-gone.gtai-snapshot', 'gtai-film-gone.gtai-snapshot.lease-999999', 'gtai-film-new.gtai-snapshot']) writeFileSync(join(tmp, f), 'sha\n');
  for (const n of ['gtai-film-old', 'gtai-film-gone.gtai-snapshot', 'gtai-film-gone.gtai-snapshot.lease-999999']) age(n, 90);
  age('gtai-gate-young', 20);
  const deps = (lines) => ({ out: (l) => lines.push(l), err: (l) => lines.push(l), tmp, root: tmp, runs: [], cmds: () => [] });
  const dry = [];
  assert.equal(main(['--older=60'], deps(dry)), 0);
  assert.match(dry.at(-1), /^sweep: 5 gtai-\* leftover\(s\), \d+ MB, 3 stale \(older than 60 min, no live owner\) \(dry run; --apply removes them\)$/);
  assert.ok(dry.some((l) => l.startsWith('keep: younger than 1 h') && l.endsWith('gtai-gate-young')), dry.join('\n'));
  assert.ok(existsSync(join(tmp, 'gtai-film-old')), 'a dry run removes nothing');
  const real = [];
  assert.equal(main(['--older=60', '--apply'], deps(real)), 0);
  for (const gone of ['gtai-film-old', 'gtai-film-old.gtai-snapshot', 'gtai-film-gone.gtai-snapshot', 'gtai-film-gone.gtai-snapshot.lease-999999']) assert.equal(existsSync(join(tmp, gone)), false, gone);
  for (const kept of ['gtai-gate-young', 'gtai-film-new.gtai-snapshot']) assert.ok(existsSync(join(tmp, kept)), kept);
  assert.equal(real.filter((l) => / REMOVED$/.test(l)).length, 3);
  assert.match(real.at(-1), /3 stale .*MB removed, worktrees pruned$/);
});

test('a removal that fails is said on its line and counted; bad arguments are usage (exit 2)', (t) => {
  const { tmp, age } = temp(t);
  mkdirSync(join(tmp, 'gtai-film-held')); age('gtai-film-held', 600);
  const lines = [];
  const code = main(['--apply'], { out: (l) => lines.push(l), tmp, root: tmp, runs: [], cmds: () => [], del: () => { throw new Error('EBUSY: in use'); } });
  assert.equal(code, 0);
  assert.match(lines[0], /NOT REMOVED \(EBUSY: in use\)$/);
  assert.match(lines.at(-1), /1 NOT removed/);
  assert.match(parseArgs(['--older=soon']).error, /bad argument --older=soon/);
  assert.deepEqual(parseArgs(['--older=1440', '--apply']), { apply: true, olderMin: 1440 });
});
