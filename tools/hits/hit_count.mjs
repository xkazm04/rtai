#!/usr/bin/env node
// n45 hit-felt: every hit that costs Rivet hp beside what answered it (dev/hit_felt/hit_count.tscn).
//   node tools/hits/hit_count.mjs --out=<dir> [--only=<ids>] [--tag=<name>] [--seconds=40] [--shots] [-- <more game flags>]
// Needs a window (the impact layer mounts in a draw). One case after the other, one engine at a time.
import { mkdirSync, readFileSync } from 'node:fs';
import { resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';

const WRAPPER = 'res://dev/hit_felt/hit_count.tscn';
const BOSS = ['--boss-brain=on', '--duel-kit=on', '--stance=on', '--bot=boss'];
export const CASES = {
  street: { scene: 'res://dev/gauntlet/gauntlet.tscn', flags: ['--bot=average', '--seed=7'] },
  survival: { scene: 'res://dev/survival/survival.tscn', flags: ['--bot=average', '--seed=7', '--pick-view'] },
  kronk: { scene: 'res://dev/arena/arena.tscn', flags: ['--boss=kronk', '--seed=7', ...BOSS] },
  krump: { scene: 'res://dev/arena/arena.tscn', flags: ['--boss=krump', '--seed=7', ...BOSS] },
  roam: { scene: 'res://dev/n40_roam/roam_probe.tscn', flags: ['--roam-take=chase'] },
};
export const ANSWERS = ['tone', 'kick', 'shake', 'sparks', 'flinch', 'oil', 'pad'];

/** One line a weapon: hits, the hp share of the biggest, and how many hits each answer met. */
export function table(run, name) {
  const by = new Map();
  for (const h of run.hits) {
    const r = by.get(h.w) ?? { n: 0, share: 0, got: Object.fromEntries(ANSWERS.map((a) => [a, 0])) };
    r.n++;
    r.share = Math.max(r.share, h.share);
    for (const a of ANSWERS) r.got[a] += h.got[a] ? 1 : 0;
    by.set(h.w, r);
  }
  const out = [`## ${name}: ${run.ticks} ticks, ${run.hits.length} hits, shakes ${run.shakes} (worst second ${run.shakes_worst_second}), camera over 1 px ${run.push_ticks_over_1px} ticks, over 4 px ${run.push_ticks_over_4px}, overlays ${run.mounted.overlays}, hash ${run.hash}`,
    '', `| hit by | n | most hp | ${ANSWERS.join(' | ')} |`, `|---|---|---|${ANSWERS.map(() => '---|').join('')}`];
  for (const [w, r] of by) out.push(`| ${w} | ${r.n} | ${(r.share * 100).toFixed(1)} % | ${ANSWERS.map((a) => r.got[a]).join(' | ')} |`);
  return out.join('\n');
}

async function main(argv) {
  const dash = argv.indexOf('--');
  const own = dash < 0 ? argv : argv.slice(0, dash);
  const game = dash < 0 ? [] : argv.slice(dash + 1);
  const o = Object.fromEntries(own.map((a) => /^--([a-z]+)(?:=(.+))?$/.exec(a)?.slice(1)).filter(Boolean));
  if (!o.out) { console.error('hit_count: --out=<dir> is required'); return 2; }
  const seconds = Number(o.seconds ?? 40);
  for (const id of (o.only ?? Object.keys(CASES).join(',')).split(',')) {
    const c = CASES[id];
    if (!c) { console.error(`hit_count: no case ${id}`); return 2; }
    const stem = resolve(o.out, `${id}${o.tag ? '-' + o.tag : ''}`);
    mkdirSync('shots' in o ? stem : o.out, { recursive: true });
    const r = await runGodot(['--position', '0,1440', '--resolution', '1280x720', '--fixed-fps', '60', '--disable-vsync', '--audio-driver', 'Dummy', WRAPPER, '--', ...c.flags, ...game], {
      headless: false, name: 'hit_count ' + id, stopOn: SCRIPT_ERROR, timeoutMs: 230000,
      env: { ...process.env, GTAI_HIT_SCENE: c.scene, GTAI_HIT_OUT: `${stem}.json`.replaceAll('\\', '/'), GTAI_HIT_FRAMES: String(seconds * 60), GTAI_HIT_SHOTS: 'shots' in o ? stem.replaceAll('\\', '/') : '' },
    });
    if (SCRIPT_ERROR.test(r.out) || r.timedOut || !/hit_count: \d+ frames/.test(r.out)) {
      const lines = r.out.split('\n');
      const first = lines.findIndex((l) => SCRIPT_ERROR.test(l));
      console.error((first < 0 ? lines.slice(-20) : lines.slice(first, first + 8)).join('\n'));
      return 1;
    }
    console.log(table(JSON.parse(readFileSync(`${stem}.json`, 'utf8')), `${id}${o.tag ? ' ' + o.tag : ''}`) + '\n');
  }
  return 0;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) process.exitCode = await main(process.argv.slice(2));
