#!/usr/bin/env node
// n38 core: the cross-boss regression table. Reads the committed feel summaries
// (evidence/bosses/<label>-<boss>.json, gtai.boss-feel/1, written by numbers.mjs --feel-out) of one or more
// labels and prints one markdown table per bot: boss x label -> downed, ttk, taken, deaths, picks/min,
// entropy, react ticks, dead time >= 2 s share, idle in reach, lost target, longest lock.
//   node tools/bosses/regress.mjs --labels=n38-base,n38-core-0330 [--bosses=king,servo,torque,kronk,krump]
//     [--bots=humanduel,hug,kite] [--dir=evidence/bosses]
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

export const BOSSES = ['king', 'servo', 'torque', 'kronk', 'krump'];
export const BOTS = ['humanduel', 'hug', 'kite'];

const num = (v, d = 1) => (v === null || v === undefined || Number.isNaN(v) ? '-' : (+v).toFixed(d));
const pct = (v) => (v === null || v === undefined ? '-' : `${Math.round(v * 100)}%`);

/** One table row's cells from a bot block of a feel summary (null = no runs). */
export function cells(b) {
  if (!b) return Array(12).fill('-');
  const f = b.feel ?? {};
  return [
    `${b.downed}/${b.n}`, num(b.ttk_mean_s), num(b.taken_mean, 0), String(b.deaths ?? '-'),
    num(f.picks_per_min), num(f.entropy_bits, 2), num(f.react_mean_ticks), pct(f.dead_ge_2s_share),
    pct(f.idle_in_reach), f.lost_target === null || f.lost_target === undefined ? '-'
      : `${pct(f.lost_target)} of ${f.free_out_ticks ?? '?'}t`, num(f.longest_lock_s, 2), why(f.idle_why),
  ];
}

/** The idle-in-reach causes as shares: gap / cooldown / held / free (n38 core, BossGaps.idle_why). */
export function why(w) {
  if (!w) return '-';
  const n = Object.values(w).reduce((a, c) => a + c, 0);
  if (!n) return '0t';
  return ['gap', 'cooldown', 'held', 'free'].map((k) => `${Math.round(((w[k] ?? 0) / n) * 100)}`).join('/');
}

export const HEAD = ['boss', 'label', 'downed', 'ttk s', 'taken', 'deaths', 'picks/min', 'entropy', 'react t',
  'dead>=2s', 'idle in reach', 'lost (of free out-of-reach ticks)', 'lock s',
  'idle why % gap/cd/held/free'];

/** The markdown table of one bot over bosses x labels; `read(label, boss)` gives a summary or null. */
export function table(bot, bosses, labels, read) {
  const lines = [`| ${HEAD.join(' | ')} |`, `|${HEAD.map(() => '---').join('|')}|`];
  for (const boss of bosses) {
    for (const label of labels) {
      const s = read(label, boss);
      if (s?.bots?.[bot]?.script_errors) console.error(`regress: ${label}-${boss} ${bot} has script errors`);
      lines.push(`| ${boss} | ${label} | ${cells(s?.bots?.[bot]).join(' | ')} |`);
    }
  }
  return lines.join('\n');
}

function main(argv) {
  const one = (k, d) => { const a = argv.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const labels = one('labels', '').split(',').filter(Boolean);
  if (!labels.length) { console.error('usage: node tools/bosses/regress.mjs --labels=a,b [--bosses=..] [--bots=..]'); return 2; }
  const bosses = one('bosses', BOSSES.join(',')).split(',');
  const bots = one('bots', BOTS.join(',')).split(',');
  const dir = one('dir', join('evidence', 'bosses'));
  const read = (label, boss) => {
    const file = join(dir, `${label}-${boss}.json`);
    return existsSync(file) ? JSON.parse(readFileSync(file, 'utf8')) : null;
  };
  for (const bot of bots) console.log(`\n### ${bot}\n\n${table(bot, bosses, labels, read)}`);
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) process.exit(main(process.argv.slice(2)));
