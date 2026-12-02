#!/usr/bin/env node
// PF-08: the idle-machine stall census. Scripted play on the RELEASE windows-perf export
// (build/export/fight-gate/RTAI-bench.exe, made by fight_gate): the street and survival for --waves
// each (seeded bots), once with vsync as shipped (mailbox) and once with vsync off, every run writing
// its own hitch log (--hitch-log). Then tools/perf/hitches.mjs summarises them by cause, and the run
// counts `outside` or `pump` frames over 50 ms: 0 in the census closes the TEL-03 standing risk on
// this host; any one names the frame to trace with WPR (OC-4).
// Run it only in a quiet window (window_plan's pf08-census step): on a busy machine `outside` is the
// other processes.
//   node tools/perf/census.mjs [--waves=10] [--out=<dir>] [--dry-run]
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { parseLog } from './hitches.mjs';

const EXE = join(ROOT, 'build', 'export', 'fight-gate', 'RTAI-bench.exe');
export const RUNS = [
  { id: 'street-vsync', args: ['--open=street', '--seed=7', '--bot=average', '--pick=greedy', '--controls=wheel', '--pick-view'], vsync: true },
  { id: 'survival-vsync', args: ['--open=survival', '--seed=1', '--bot=average', '--pick-view'], vsync: true },
  { id: 'street-novsync', args: ['--open=street', '--seed=7', '--bot=average', '--pick=greedy', '--controls=wheel', '--pick-view'], vsync: false },
  { id: 'survival-novsync', args: ['--open=survival', '--seed=1', '--bot=average', '--pick-view'], vsync: false },
];

/** Engine and user args of one census run. */
export function argsOf(run, waves, log) {
  return ['--screen', '0', '--resolution', '1920x1080', ...(run.vsync ? [] : ['--disable-vsync']), '--', ...run.args, `--waves=${waves}`, `--hitch-log=${log}`];
}

/** Frames over `ms` attributed `outside` or `pump` in the census logs. */
export function standing(text, ms = 50) {
  const { sessions } = parseLog(text);
  return [...sessions.values()].flatMap((s) => s.records).filter((r) => (r.cause === 'outside' || r.cause === 'pump') && r.wall_ms > ms);
}

async function main(argv) {
  const waves = Number((argv.find((a) => a.startsWith('--waves=')) || '=10').split('=')[1]);
  const out = resolve(ROOT, (argv.find((a) => a.startsWith('--out=')) || '').slice(6) || join('build', 'perf', 'census'));
  for (const run of RUNS) console.log(`census: ${run.id}: RTAI-bench.exe ${argsOf(run, waves, join(out, `${run.id}.jsonl`)).join(' ')}`);
  if (argv.includes('--dry-run')) return 0;
  if (!existsSync(EXE)) { console.error(`census: no ${EXE}: run fight_gate once (it exports windows-perf)`); return 2; }
  mkdirSync(out, { recursive: true });
  for (const run of RUNS) {
    const log = join(out, `${run.id}.jsonl`).replace(/\\/g, '/');
    await new Promise((done) => spawn(EXE, argsOf(run, waves, log), { cwd: join(ROOT, 'build', 'export', 'fight-gate'), stdio: 'ignore' }).on('close', done));
  }
  const text = readdirSync(out).filter((n) => n.endsWith('.jsonl')).map((n) => readFileSync(join(out, n), 'utf8')).join('\n');
  const bad = standing(text);
  await new Promise((done) => spawn(process.execPath, ['tools/perf/hitches.mjs', out], { cwd: ROOT, stdio: 'inherit' }).on('close', done));
  console.log(`census: ${bad.length} outside/pump frame(s) over 50 ms${bad.length ? `: ${bad.slice(0, 5).map((r) => `${r.session} frame ${r.frame} ${r.wall_ms} ms ${r.cause}`).join('; ')}` : ''}`);
  return bad.length ? 1 : 0;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(await main(process.argv.slice(2)));
