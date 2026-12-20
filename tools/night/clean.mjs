#!/usr/bin/env node
// After a night: what it left running and lying around, listed, and removed with --apply.
//   node tools/night/night.mjs clean --night=n39 [--older=<minutes>] [--lanes] [--apply]
//   runs   live Godot runs the run ledger knows in the night's integration worktree (the merge started
//          them); with --lanes also those in the lane worktrees. --apply ends each process tree.
//   temp   the gtai-* leftovers in Temp (tools/merge/sweep.mjs): stale = older than --older (default 60
//          min) and owned by no live process; --apply removes them and prunes git's worktree list.
//   branch `rehearse-<night>-*` branches no worktree is on (a killed `night rehearse`); --apply deletes them.
//   avi    raw captures (*.avi) under the night worktrees' build/ folders, older than --older: a film
//          deletes its avi after a good encode, a killed one leaves gigabytes. --apply deletes them.
//   store  the retention pass over the checkout's own build/ and evidence/ media (tools/storage/prune.mjs:
//          7 days for a build/<run>/ folder, 14 for uncited evidence media); --apply removes what is stale.
// Without --apply nothing is changed (a dry run is the default). Only pids from the ledger are ended,
// never a process by name. Exit: 0 (the last line is the verdict), 2 usage.
import { spawnSync } from 'node:child_process';
import { existsSync, readdirSync, rmSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { activeRuns } from '../lib/run_ledger.mjs';
import { main as sweep } from '../merge/sweep.mjs';
import { main as prune } from '../storage/prune.mjs';
import { ago, git, nightTrees, parseFlags } from './lib.mjs';

const USAGE = 'usage: node tools/night/night.mjs clean --night=<name> [--older=<minutes>] [--lanes] [--apply]';
const SPEC = { night: 'value', older: 'value', lanes: 'switch', apply: 'switch', 'dry-run': 'switch' };
const norm = (p) => String(p ?? '').replace(/\\/g, '/').toLowerCase();

/** Ends a process tree by pid. True when the kill was sent. */
export function endTree(pid) {
  const r = process.platform === 'win32' ? spawnSync('taskkill', ['/PID', String(pid), '/T', '/F'], { windowsHide: true })
    : spawnSync('kill', ['-TERM', String(pid)]);
  return r.status === 0;
}

/** Raw captures under `dir` (at most `depth` folders down): [{path, bytes, ageMin}]. */
export function rawCaptures(dir, now = Date.now(), depth = 6) {
  const out = [];
  if (depth < 0 || !existsSync(dir)) return out;
  let entries = [];
  try { entries = readdirSync(dir, { withFileTypes: true }); } catch { return out; }
  for (const e of entries) {
    const path = join(dir, e.name);
    if (e.isDirectory()) { if (e.name !== '.godot' && e.name !== 'node_modules') out.push(...rawCaptures(path, now, depth - 1)); }
    else if (/\.avi$/i.test(e.name)) { try { const st = statSync(path); out.push({ path, bytes: st.size, ageMin: (now - st.mtimeMs) / 60000 }); } catch { /* vanished */ } }
  }
  return out;
}

export function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = git, runs = null, kill = endTree, sweepMain = sweep, pruneMain = prune, now = Date.now(), sweepDeps = {} } = {}) {
  const p = parseFlags(argv, SPEC, 'clean');
  const f = p.flags ?? {};
  if (p.error || !f.night || (f.older && !/^\d+$/.test(f.older))) { err(`${p.error ?? (f.night ? 'clean: --older=<minutes> is a number' : 'clean: --night=<name> is required')}\n${USAGE}`); return 2; }
  const apply = f.apply === true && !f['dry-run'];
  const older = Number(f.older ?? 60);
  const trees = nightTrees(here, f.night, run);
  const mine = [...(trees.int ? [trees.int] : []), ...(f.lanes ? trees.lanes : [])];
  const others = f.lanes ? [] : trees.lanes;
  const live = runs ?? activeRuns({ excludeSelf: true });
  const inTree = (list) => live.filter((r) => list.some((w) => norm(w.path) === norm(r.worktree)));
  let ended = 0;
  for (const r of inTree(mine)) {
    const pids = [r.childPid, r.pid].filter((x) => Number.isInteger(x) && x > 0);
    const did = apply ? pids.map((pid) => kill(pid)).some(Boolean) : false;
    if (did) ended++;
    out(`clean: run   ${r.kind} pid ${pids.join('/')} for ${ago(now - r.start)} in ${r.worktree}${apply ? (did ? ' ENDED' : ' NOT ENDED') : ''}`);
  }
  const theirs = inTree(others);
  if (theirs.length) out(`clean: note  ${theirs.length} live Godot run(s) in lane worktrees are left alone (${[...new Set(theirs.map((r) => r.branch))].join(', ')}); --lanes includes them`);
  const sweepLines = [];
  sweepMain([`--older=${older}`, ...(apply ? ['--apply'] : [])], { out: (l) => sweepLines.push(l), err: (l) => sweepLines.push(l), ...sweepDeps });
  for (const l of sweepLines.slice(0, -1)) out(`clean: temp  ${l}`);
  let aviMb = 0;
  let aviGone = 0;
  const captures = [...trees.lanes, ...(trees.int ? [trees.int] : [])].flatMap((w) => rawCaptures(join(w.path, 'build'), now)).filter((c) => c.ageMin >= older);
  for (const c of captures) {
    const mb = Math.round(c.bytes / 1048576);
    aviMb += mb;
    let done = '';
    if (apply) { try { rmSync(c.path, { force: true }); aviGone++; done = ' REMOVED'; } catch (e) { done = ` NOT REMOVED (${e.code ?? e.message})`; } }
    out(`clean: avi   ${String(mb).padStart(6)} MB ${ago(c.ageMin * 60000)} old ${c.path}${done}`);
  }
  // A rehearsal that was killed leaves its branch (its worktree is a Temp leftover the sweep takes).
  const held = new Set(trees.all.map((w) => w.branch));
  const stale = run(here, ['for-each-ref', '--format=%(refname:short)', `refs/heads/rehearse-${f.night}-*`]).stdout.split('\n').filter((b) => b && !held.has(b));
  for (const b of stale) out(`clean: branch ${b} (a rehearsal's, no worktree is on it)${apply ? (run(here, ['branch', '-D', b]).ok ? ' REMOVED' : ' NOT REMOVED') : ''}`);
  const storeLines = [];
  pruneMain(apply ? ['--apply'] : [], { out: (l) => storeLines.push(l), err: (l) => storeLines.push(l), root: here });
  for (const l of storeLines) out(`clean: store ${l.replace(/^prune: /, '')}`);
  const temp = (sweepLines.at(-1) ?? 'sweep: nothing').replace(/^sweep: /, '');
  out(`clean: ${apply ? 'DONE' : 'DRY RUN'}: ${inTree(mine).length} Godot run(s)${apply ? ` (${ended} ended)` : ''}; temp: ${temp}; `
    + `${captures.length} raw avi older than ${older} min, ${aviMb} MB${apply ? ` (${aviGone} removed)` : ''}${apply ? '' : '; --apply removes what is listed as stale'}`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
