#!/usr/bin/env node
// wk03 CB-12: the boss fight numbers (King or Servo), promoted from evidence/{king,servo}/boss_numbers.mjs.
// Full fights, seeds x bots, headless, through tools/lib/godot.mjs (resolved Godot, tree-kill timeouts,
// the run ledger). Writes <out>/<bot>-s<seed>.{json,log} and <out>/boss-numbers.json (gtai.boss-numbers/1).
// node tools/bosses/numbers.mjs --boss=king|servo [--seeds=1-10|1,2,3] [--bots=dodge,human,stand] [--jobs=1|2]
//   [--quit=<ticks>] [--full-length] [--out=<dir>] [--game-flag=<flag>]... (each --game-flag is passed to the arena verbatim)
//   [--styles=kite,orbit,turtle,hug,duel] the boss bot's play styles (--bot-style, BossBotStyle); with --styles and
//   no --bots only the styles run. Each bot's `brain` block: dealt, taken, length, far share, longest idle gap,
//   habit peaks, picks by habit (boss-duels night; compare --game-flag=--boss-brain=on with a run without it).
//   --bots=humanduel is the duel style read like a person; every bot's `feel` block (move variety, reaction latency,
//   dead-time histogram; feel.mjs) is printed, and --feel-out=<file> [--label=<text>] writes the small committed
//   summary (evidence/bosses/<label>-<boss>.json, gtai.boss-feel/1).
import { mkdirSync, readFileSync, writeFileSync, existsSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { feel, feelSummary, writeFeel, feelLines } from './feel.mjs';

// humanduel: the duel style read like a person (BossBotRead: some tells unread, the rest late, aim sways).
export const BOTS = { dodge: [], human: ['--bot-human'], humanduel: ['--bot-human', '--bot-style=duel'], stand: ['--bot-stand'], parry: ['--bot-parry'] };
export const STYLES = ['kite', 'orbit', 'turtle', 'hug', 'duel', 'press'];
for (const s of STYLES) BOTS[s] = [`--bot-style=${s}`];
// n39 round 2: the exploit styles read like a person too (late reads, unread tells: BossBotRead).
for (const s of ['hug', 'kite']) BOTS[`human${s}`] = ['--bot-human', `--bot-style=${s}`];
export const QUIT = { king: 18000, servo: 14400 };
const DEFAULT_QUIT = 14400;
export const QUIT_ON_DOWN = '--quit-on-down=120';

export function parseArgs(argv) {
  const one = (k, d) => { const a = argv.find((x) => x.startsWith(`--${k}=`)); return a ? a.slice(k.length + 3) : d; };
  const boss = one('boss', '');
  if (!/^[a-z][a-z0-9_]*$/.test(boss)) throw new Error('--boss=<id> is required (a bosses.json id: king, servo, ...)');
  const seedText = one('seeds', '1-10');
  const seeds = seedText.includes('-') && !seedText.includes(',')
    ? range(...seedText.split('-').map(Number)) : seedText.split(',').map(Number);
  const styles = one('styles', '').split(',').filter(Boolean);
  for (const s of styles) if (!STYLES.includes(s)) throw new Error(`unknown style ${s} (${STYLES.join(', ')})`);
  const bots = [...one('bots', styles.length ? '' : 'dodge,human,stand').split(',').filter(Boolean), ...styles];
  for (const b of bots) if (!(b in BOTS) && !(boss === 'spar' && ['sparpress', 'sparroll'].includes(b))) throw new Error(`unknown bot ${b}`);
  const jobs = Math.min(Math.max(Number(one('jobs', '1')), 1), 2);
  const gameFlags = argv.filter((a) => a.startsWith('--game-flag=')).map((a) => a.slice('--game-flag='.length));
  const out = resolve(one('out', join('build', 'bosses', `${boss}-${Date.now()}`)));
  const feelOut = one('feel-out', '');
  return { boss, seeds, bots, jobs, quit: Number(one('quit', QUIT[boss] ?? DEFAULT_QUIT)), out, gameFlags, feelOut, label: one('label', ''),
    full: argv.includes('--full-length') };
}

const range = (a, b) => Array.from({ length: b - a + 1 }, (_, i) => a + i);

// n38 core: a won run quits 2 s after the boss falls (--quit-on-down, BossQuitBot); --full-length plays on to --quit.
export function arenaArgs({ boss, quit, gameFlags, full = false }, seed, bot, telemetry) {
  // The dev-only Latch scene mounts its own table. Never pass a fictitious --boss id to the arena.
  if (boss === 'spar') return ['res://dev/n38_spar/spar.tscn', '--fixed-fps', '60', '--quit-after', String(quit), '--',
    '--rigs', `--bot=${bot in BOTS ? 'boss' : bot}`, `--seed=${seed}`, `--telemetry=${telemetry}`, ...(BOTS[bot] ?? []), ...gameFlags];
  return ['res://dev/arena/arena.tscn', '--fixed-fps', '60', '--quit-after', String(quit), '--',
    '--rigs', `--boss=${boss}`, '--bot=boss', `--seed=${seed}`, `--telemetry=${telemetry}`,
    ...(full ? [] : [QUIT_ON_DOWN]), ...BOTS[bot], ...gameFlags];
}

/** One run's row from its telemetry object and log text. */
export function runRow(seed, t, log) {
  const bf = t.boss_fight;
  return {
    seed, down_s: bf.defeated_tick >= 0 ? +(bf.defeated_tick / 60).toFixed(1) : null, hp_left: bf.hp_frac,
    phase: bf.phase, taken: bf.dealt, deaths: t.deaths, tries: bf.tries, landed: bf.landed, rolled: bf.rolled,
    hp_min: bf.rivet_hp_min ?? null, repair_delay_s: bf.repair_delay_s ?? null,
    moves: Object.fromEntries(Object.entries(bf.moves || {}).filter(([k]) => k !== 'windups')),
    stance: bf.stance?.breaks === undefined ? null : bf.stance,
    brain: bf.brain?.ticks === undefined ? null : bf.brain,
    phase_ticks: bf.phase_ticks ?? null, adds: [bf.adds_landed ?? 0, bf.adds_tries ?? 0], ticks: t.ticks,
    script_errors: (log.match(/SCRIPT ERROR/g) || []).length,
  };
}

const mean = (xs) => (xs.length ? +(xs.reduce((a, c) => a + c, 0) / xs.length).toFixed(1) : null);

/** --stance: breaks and parries per fight. */
export function duel(rs) {
  const out = {};
  const broke = rs.filter((r) => r.stance);
  if (broke.length) out.stance = { breaks: broke.map((r) => r.stance.breaks), breaks_mean: mean(broke.map((r) => r.stance.breaks)), parries_mean: mean(broke.map((r) => r.stance.parries)) };
  return out;
}

const sumKeys = (rs, pick) => {
  const out = {};
  for (const r of rs) for (const [k, n] of Object.entries(pick(r) || {})) out[k] = +((out[k] || 0) + n).toFixed(2);
  return out;
};

/** The reactive-boss block (BossMeter, flag on or off; BossBrain's own numbers under --boss-brain). */
export function brain(rs) {
  const b = rs.filter((r) => r.brain);
  if (!b.length) return {};
  const total = (k) => b.reduce((a, r) => a + (r.brain[k] || 0), 0);
  const peaks = sumKeys(b, (r) => r.brain.habit_peaks);
  for (const k of Object.keys(peaks)) peaks[k] = +(peaks[k] / b.length).toFixed(2);
  return { brain: {
    on: b.some((r) => r.brain.on), dealt_mean: mean(b.map((r) => +((1 - r.hp_left) * 100).toFixed(1))),
    taken_mean: mean(b.map((r) => r.taken)), length_mean_s: mean(b.map((r) => r.brain.ticks / 60)),
    far_share_mean: +(total('far_share') / b.length).toFixed(3), idle_share_mean: +(total('idle_share') / b.length).toFixed(3),
    idle_longest_mean_s: mean(b.map((r) => r.brain.idle_longest / 60)),
    idle_longest_max_s: +(Math.max(...b.map((r) => r.brain.idle_longest)) / 60).toFixed(1),
    habit_peaks_mean: peaks, picks_by_habit: sumKeys(b, (r) => r.brain.picks_by_habit), chains: total('chains'),
    dashes: total('dashes'), openings_punished: total('openings_punished'), blocked: total('blocked'),
    guard_breaks: total('guard_breaks'), finishers: total('finishers'),
  } };
}

/** One line per bot: what a person comparing flag on and off reads first. */
export function brainLines(summary) {
  return Object.entries(summary).filter(([, v]) => v.brain).map(([b, v]) => {
    const x = v.brain;
    return `${b.padEnd(7)} brain ${x.on ? 'on ' : 'off'} dealt ${x.dealt_mean}% taken ${x.taken_mean} length ${x.length_mean_s}s `
      + `far ${(x.far_share_mean * 100).toFixed(0)}% idle ${(x.idle_share_mean * 100).toFixed(0)}% longest idle ${x.idle_longest_mean_s}s `
      + `(max ${x.idle_longest_max_s}s) picks ${JSON.stringify(x.picks_by_habit)} chains ${x.chains} dashes ${x.dashes}`;
  });
}

const feelBlock = (rs) => { const f = feel(rs); return f ? { feel: f } : {}; };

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
      // n39 round 4: under the stack a death gives the boss his phase back (brain.hp_given_back), so a down with
      // deaths is no free chip; `clean_downs` are the downs with no death.
      n: rs.length, downed: done.length, clean_downs: done.filter((r) => !r.deaths).length,
      given_back_mean: mean(rs.map((r) => +(((r.brain?.hp_given_back ?? 0) * 100).toFixed(1)))), ttk_mean_s: mean(done.map((r) => r.down_s)),
      ttk_range_s: done.length ? [Math.min(...done.map((r) => r.down_s)), Math.max(...done.map((r) => r.down_s))] : null,
      taken_mean: mean(rs.map((r) => r.taken)), deaths: rs.reduce((a, r) => a + r.deaths, 0),
      fights_with_death: rs.filter((r) => r.deaths > 0).length,
      hp_min_mean: mean(rs.filter((r) => r.hp_min !== null).map((r) => r.hp_min)),
      adds_landed_tries: rs.reduce((a, r) => [a[0] + r.adds[0], a[1] + r.adds[1]], [0, 0]),
      script_errors: rs.reduce((a, r) => a + r.script_errors, 0), ...duel(rs), ...brain(rs), ...feelBlock(rs), per_attack: per,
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
    const tel = JSON.parse(readFileSync(f, 'utf8'));
    if (!tel.boss_fight) { missing++; console.log(`${opt.boss} ${b} s${s}: telemetry has no boss_fight (the fight never started): counted missing`); continue; }
    (rows[b] ||= []).push(runRow(s, tel, readFileSync(join(opt.out, `${b}-s${s}.log`), 'utf8')));
  }
  const summary = summarize(rows);
  writeFileSync(join(opt.out, 'boss-numbers.json'), JSON.stringify({ schema: 'gtai.boss-numbers/1', boss: opt.boss,
    game_flags: opt.gameFlags, contended: true, quit_after: opt.quit, missing, summary, runs: rows }, null, 2) + '\n');
  console.log(JSON.stringify(summary, null, 1));
  for (const line of brainLines(summary)) console.log(line);
  for (const line of feelLines(summary)) console.log(line);
  if (opt.feelOut) {
    const f = writeFeel(opt.feelOut, feelSummary({ ...opt, summary }));
    console.log(`feel summary: ${f}`);
  }
  process.exit(missing ? 1 : 0);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) await main();
