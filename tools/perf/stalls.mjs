#!/usr/bin/env node
// PF-07 / PF-08: the whole-frame stalls in a set of FightFrames logs (gtai.fight-frames/1), e.g. a
// fight_gate output folder. A stall is a frame over --ms (100) after the first presented frame; each
// is listed with its frame index, tick, the engine time it ended at (engine_ms_at_first + the walls
// before it: "about 4 s after launch" is that column) and its phase split (process, flush, draw,
// pump, physics). Per arm (the file name's `<scene>-<arm>-<round>`) it counts runs with a stall, the
// bar PF-07 sets (0 frames over 100 ms after the first frame in 20 runs).
//   node tools/perf/stalls.mjs <dir|file>... [--ms=100] [--json]
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { basename, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

/** The stalls of one log: [{frame, tick, wall_ms, engine_ms, process, flush, draw, pump, physics}]. */
export function stallsOf(doc, ms = 100) {
  const wall = doc.wall_ms ?? [];
  const out = [];
  let t = doc.engine_ms_at_first ?? 0;
  for (let i = 0; i < wall.length; i++) {
    t += wall[i];
    if (i === 0 || wall[i] <= ms) continue;
    const at = (k) => +((doc[k]?.[i] ?? 0).toFixed(1));
    out.push({ frame: i, tick: doc.tick?.[i] ?? -1, wall_ms: +wall[i].toFixed(1), engine_ms: Math.round(t),
      process: at('process_ms'), flush: at('flush_ms'), draw: at('draw_ms'), pump: at('pump_ms'), physics: at('physics_ms') });
  }
  return out;
}

/** `city-base-3.json` -> {scene: 'city', arm: 'base'}; anything else is its own arm. */
export function armOf(file) {
  const m = basename(file).match(/^([^-]+)-(.+)-\d+\.json$/);
  return m ? { scene: m[1], arm: m[2] } : { scene: '?', arm: basename(file) };
}

/** Per scene/arm: runs, runs with a stall, and every stall. */
export function census(entries, ms = 100) {
  const rows = new Map();
  for (const { file, doc } of entries) {
    const { scene, arm } = armOf(file);
    const key = `${scene}/${arm}`;
    const row = rows.get(key) ?? { key, runs: 0, withStall: 0, stalls: [] };
    const s = stallsOf(doc, ms);
    row.runs += 1;
    row.withStall += s.length ? 1 : 0;
    row.stalls.push(...s.map((x) => ({ file: basename(file), ...x })));
    rows.set(key, row);
  }
  return [...rows.values()];
}

function logsIn(paths) {
  const out = [];
  for (const p of paths) {
    if (!existsSync(p)) continue;
    const files = statSync(p).isDirectory() ? readdirSync(p).filter((n) => n.endsWith('.json') && n !== 'gate.json').map((n) => join(p, n)) : [p];
    for (const f of files) {
      try {
        const doc = JSON.parse(readFileSync(f, 'utf8'));
        if (doc.schema === 'gtai.fight-frames/1') out.push({ file: f, doc });
      } catch { /* not a frame log */ }
    }
  }
  return out;
}

export function main(argv, log = console.log) {
  const ms = Number((argv.find((a) => a.startsWith('--ms=')) || '=100').split('=')[1]);
  const entries = logsIn(argv.filter((a) => !a.startsWith('--')));
  if (!entries.length) { log('usage: node tools/perf/stalls.mjs <dir|file>... [--ms=100] [--json] (no frame logs found)'); return 2; }
  const rows = census(entries, ms);
  if (argv.includes('--json')) { log(JSON.stringify({ schema: 'gtai.stall-census/1', ms, rows }, null, 1)); return 0; }
  for (const r of rows) {
    log(`${r.key}: ${r.withStall} of ${r.runs} runs with a frame over ${ms} ms after the first frame`);
    for (const s of r.stalls) log(`  ${s.file} frame ${s.frame} tick ${s.tick}: ${s.wall_ms} ms at engine ${s.engine_ms} ms (process ${s.process}, flush ${s.flush}, draw ${s.draw}, pump ${s.pump}, physics ${s.physics})`);
  }
  return 0;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(main(process.argv.slice(2)));
