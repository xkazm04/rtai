#!/usr/bin/env node
// n39 foes: the gauntlet's waves on many seeds, new kinds off against on, and a bot that ignores their tells
// against one that answers them late like a person (project/dev/n39_foes/foe_reader_pilot.gd).
//   node tools/film/foe_lab_batch.mjs --out=<file.jsonl> [--seeds=1-20] [--waves=6] [--configs=off,ignore,reader,parry] [-- <game flags>]
//   node tools/film/foe_lab_batch.mjs --out=<file.jsonl> --table        (print the table of a finished or partial file)
// One headless foe_lab run at a time through tools/dev/run.mjs (the governor env applies); a row per run is
// appended to --out, and a (config, seed) already in the file is skipped, so a cut batch resumes.
// Game flags default to --n39=on --stance=on --bot=average. Configs: off = --new-foes=off with the game's bot;
// ignore = the kinds on, the game's bot (it reads none of their tells); reader = the bot that sidesteps or rolls
// late; parry = the bot that parries late; reflex = the reader who rolls near an armed snapper as near anything else;
// backoff = the reader who backs off a close blow, still firing, instead of raising his guard (round 2's reader).
import { spawnSync } from 'node:child_process';
import { appendFileSync, existsSync, mkdirSync, readFileSync } from 'node:fs';
import { dirname, isAbsolute, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';

export const CONFIGS = {
  off: ['--answer=bot', '--new-foes=off'],
  ignore: ['--answer=bot'],
  reader: ['--answer=reader'],
  parry: ['--answer=reader-parry'],
  reflex: ['--answer=reader-reflex'],
  backoff: ['--answer=reader-backoff'],
};
const NEW_WEAPONS = ['pounce', 'rake', 'hook', 'haul_punch', 'lob', 'swat', 'snap', 'snap_catch'];

/** {out, seeds: number[], waves, configs: string[], table, flags} or throws. */
export function parse(argv) {
  const dash = argv.indexOf('--');
  const own = dash >= 0 ? argv.slice(0, dash) : argv;
  const v = { seeds: '1-20', waves: '6', configs: 'off,ignore,reader' };
  let table = false;
  for (const a of own) {
    const m = /^--(out|seeds|waves|configs)=(.+)$/.exec(a);
    if (m) v[m[1]] = m[2];
    else if (a === '--table') table = true;
    else throw new Error(`foe_lab_batch: bad argument ${a}`);
  }
  if (!v.out) throw new Error('foe_lab_batch: --out=<file.jsonl> is required');
  const range = /^(\d+)-(\d+)$/.exec(v.seeds);
  const seeds = range ? Array.from({ length: Number(range[2]) - Number(range[1]) + 1 }, (_, i) => Number(range[1]) + i) : v.seeds.split(',').map(Number);
  if (!seeds.length || seeds.some((s) => !Number.isInteger(s) || s < 0)) throw new Error('foe_lab_batch: --seeds=<a-b> or <a,b,c>');
  const configs = v.configs.split(',');
  const unknown = configs.filter((c) => !Object.hasOwn(CONFIGS, c));
  if (unknown.length) throw new Error(`foe_lab_batch: unknown config ${unknown.join(', ')}`);
  const waves = Number(v.waves);
  if (!(waves >= 1 && waves <= 12)) throw new Error('foe_lab_batch: --waves must be 1..12');
  const flags = dash >= 0 ? argv.slice(dash + 1) : ['--n39=on', '--stance=on', '--bot=average'];
  return { out: isAbsolute(v.out) ? v.out : join(ROOT, v.out), seeds, waves, configs, table, flags };
}

/** The foe_lab flags of one run. */
export function labArgs(a, config, seed) {
  return ['--lab=wave', `--lab-wave=${a.waves}`, '--lab-s=900', `--seed=${seed}`, ...CONFIGS[config], ...a.flags];
}

const median = (xs) => { const s = [...xs].sort((p, q) => p - q); return s.length ? (s[(s.length - 1) >> 1] + s[s.length >> 1]) / 2 : 0; };
const mean = (xs) => (xs.length ? xs.reduce((p, q) => p + q, 0) / xs.length : 0);

/** Per config: runs, survived, hp lost (median, mean), hp taken from the new kinds' own blows, kills, what the reader saw. */
export function summarize(rows) {
  const out = {};
  for (const r of rows) (out[r.config] ??= []).push(r);
  return Object.fromEntries(Object.entries(out).map(([config, rs]) => {
    const own = rs.map((r) => NEW_WEAPONS.reduce((s, w) => s + (r.by?.[w] ?? 0), 0));
    const died = {};
    for (const r of rs) if (!r.rivet_alive) died[r.wave] = (died[r.wave] ?? 0) + 1;
    const reader = rs.filter((r) => r.reader);
    const sum = (k) => reader.reduce((s, r) => s + r.reader[k], 0);
    return [config, {
      runs: rs.length, survived: rs.filter((r) => r.rivet_alive).length, died_in_wave: died,
      hp_lost_median: Math.round(median(rs.map((r) => r.hp_lost))), hp_lost_mean: Math.round(mean(rs.map((r) => r.hp_lost))),
      hp_to_new_kinds_mean: Math.round(mean(own)), new_kills_mean: Number(mean(rs.map((r) => r.kills ?? 0)).toFixed(1)),
      ...(reader.length && { cues_seen: sum('seen'), cues_answered: sum('answered'), cues_missed: sum('missed') }),
    }];
  }));
}

export function table(summary) {
  const head = '| config | runs | survived | died in wave | hp lost median | mean | hp to the new kinds (mean) | new kinds killed (mean) | cues seen / answered / missed |';
  const lines = Object.entries(summary).map(([c, s]) => {
    const died = Object.entries(s.died_in_wave).map(([w, n]) => `w${w} x${n}`).join(', ') || '-';
    const cues = s.cues_seen === undefined ? '-' : `${s.cues_seen} / ${s.cues_answered} / ${s.cues_missed}`;
    return `| ${c} | ${s.runs} | ${s.survived} | ${died} | ${s.hp_lost_median} | ${s.hp_lost_mean} | ${s.hp_to_new_kinds_mean} | ${s.new_kills_mean} | ${cues} |`;
  });
  return [head, '|---|---|---|---|---|---|---|---|---|', ...lines].join('\n');
}

export function readRows(file) {
  if (!existsSync(file)) return [];
  return readFileSync(file, 'utf8').split('\n').filter(Boolean).map((l) => JSON.parse(l));
}

function runOne(a, config, seed) {
  const r = spawnSync(process.execPath, [join(ROOT, 'tools/dev/run.mjs'), 'foe_lab', '--timeout=420', ...labArgs(a, config, seed)],
    { cwd: ROOT, encoding: 'utf8', maxBuffer: 64 * 1024 * 1024 });
  const text = (r.stdout ?? '') + (r.stderr ?? '');
  const log = /run: log (.+\.log)/.exec(text)?.[1]?.trim();
  const body = log && existsSync(log) ? readFileSync(log, 'utf8') : text;
  const tally = /foe-lab: (\{.*\})/.exec(body);
  const errors = (body.match(/SCRIPT ERROR/g) ?? []).length;
  return tally ? { config, seed, errors, ...JSON.parse(tally[1]) } : { config, seed, errors, failed: true };
}

async function main(argv) {
  let a;
  try { a = parse(argv); } catch (e) { console.error(e.message); return 2; }
  if (!a.table) {
    mkdirSync(dirname(a.out), { recursive: true });
    const done = new Set(readRows(a.out).map((r) => `${r.config}:${r.seed}`));
    for (const seed of a.seeds) {
      for (const config of a.configs) {
        if (done.has(`${config}:${seed}`)) continue;
        const t0 = Date.now();
        const row = runOne(a, config, seed);
        appendFileSync(a.out, JSON.stringify(row) + '\n');
        console.log(`foe_lab_batch: seed ${seed} ${config}: ${row.failed ? 'FAILED' : `wave ${row.wave}, hp lost ${row.hp_lost}, alive ${row.rivet_alive}`} (${Math.round((Date.now() - t0) / 1000)} s)`);
      }
    }
  }
  const rows = readRows(a.out).filter((r) => !r.failed);
  console.log(table(summarize(rows)));
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(await main(process.argv.slice(2)));
