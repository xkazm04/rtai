#!/usr/bin/env node
// n39 unify: two flag sets side by side, per boss and bot, from numbers.mjs output folders.
// Reads every <dir>/<boss>-<label>-<bots>/boss-numbers.json under the roots given (a folder name is
// <boss>-<label>-<anything>, as the night's queue writes them) and prints one markdown table per boss:
// wins, mean time to down, Rivet's deaths (summed) and the hp he took (mean per fight), for label A and label B;
// the same boss, bot and label in several folders is pooled.
//   node tools/bosses/versus.mjs --a=lane --b=uni [--c=n39] [--bots=duel,humanduel,press,hug,kite] <dir>...
// --c adds a third label (round 2: the umbrella --n39=on beside lane-best and the stack alone). Each cell also
// carries `life`: the share of the boss's hp one Rivet life removed, counting what a death gave back.
// What a win means (round 4, the owner's verdict): under the stack a death gives the boss back the hp his phase
// began at (BossPhaseBack, telemetry brain.hp_given_back), so a win with deaths is no longer a free chip: the
// last life took the phase it died in from its start. Without the stack (lane-best) he keeps his damage, so
// there a win with deaths is still the chip a player would not count. `clean` counts the wins with no death and
// shows beside the wins whenever a won fight had one; `back` is the mean boss hp (%) given back per fight.
// A fight not won inside the run's --quit counts as not won; its row shows the boss hp left instead.
import { existsSync, readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

export const BOSSES = ['king', 'servo', 'torque', 'kronk', 'krump'];
export const BOTS = ['duel', 'humanduel', 'press', 'hug', 'kite'];

const mean = (xs) => (xs.length ? +(xs.reduce((a, c) => a + c, 0) / xs.length).toFixed(1) : null);

/** One cell from a bot's runs (numbers.mjs runRow rows, any number of folders): what the report's table shows. */
export function cell(runs) {
  const won = runs.filter((r) => r.down_s !== null && r.down_s !== undefined);
  const back = (r) => r.brain?.hp_given_back ?? 0;
  return { wins: `${won.length}/${runs.length}`, clean: won.filter((r) => !r.deaths).length, ttk: mean(won.map((r) => r.down_s)),
    deaths: runs.reduce((a, r) => a + (r.deaths ?? 0), 0), taken: mean(runs.map((r) => r.taken ?? 0)),
    life: mean(runs.map((r) => ((1 - (r.hp_left ?? 0) + back(r)) * 100) / ((r.deaths ?? 0) + 1))), left: Math.round((mean(runs.map((r) => (r.hp_left ?? 0) * 100)) ?? 0)),
    back: mean(runs.map((r) => back(r) * 100)), errors: runs.reduce((a, r) => a + (r.script_errors ?? 0), 0) };
}

/** The wins, with the clean ones named when a won fight had a death. */
const wins = (c) => (c.clean !== undefined && c.clean < Number(c.wins.split('/')[0]) ? `${c.wins} (${c.clean} clean)` : c.wins);

/** { boss: { bot: { label: cell } } } from parsed boss-numbers.json files, each with its folder's label; the same
 * boss, bot and label in two folders (seeds 1-2 here, seed 3 there) is one cell over all their runs. */
export function collect(files) {
  const runs = {};
  for (const { label, json } of files) {
    for (const [bot, rs] of Object.entries(json.runs ?? {})) (((runs[json.boss] ||= {})[bot] ||= {})[label] ||= []).push(...rs);
  }
  const out = {};
  for (const [boss, bots] of Object.entries(runs)) {
    for (const [bot, labels] of Object.entries(bots)) {
      for (const [label, rs] of Object.entries(labels)) ((out[boss] ||= {})[bot] ||= {})[label] = cell(rs);
    }
  }
  return out;
}

const show = (c) => (c ? `${wins(c)} | ${c.ttk === null ? `- (${c.left} % left)` : `${c.ttk} s`} | ${c.deaths} | ${c.taken}${c.errors ? ` (!${c.errors} errors)` : ''}` : '- | - | - | -');

/** The markdown table of one boss: a row per bot, label A then label B (then C when given). */
export function table(boss, rows, a, b, bots = BOTS, c = '') {
  const labels = c ? [a, b, c] : [a, b];
  const lines = [`**${boss}** | ${labels.map((l) => `${l}: wins | ttk | deaths | taken`).join(' | ')}`, Array(1 + 4 * labels.length).fill('---').join('|')];
  for (const bot of bots) if (rows?.[bot]) lines.push(`${bot} | ${labels.map((l) => show(rows[bot][l])).join(' | ')}`);
  return lines.join('\n');
}

/** One line per bot: the boss hp (%) a single Rivet life removed, per label. */
export function lives(boss, rows, labels, bots = BOTS) {
  const lines = [`**${boss}**, boss hp % per Rivet life | ${labels.join(' | ')}`, Array(1 + labels.length).fill('---').join('|')];
  for (const bot of bots) if (rows?.[bot]) lines.push(`${bot} | ${labels.map((l) => rows[bot][l]?.life ?? '-').join(' | ')}`);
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
  const [a, b, c] = [one('a', 'lane'), one('b', 'uni'), one('c', '')];
  for (const boss of BOSSES) if (all[boss]) console.log(`${table(boss, all[boss], a, b, bots, c)}\n`);
  if (argv.includes('--lives')) for (const boss of BOSSES) if (all[boss]) console.log(`${lives(boss, all[boss], c ? [a, b, c] : [a, b], bots)}\n`);
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) process.exit(main(process.argv.slice(2)));
