#!/usr/bin/env node
// Temp leftovers sweep (09 CH-10, n39): the gtai-* dirs runs leave in %LOCALAPPDATA%\Temp (film and gate
// snapshots, mutate, precommit, merge-clash, break-git, lintscope, release-compile, melee-baseline, ...).
//   node tools/merge/sweep.mjs [--older=<minutes>]            dry run: each leftover with age, size, owner, verdict
//   node tools/merge/sweep.mjs [--older=<minutes>] --apply    removes the stale ones, then `git worktree prune`
// Stale = older than --older (default 360 min) AND owned by no live process: not the worktree of a live
// run (tools/lib/run_ledger.mjs), not a locked git worktree, no live mutate lock (tools/mutate/sweep.mjs
// lockPid), no live snapshot lease (tools/lib/snapshot.mjs), and no running process whose command line
// names the folder (a Godot started with `--path <it>/project`). A registered worktree goes through
// `git worktree remove --force`; anything else is deleted. A snapshot marker or lease whose folder is
// gone is listed as an orphan and removed with it. The owner's rule: every merge removes them.
// Exit: 0 (the last line is the verdict), 2 usage.
import { execFileSync, spawnSync } from 'node:child_process';
import { existsSync, readdirSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { activeRuns } from '../lib/run_ledger.mjs';
import { lockPid, pidAlive } from '../mutate/sweep.mjs';
import { leasesOf, markerOf } from '../lib/snapshot.mjs';

export const STALE_HOURS = 6;
const norm = (p) => resolve(p).replace(/\\/g, '/').toLowerCase();

/** Bytes under `dir`, counting at most `cap` files (a huge tree reports `>=`). */
export function sizeOf(dir, cap = 50000) {
  let bytes = 0;
  let files = 0;
  const stack = [dir];
  while (stack.length && files < cap) {
    const d = stack.pop();
    let entries = [];
    try { entries = readdirSync(d, { withFileTypes: true }); } catch { continue; }
    for (const e of entries) {
      const p = join(d, e.name);
      if (e.isDirectory()) stack.push(p);
      else { try { bytes += statSync(p).size; files++; } catch { /* vanished */ } }
    }
  }
  return { bytes, capped: files >= cap };
}

/** git worktree list as Map(normalised path -> {locked}). */
export function worktrees(root = ROOT) {
  const out = new Map();
  let text = '';
  try { text = execFileSync('git', ['-C', root, 'worktree', 'list', '--porcelain'], { encoding: 'utf8' }); } catch { return out; }
  let cur = null;
  for (const l of text.split('\n')) {
    if (l.startsWith('worktree ')) { cur = norm(l.slice(9)); out.set(cur, { locked: false }); }
    else if (l.startsWith('locked') && cur) out.get(cur).locked = true;
  }
  return out;
}

/** Pure verdict per row {path, ageH, registered, locked, live, lockAlive, leasePids?, named?}: 'keep: <why>' or 'stale'. */
export function verdict(r, staleHours = STALE_HOURS) {
  if (r.live) return 'keep: a live run uses it';
  if (r.locked) return 'keep: a locked git worktree';
  if (r.lockAlive) return 'keep: a live mutate lock';
  if (r.leasePids?.length) return `keep: leased by pid ${r.leasePids.join(', ')}`;
  if (r.named) return 'keep: a running process names it';
  if (r.ageH < staleHours) return `keep: younger than ${staleHours < 1 ? `${Math.round(staleHours * 60)} min` : `${+staleHours.toFixed(1)} h`}`;
  return 'stale';
}

/** The command line of every running process (one PowerShell or ps call); [] when it cannot be read. */
export function commandLines() {
  const r = process.platform === 'win32'
    ? spawnSync('powershell', ['-NoProfile', '-Command', 'Get-CimInstance Win32_Process | ForEach-Object { $_.CommandLine }'], { encoding: 'utf8', windowsHide: true, maxBuffer: 1 << 26, timeout: 30000 })
    : spawnSync('ps', ['-eo', 'args'], { encoding: 'utf8', maxBuffer: 1 << 26, timeout: 30000 });
  return r.status === 0 ? r.stdout.split('\n').map((l) => l.trim()).filter(Boolean) : [];
}

const SNAP_FILE = /^(gtai-.+)\.gtai-snapshot(\.lease-\d+)?$/;

export function survey({ tmp = tmpdir(), root = ROOT, now = Date.now(), runs = activeRuns({ excludeSelf: false }), staleHours = STALE_HOURS, cmds = [], alive = pidAlive } = {}) {
  const wts = worktrees(root);
  const liveRoots = new Set(runs.map((e) => norm(e.worktree ?? '')));
  const lines = cmds.map((c) => c.replace(/\\/g, '/').toLowerCase());
  const entries = existsSync(tmp) ? readdirSync(tmp, { withFileTypes: true }) : [];
  const dirs = new Set(entries.filter((e) => e.isDirectory()).map((e) => e.name));
  const rows = entries.filter((e) => e.isDirectory() && e.name.startsWith('gtai-'))
    .map((e) => {
      const path = join(tmp, e.name);
      const st = statSync(path);
      const wt = wts.get(norm(path));
      const pid = lockPid(path);
      const r = { path, ageH: (now - st.mtimeMs) / 3600000, registered: Boolean(wt), locked: Boolean(wt?.locked),
        live: liveRoots.has(norm(path)), lockAlive: pid !== null && pidAlive(pid),
        leasePids: leasesOf(path, alive).filter((l) => l.alive).map((l) => l.pid),
        named: lines.some((c) => c.includes(norm(path))) };
      return { ...r, verdict: verdict(r, staleHours) };
    });
  // A snapshot's marker and leases sit beside its folder: with the folder gone they are only litter.
  const orphans = entries.filter((e) => e.isFile() && SNAP_FILE.test(e.name) && !dirs.has(SNAP_FILE.exec(e.name)[1]))
    .map((e) => {
      const path = join(tmp, e.name);
      const r = { path, orphan: true, ageH: (now - statSync(path).mtimeMs) / 3600000, registered: false, locked: false, live: false, lockAlive: false };
      return { ...r, verdict: verdict(r, staleHours) };
    });
  return [...rows, ...orphans].sort((a, b) => b.ageH - a.ageH);
}

function remove(row, root) {
  if (row.orphan) { rmSync(row.path, { force: true }); return; }
  if (row.registered) execFileSync('git', ['-C', root, 'worktree', 'remove', '--force', row.path], { stdio: 'ignore' });
  else rmSync(row.path, { recursive: true, force: true });
  rmSync(markerOf(row.path), { force: true });
  for (const l of leasesOf(row.path)) rmSync(l.file, { force: true });
}

export function parseArgs(argv) {
  const o = { apply: false, olderMin: STALE_HOURS * 60 };
  for (const a of argv) {
    const m = /^--older=(\d+)$/.exec(a);
    if (a === '--apply') o.apply = true;
    else if (a === '--dry-run') o.apply = false;
    else if (m) o.olderMin = Number(m[1]);
    else return { error: `sweep: bad argument ${a}\nusage: node tools/merge/sweep.mjs [--older=<minutes>] [--apply]` };
  }
  return o;
}

/** The whole command. `deps` are injected by tests. */
export function main(argv, { out = console.log, err = console.error, tmp = tmpdir(), root = ROOT, runs, cmds = commandLines, now = Date.now(), del = remove } = {}) {
  const o = parseArgs(argv);
  if (o.error) { err(o.error); return 2; }
  const rows = survey({ tmp, root, now, staleHours: o.olderMin / 60, cmds: cmds(), ...(runs ? { runs } : {}) });
  let freed = 0;
  let total = 0;
  let failed = 0;
  for (const r of rows) {
    const s = r.orphan ? { bytes: statSync(r.path).size, capped: false } : sizeOf(r.path);
    const mb = Math.round(s.bytes / 1048576);
    total += mb;
    let done = '';
    if (o.apply && r.verdict === 'stale') {
      try { del(r, root); done = ' REMOVED'; freed += mb; } catch (e) { failed++; done = ` NOT REMOVED (${String(e.message).split('\n')[0]})`; }
    }
    const kind = r.orphan ? 'orphan  ' : r.registered ? 'worktree' : 'dir     ';
    const age = r.ageH < 1 ? `${String(Math.round(r.ageH * 60)).padStart(4)} m` : `${String(Math.round(r.ageH)).padStart(4)} h`;
    out(`${r.verdict.padEnd(32)} ${age} ${String(mb).padStart(6)}${s.capped ? '+' : ' '} MB ${kind} ${r.path}${done}`);
  }
  if (o.apply) { try { execFileSync('git', ['-C', root, 'worktree', 'prune'], { stdio: 'ignore' }); } catch { /* not a repo in tests */ } }
  const stale = rows.filter((r) => r.verdict === 'stale').length;
  out(`sweep: ${rows.length} gtai-* leftover(s), ${total} MB, ${stale} stale (older than ${o.olderMin} min, no live owner)`
    + `${o.apply ? `, ${freed} MB removed${failed ? `, ${failed} NOT removed` : ''}, worktrees pruned` : ' (dry run; --apply removes them)'}`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
