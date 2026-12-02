#!/usr/bin/env node
// Hitch log summary (PF-02): per session (the header line of a `user://logs/hitches/<utc>-<pid>.jsonl`)
// the frames over 25 ms by cause, the mean of each phase, the share with a named cause, and the top
// frames by wall time with their ticks. Reads a file or a folder of them; the old shared
// `hitches.jsonl` (no headers) groups under `legacy`, split at each frame-counter reset.
//   node tools/perf/hitches.mjs <file|dir>... [--top=10] [--json]
// Exit 0, or 2 when nothing could be read.
import { existsSync, readFileSync, readdirSync, statSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

export const PHASES = ['script_ms', 'flush_ms', 'draw_ms', 'pump_ms', 'physics_ms', 'game_ms', 'render_cpu_ms', 'render_gpu_ms', 'canary_gap_ms'];

/** Sessions from JSONL text: [{id, header, records}], plus the count of lines that did not parse. */
export function parseLog(text, sessions = new Map(), state = { torn: 0, legacyRun: 0, lastFrame: 0 }) {
  let current = null;
  for (const line of String(text).split(/\r?\n/)) {
    if (!line.trim()) continue;
    let rec;
    try { rec = JSON.parse(line); } catch { state.torn += 1; continue; }
    if (rec.kind === 'session') {
      current = rec.session;
      if (!sessions.has(current)) sessions.set(current, { id: current, header: rec, records: [] });
      continue;
    }
    let id = rec.session ?? current;
    if (!id) {
      if ((rec.frame ?? 0) < state.lastFrame) state.legacyRun += 1;
      state.lastFrame = rec.frame ?? 0;
      id = `legacy#${state.legacyRun}`;
    }
    if (!sessions.has(id)) sessions.set(id, { id, header: null, records: [] });
    sessions.get(id).records.push(rec);
  }
  return { sessions, state };
}

/** One session's summary: counts by cause, phase means, the named share and the top frames. */
export function summarize(session, top = 10) {
  const recs = session.records;
  const causes = {};
  for (const r of recs) causes[r.cause ?? '?'] = (causes[r.cause ?? '?'] ?? 0) + 1;
  const means = {};
  for (const p of PHASES) {
    const have = recs.filter((r) => typeof r[p] === 'number');
    if (have.length) means[p] = +(have.reduce((s, r) => s + r[p], 0) / have.length).toFixed(2);
  }
  const named = recs.length ? (recs.length - (causes.unexplained ?? 0)) / recs.length : 1;
  const worst = [...recs].sort((a, b) => b.wall_ms - a.wall_ms).slice(0, top)
    .map((r) => ({ frame: r.frame, tick: r.tick, wall_ms: r.wall_ms, cause: r.cause }));
  return { id: session.id, header: session.header, frames: recs.length, causes, named: +named.toFixed(4), means, worst };
}

function filesOf(paths) {
  const out = [];
  for (const p of paths) {
    if (!existsSync(p)) continue;
    if (statSync(p).isDirectory()) out.push(...readdirSync(p).filter((n) => n.endsWith('.jsonl')).sort().map((n) => join(p, n)));
    else out.push(p);
  }
  return out;
}

export function main(argv, log = console.log) {
  const paths = argv.filter((a) => !a.startsWith('--'));
  const top = Number((argv.find((a) => a.startsWith('--top=')) || '=10').split('=')[1]);
  const files = filesOf(paths);
  if (!files.length) { log('usage: node tools/perf/hitches.mjs <file|dir>... [--top=10] [--json] (nothing readable)'); return 2; }
  const sessions = new Map();
  const state = { torn: 0, legacyRun: 0, lastFrame: 0 };
  for (const f of files) parseLog(readFileSync(f, 'utf8'), sessions, state);
  const sums = [...sessions.values()].map((s) => summarize(s, top));
  if (argv.includes('--json')) { log(JSON.stringify({ schema: 'gtai.hitch-summary/1', files: files.length, torn: state.torn, sessions: sums }, null, 1)); return 0; }
  log(`hitches: ${files.length} file(s), ${sums.length} session(s), ${state.torn} torn line(s)`);
  for (const s of sums) {
    const h = s.header;
    log(`${s.id}: ${s.frames} frames over 25 ms, ${(s.named * 100).toFixed(1)} % named${h ? `; ${h.exe ? 'exe' : 'editor'} ${h.main_scene} ${h.driver} device ${h.device} window ${h.window}` : ''}`);
    log(`  causes: ${Object.entries(s.causes).sort((a, b) => b[1] - a[1]).map(([c, n]) => `${c} ${n}`).join(', ')}`);
    log(`  phase means (ms): ${Object.entries(s.means).map(([p, v]) => `${p.replace('_ms', '')} ${v}`).join(', ')}`);
    for (const w of s.worst) log(`  ${String(w.wall_ms).padStart(8)} ms  frame ${w.frame} tick ${w.tick} ${w.cause}`);
  }
  return 0;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(main(process.argv.slice(2)));
