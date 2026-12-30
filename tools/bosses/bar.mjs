#!/usr/bin/env node
// How often does the boss bar lie over the boss? Counted in pixels of the drawn fight (project/dev/bar_clear).
//   node tools/bosses/bar.mjs shoot <boss>... [--seeds=1,2] [--seconds=60] [--out=build/bar/off] [--stills=<ticks>] [--timeout=<s>] [-- <game flags>]
//   node tools/bosses/bar.mjs table <folder>... [--band=<top>:<bottom>]
//        --band: what another band of the bar's width would cover, in screen px from the top (negative: from the foot)
// Needs a window; one engine after the other. Exit: 0 done, 1 a run failed, 2 usage.
import { mkdirSync, readFileSync, readdirSync, rmSync, existsSync, writeFileSync } from 'node:fs';
import { basename, join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';

const USAGE = 'usage: node tools/bosses/bar.mjs shoot <boss>... [--seeds=1,2] [--seconds=60] [--out=<dir>] [--stills=<ticks>] [-- <flags>] | table <dir>... [--band=<top>:<bottom>]';
const FIGHT = ['--rigs', '--bot=boss', '--boss-brain=on', '--duel-kit=on', '--stance=on'];
/** More of him than this under the bar, and he counts as covered. */
export const SHARE = 0.1;

export function parseArgv(argv) {
  const cut = argv.indexOf('--');
  const o = { seeds: '1,2', seconds: '60', out: 'build/bar/off', stills: '', timeout: '240', band: '', game: cut < 0 ? [] : argv.slice(cut + 1) };
  const names = [];
  for (const a of cut < 0 ? argv : argv.slice(0, cut)) {
    const m = /^--(seeds|seconds|out|stills|timeout|band)=(.+)$/.exec(a);
    if (m) o[m[1]] = m[2];
    else if (a.startsWith('-')) return { error: `bar: bad argument ${a}` };
    else names.push(a);
  }
  return ['shoot', 'table'].includes(names[0]) && names.length > 1 ? { verb: names[0], names: names.slice(1), o } : { error: USAGE };
}

const sum = (list) => list.reduce((a, b) => a + b, 0);

/** The pixels of one body in a band from `top` to `bottom` screen px (negative counts from the foot). */
export function inBand(rows, [top, bottom], step) {
  const high = rows.length * step;
  const at = (px) => Math.round((px < 0 || Object.is(px, -0) ? high + px : px) / step);
  return sum(rows.slice(at(top), at(bottom)));
}

/** Ticks in which a body is covered by more than SHARE of what is drawn of it. */
export function count(doc, band = null) {
  const under = (r, who) => (band ? inBand(r[`${who}_rows`], band, doc.step) : r[`${who}_under`]);
  const covered = (r, who) => r[who] > 0 && under(r, who) / r[who] > SHARE;
  const ticks = (f) => doc.rows.filter(f).length * doc.every;
  return {
    ticks: ticks(() => true), windup: ticks((r) => r.windup),
    boss: ticks((r) => covered(r, 'boss')), bossWindup: ticks((r) => r.windup && covered(r, 'boss')),
    rivet: ticks((r) => covered(r, 'rivet')),
  };
}

async function shoot(bosses, o) {
  const out = resolve(o.out);
  mkdirSync(out, { recursive: true });
  let bad = 0;
  for (const boss of bosses) for (const seed of o.seeds.split(',')) {
    const file = join(out, `${boss}_s${seed}.json`);
    if (existsSync(file)) rmSync(file);
    const args = ['--position', '0,1440', '--resolution', '1280x800', '--fixed-fps', '60', '--disable-vsync', '--audio-driver', 'Dummy',
      'res://dev/bar_clear/bar_meter.tscn', '--', ...FIGHT, `--boss=${boss}`, `--seed=${seed}`, ...o.game];
    const env = { ...process.env, GTAI_BAR_OUT: file.replaceAll('\\', '/'), GTAI_BAR_TICKS: String(Number(o.seconds) * 60), GTAI_BAR_STILLS: o.stills };
    const res = await runGodot(args, { headless: false, timeoutMs: Number(o.timeout) * 1000, name: 'boss-bar', env, stopOn: SCRIPT_ERROR });
    writeFileSync(file.replace('.json', '.log'), res.out);
    const ok = existsSync(file) && !SCRIPT_ERROR.test(res.out);
    console.log(`${boss} seed ${seed}: ${ok ? JSON.stringify(count(JSON.parse(readFileSync(file, 'utf8')))) : 'FAILED'} (${describe(res)})`);
    bad += ok ? 0 : 1;
  }
  return bad ? 1 : 0;
}

function table(dirs, o) {
  const band = o.band ? o.band.split(':').map(Number) : null;
  console.log('| folder | fight | ticks | wind-up | boss covered | in a wind-up | Rivet covered |\n|---|---|---|---|---|---|---|');
  for (const dir of dirs) {
    const all = [];
    for (const f of readdirSync(dir).filter((x) => x.endsWith('.json'))) {
      const c = count(JSON.parse(readFileSync(join(dir, f), 'utf8')), band);
      all.push(c);
      console.log(`| ${basename(dir)} | ${f.replace('.json', '')} | ${c.ticks} | ${c.windup} | ${c.boss} | ${c.bossWindup} | ${c.rivet} |`);
    }
    const t = (k) => sum(all.map((c) => c[k]));
    console.log(`| ${basename(dir)} | all | ${t('ticks')} | ${t('windup')} | ${t('boss')} | ${t('bossWindup')} | ${t('rivet')} |`);
  }
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { verb, names, o, error } = parseArgv(process.argv.slice(2));
  if (error) { console.error(error); process.exit(2); }
  process.exit(verb === 'shoot' ? await shoot(names, o) : table(names, o));
}
