#!/usr/bin/env node
// Temp leftovers sweep (09 CH-10): the gtai-* dirs runs leave in %LOCALAPPDATA%\Temp (gate, mutate,
// precommit, merge-clash, break-git, lintscope, release-compile, melee-baseline, ...).
//   node tools/merge/sweep.mjs              dry run: each leftover with age, size, worktree registration, verdict
//   node tools/merge/sweep.mjs --apply      removes the stale ones, then `git worktree prune`
// Stale = older than STALE_HOURS, not the worktree of a live run (tools/lib/run_ledger.mjs), not a locked git
// worktree, no live mutate lock (tools/mutate/sweep.mjs lockPid). A registered worktree goes through
// `git worktree remove --force`; anything else is deleted. The owner's rule: every merge removes them.
import { execFileSync } from 'node:child_process';
import { existsSync, readdirSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { activeRuns } from '../lib/run_ledger.mjs';
import { lockPid, pidAlive } from '../mutate/sweep.mjs';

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

/** Pure verdict per row {path, ageH, registered, locked, live, lockAlive}: 'keep: <why>' or 'stale'. */
export function verdict(r, staleHours = STALE_HOURS) {
  if (r.live) return 'keep: a live run uses it';
  if (r.locked) return 'keep: a locked git worktree';
  if (r.lockAlive) return 'keep: a live mutate lock';
  if (r.ageH < staleHours) return `keep: younger than ${staleHours} h`;
  return 'stale';
}

export function survey({ tmp = tmpdir(), root = ROOT, now = Date.now(), runs = activeRuns({ excludeSelf: false }) } = {}) {
  const wts = worktrees(root);
  const liveRoots = new Set(runs.map((e) => norm(e.worktree ?? '')));
  const rows = (existsSync(tmp) ? readdirSync(tmp, { withFileTypes: true }) : [])
    .filter((e) => e.isDirectory() && e.name.startsWith('gtai-'))
    .map((e) => {
      const path = join(tmp, e.name);
      const st = statSync(path);
      const wt = wts.get(norm(path));
      const pid = lockPid(path);
      const r = { path, ageH: (now - st.mtimeMs) / 3600000, registered: Boolean(wt), locked: Boolean(wt?.locked),
        live: liveRoots.has(norm(path)), lockAlive: pid !== null && pidAlive(pid) };
      return { ...r, verdict: verdict(r) };
    });
  return rows.sort((a, b) => b.ageH - a.ageH);
}

function remove(row, root) {
  if (row.registered) execFileSync('git', ['-C', root, 'worktree', 'remove', '--force', row.path], { stdio: 'ignore' });
  else rmSync(row.path, { recursive: true, force: true });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const apply = process.argv.includes('--apply');
  const rows = survey();
  let freed = 0;
  for (const r of rows) {
    const s = sizeOf(r.path);
    const mb = Math.round(s.bytes / 1048576);
    let done = '';
    if (apply && r.verdict === 'stale') {
      try { remove(r, ROOT); done = ' REMOVED'; freed += mb; } catch (e) { done = ` NOT REMOVED (${String(e.message).split('\n')[0]})`; }
    }
    console.log(`${r.verdict.padEnd(32)} ${String(Math.round(r.ageH)).padStart(4)} h ${String(mb).padStart(6)}${s.capped ? '+' : ' '} MB ${r.registered ? 'worktree' : 'dir     '} ${r.path}${done}`);
  }
  if (apply) execFileSync('git', ['-C', ROOT, 'worktree', 'prune'], { stdio: 'ignore' });
  const stale = rows.filter((r) => r.verdict === 'stale').length;
  console.log(`sweep: ${rows.length} gtai-* leftover(s), ${stale} stale${apply ? `, ${freed} MB removed, worktrees pruned` : ' (dry run; --apply removes them)'}`);
}
