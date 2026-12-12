#!/usr/bin/env node
// n39 unify: two flag sets side by side, per boss and bot, from numbers.mjs output folders.
// Reads every <dir>/<boss>-<label>-<bots>/boss-numbers.json under the roots given (a folder name is
// <boss>-<label>-<anything>, as the night's queue writes them) and prints one markdown table per boss:
// wins, time to down, Rivet's deaths and the hp he took, for label A and label B.
//   node tools/bosses/versus.mjs --a=lane --b=uni [--bots=duel,humanduel,press,hug,kite] <dir>...
// A fight not won inside the run's --quit counts as not won; its row shows the boss hp left instead.
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

export const BOSSES = ['king', 'servo', 'torque', 'kronk', 'krump'];
export const BOTS = ['duel', 'humanduel', 'press', 'hug', 'kite'];

/** One cell from a bot's summary and runs (numbers.mjs): what the report's table shows. */
export function cell(summary, runs) {
  const left = runs.length ? runs.reduce((a, r) => a + (r.hp_left ?? 0), 0) / runs.length : 0;
  return { wins: `${summary.downed}/${summary.n}`, ttk: summary.ttk_mean_s, deaths: summary.deaths, taken: summary.taken_mean,
    left: +(left * 100).toFixed(0), errors: summary.script_errors ?? 0 };
}

/** { boss: { bot: { label: cell } } } from parsed boss-numbers.json files, each with its folder's label. */
export function collect(files) {
  const out = {};
  for (const { label, json } of files) {
    for (const [bot, s] of Object.entries(json.summary ?? {})) {
      ((out[json.boss] ||= {})[bot] ||= {})[label] = cell(s, json.runs?.[bot] ?? []);
    }
  }
  return out;
}

const show = (c) => (c ? `${c.wins} | ${c.ttk === null ? `- (${c.left} % left)` : `${c.ttk} s`} | ${c.deaths} | ${c.taken}${c.errors ? ` (!${c.errors} errors)` : ''}` : '- | - | - | -');

/** The markdown table of one boss: a row per bot, label A then label B. */
export function table(boss, rows, a, b, bots = BOTS) {
  const lines = [`**${boss}** | ${a}: wins | ttk | deaths | taken | ${b}: wins | ttk | deaths | taken`, '---|---|---|---|---|---|---|---|---'];
  for (const bot of bots) if (rows?.[bot]) lines.push(`${bot} | ${show(rows[bot][a])} | ${show(rows[bot][b])}`);
  return lines.join('\n');
}

export function readRoots(roots) {
  const files = [];
  for (const root of roots) {
    for (const d of readdirSync(root)) {
      const f = join(root, d, 'boss-numbers.json');
      const m = /^([a-z0-9_]+)-([a-z0-9]+)-/.exec(d);
      if (m && existsSync(f)) files.push({ label: m[2], json: JSON.parse(readFileSync(f, 'utf8')) });
    }
  }
  return files;
}

function main(argv) {
  const one = (k, d) => { const x = argv.find((y) => y.startsWith(`--${k}=`)); return x ? x.slice(k.length + 3) : d; };
  const roots = argv.filter((x) => !x.startsWith('--'));
  if (!roots.length) { console.error('versus: give at least one folder of numbers.mjs outputs'); return 2; }
  const all = collect(readRoots(roots));
  const bots = one('bots', BOTS.join(',')).split(',');
  for (const boss of BOSSES) if (all[boss]) console.log(`${table(boss, all[boss], one('a', 'lane'), one('b', 'uni'), bots)}\n`);
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) process.exit(main(process.argv.slice(2)));
