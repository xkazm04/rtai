#!/usr/bin/env node
// wk03 CB-12: the boss fight numbers (King or Servo), promoted from evidence/{king,servo}/boss_numbers.mjs.
// Full fights, seeds x bots, headless, through tools/lib/godot.mjs (resolved Godot, tree-kill timeouts,
// the run ledger). Writes <out>/<bot>-s<seed>.{json,log} and <out>/boss-numbers.json (gtai.boss-numbers/1).
// node tools/bosses/numbers.mjs --boss=king|servo [--seeds=1-10|1,2,3] [--bots=dodge,human,stand] [--jobs=1|2]
//   [--quit=<ticks>] [--out=<dir>] [--game-flag=<flag>]... (each --game-flag is passed to the arena verbatim)
import { mkdirSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

export const BOTS = { dodge: [], human: ['--bot-human'], stand: ['--bot-stand'], parry: ['--bot-parry'] };
export const QUIT = { king: 18000, servo: 14400 };

export function parseArgs(argv) {
  const one = (k, d) => { const a = argv.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const boss = one('boss', '');
  if (!(boss in QUIT)) throw new Error('--boss=king|servo is required');
  const seedText = one('seeds', '1-10');
  const seeds = seedText.includes('-') && !seedText.includes(',')
    ? range(...seedText.split('-').map(Number)) : seedText.split(',').map(Number);
  const bots = one('bots', 'dodge,human,stand').split(',');
  for (const b of bots) if (!(b in BOTS)) throw new Error(`unknown bot ${b}`);
  const jobs = Math.min(Math.max(Number(one('jobs', '1')), 1), 2);
  const gameFlags = argv.filter((a) => a.startsWith('--game-flag=')).map((a) => a.slice('--game-flag='.length));
  const out = resolve(one('out', join('build', 'bosses', `${boss}-${Date.now()}`)));
  return { boss, seeds, bots, jobs, quit: Number(one('quit', QUIT[boss])), out, gameFlags };
}

const range = (a, b) => Array.from({ length: b - a + 1 }, (_, i) => a + i);

export function arenaArgs({ boss, quit, gameFlags }, seed, bot, telemetry) {
  return ['res://dev/arena/arena.tscn', '--fixed-fps', '60', '--quit-after', String(quit), '--',
    '--rigs', `--boss=${boss}`, '--bot=boss', `--seed=${seed}`, `--telemetry=${telemetry}`, ...BOTS[bot], ...gameFlags];
}

/** One run's row from its telemetry object and log text. */
export function runRow(seed, t, log) {
  const bf = t.boss_fight;
  return {
    seed, down_s: bf.defeated_tick >= 0 ? +(bf.defeated_tick / 60).toFixed(1) : null, hp_left: bf.hp_frac,
    phase: bf.phase, taken: bf.dealt, deaths: t.deaths, tries: bf.tries, landed: bf.landed, rolled: bf.rolled,
    hp_min: bf.rivet_hp_min ?? null, repair_delay_s: bf.repair_delay_s ?? null,
    moves: Object.fromEntries(Object.entries(bf.moves || {}).filter(([k]) => k !== 'windups')),
    pools: bf.pools?.made === undefined ? null : bf.pools, stance: bf.stance?.breaks === undefined ? null : bf.stance,
    phase_ticks: bf.phase_ticks ?? null, adds: [bf.adds_landed ?? 0, bf.adds_tries ?? 0], ticks: t.ticks,
    script_errors: (log.match(/SCRIPT ERROR/g) || []).length,
  };
}

const mean = (xs) => (xs.length ? +(xs.reduce((a, c) => a + c, 0) / xs.length).toFixed(1) : null);

/** --boss-pools / --stance: the pools' share of all damage, the floor covered at most, breaks per fight. */
export function duel(rs) {
  const out = {};
  const pooled = rs.filter((r) => r.pools);
  const broke = rs.filter((r) => r.stance);
  const sum = (xs) => xs.reduce((a, c) => a + c, 0);
  if (pooled.length) {
    const hurt = sum(pooled.map((r) => r.pools.hurt));
    out.pools = { hurt_mean: mean(pooled.map((r) => r.pools.hurt)), hurt_share: +(hurt / Math.max(hurt + sum(pooled.map((r) => r.taken)), 1)).toFixed(2),
      covered_max: +Math.max(...pooled.map((r) => r.pools.covered_max)).toFixed(3), made_mean: mean(pooled.map((r) => r.pools.made)), shorts_mean: mean(pooled.map((r) => r.pools.shorts)) };
  }
  if (broke.length) out.stance = { breaks: broke.map((r) => r.stance.breaks), breaks_mean: mean(broke.map((r) => r.stance.breaks)), parries_mean: mean(broke.map((r) => r.stance.parries)) };
  return out;
}

/** Per-bot summary: downed, TTK, deaths, fights with a death, per-attack hit rates, SCRIPT ERRORs. */
export function summarize(rows) {
  const sum = {};
  for (const [b, rs] of Object.entries(rows)) {
    const done = rs.filter((r) => r.down_s !== null);
    const per = {};
    for (const r of rs) for (const [k, n] of Object.entries(r.tries || {})) {
      per[k] ||= { tries: 0, landed: 0, rolled: 0 };
      per[k].tries += n; per[k].landed += r.landed?.[k] || 0; per[k].rolled += r.rolled?.[k] || 0;
    }
    // A late hit (a drop after its attack's window: Servo's drones) lands under the boss's own id,
    // which has no tries (boss_hook.gd): keep it as its own row instead of dropping it.
    for (const r of rs) for (const [k, n] of Object.entries(r.landed || {})) {
      if (r.tries?.[k] !== undefined) continue;
      per[k] ||= { tries: 0, landed: 0, rolled: 0, late: true };
      per[k].landed += n;
    }
    for (const v of Object.values(per)) v.hit_rate = v.late ? null : +(v.landed / Math.max(v.tries, 1)).toFixed(2);
    sum[b] = {
      n: rs.length, downed: done.length, ttk_mean_s: mean(done.map((r) => r.down_s)),
      ttk_range_s: done.length ? [Math.min(...done.map((r) => r.down_s)), Math.max(...done.map((r) => r.down_s))] : null,
      taken_mean: mean(rs.map((r) => r.taken)), deaths: rs.reduce((a, r) => a + r.deaths, 0),
      fights_with_death: rs.filter((r) => r.deaths > 0).length,
      hp_min_mean: mean(rs.filter((r) => r.hp_min !== null).map((r) => r.hp_min)),
      adds_landed_tries: rs.reduce((a, r) => [a[0] + r.adds[0], a[1] + r.adds[1]], [0, 0]),
      script_errors: rs.reduce((a, r) => a + r.script_errors, 0), ...duel(rs), per_attack: per,
    };
  }
  return sum;
}

async function main() {
  const { runGodot } = await import('../lib/godot.mjs');
  const opt = parseArgs(process.argv.slice(2));
  mkdirSync(opt.out, { recursive: true });
  const jobs = [];
  for (const s of opt.seeds) for (const b of opt.bots) jobs.push({ s, b });
  const queue = [...jobs];
  const worker = async () => {
    while (queue.length) {
      const { s, b } = queue.shift();
      const tel = join(opt.out, `${b}-s${s}.json`).replaceAll('\\', '/');
      const r = await runGodot(arenaArgs(opt, s, b, tel), { name: `boss-${opt.boss}`, timeoutMs: 15 * 60 * 1000 });
      writeFileSync(join(opt.out, `${b}-s${s}.log`), r.out ?? '');
      console.log(`${opt.boss} ${b} s${s}: exit ${r.status}${r.timedOut ? ' TIMED OUT' : ''}`);
    }
  };
  await Promise.all(Array.from({ length: opt.jobs }, worker));
  const rows = {};
  let missing = 0;
  for (const { s, b } of jobs) {
    const f = join(opt.out, `${b}-s${s}.json`);
    if (!existsSync(f)) { missing++; continue; }
    (rows[b] ||= []).push(runRow(s, JSON.parse(readFileSync(f, 'utf8')), readFileSync(join(opt.out, `${b}-s${s}.log`), 'utf8')));
  }
  const summary = summarize(rows);
  writeFileSync(join(opt.out, 'boss-numbers.json'), JSON.stringify({ schema: 'gtai.boss-numbers/1', boss: opt.boss,
    game_flags: opt.gameFlags, contended: true, quit_after: opt.quit, missing, summary, runs: rows }, null, 2) + '\n');
  console.log(JSON.stringify(summary, null, 1));
  process.exit(missing ? 1 : 0);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) await main();
