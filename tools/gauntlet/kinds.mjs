#!/usr/bin/env node
// n33 foes: what each enemy kind does. Runs res://dev/foes_n33/kind_probe once per profile x seed
// through tools/dev/run.mjs, one Godot at a time under the lane lock build/n33/godot.lock, then pools
// the gtai.foes-kinds/1 files into kinds.json + kinds.md (kinds_agg.mjs).
//   node tools/gauntlet/kinds.mjs --out=<dir> [--profiles=average] [--seeds=20] [--seed0=1] [--waves=10]
//     [--rev=<commit>] [--tracks-seeds=1-3] [--game-flag=--foe-fire=hot[,..]] [--from=<dir>] [--check] [--parity]
// --rev runs in a temp detached worktree at that commit with the probe files copied in (removed after).
// --tracks-seeds (a-b or a,b,c) also writes runs/<profile>-<seed>.tracks.json (gtai.foes-tracks/1).
// --parity also runs plain `gauntlet` with the same args and compares the two run results.
// A run that fails (exit != 0 or no kinds file) is re-run once; both attempts land in meta.
import { spawnSync } from 'node:child_process';
import { cpSync, existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, join, resolve } from 'node:path';
import { parseArgs } from 'node:util';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { copyRuntime, MARKER, removeWorktree } from '../mutate/worktree.mjs';
import { seedImportCache } from './prepare_worktree.mjs';
import { entryArgs } from './commands.mjs';
import { resultDiff, withLaneLock } from './waiting.mjs';
import { aggregate, markdown, SCHEMA } from './kinds_agg.mjs';

const PROBE_DIR = 'project/dev/foes_n33';
const PROBE_RES = ['res://dev/foes_n33/kind_probe.gd', 'res://dev/foes_n33/kind_tally.gd', 'res://dev/foes_n33/kind_probe.tscn'];
const LOCK = join(ROOT, 'build', 'n33', 'godot.lock');
const TAG = 'foes-b1';

export function seedList(text) {
  if (!text) return [];
  return text.split(',').flatMap((part) => {
    const m = /^(\d+)(?:-(\d+))?$/.exec(part);
    if (!m) throw new Error('--tracks-seeds takes a-b or a,b,c');
    const lo = Number(m[1]); const hi = Number(m[2] ?? m[1]);
    return Array.from({ length: hi - lo + 1 }, (_, i) => lo + i);
  });
}

export function parse(argv) {
  const { values: v } = parseArgs({ args: argv, options: Object.fromEntries(
    ['profiles', 'seeds', 'seed0', 'waves', 'out', 'rev', 'from', 'tracks-seeds', 'game-flag'].map((k) => [k, { type: 'string' }])
      .concat([['parity', { type: 'boolean' }], ['check', { type: 'boolean' }]])) });
  const int = (name, x, min) => {
    if (!/^\d+$/.test(x) || Number(x) < min) throw new Error(`--${name} must be an integer >= ${min}`);
    return Number(x);
  };
  const profiles = (v.profiles ?? 'average').split(',');
  for (const p of profiles) if (!['novice', 'average', 'expert'].includes(p)) throw new Error('unknown profile ' + p);
  if (!v.out && !v.check && !v.from) throw new Error('--out=<dir> is required');
  return { profiles, seeds: int('seeds', v.seeds ?? '20', 1), seed0: int('seed0', v.seed0 ?? '1', 0),
    waves: int('waves', v.waves ?? '10', 1), out: v.out ? resolve(v.out) : null, rev: v.rev ?? null,
    from: v.from ? resolve(v.from) : null, parity: v.parity ?? false, check: v.check ?? false,
    tracks: seedList(v['tracks-seeds']), gameFlags: v['game-flag'] ? v['game-flag'].split(',') : [] };
}

/** One job per profile x seed: the probe argv, its files, and the plain-gauntlet parity argv. */
export function* plan(a) {
  for (const profile of a.profiles)
    for (let seed = a.seed0; seed < a.seed0 + a.seeds; seed++) {
      const base = join(a.out, 'runs', `${profile}-${seed}`);
      const args = entryArgs({ runner: 'gauntlet', profile, seed, pick: 'greedy', controls: 'wheel', waves: a.waves }, base + '.result.json');
      const tracks = a.tracks.includes(seed) ? ['--tracks-out=' + base + '.tracks.json'] : [];
      yield { profile, seed, file: base + '.json', result: base + '.result.json', plainFile: base + '.plain.json',
        argv: ['kind_probe', ...args.slice(1), '--kinds-out=' + base + '.json', ...tracks, ...a.gameFlags],
        plain: ['gauntlet', ...args.slice(1, -1), '--result=' + base + '.plain.json', ...a.gameFlags] };
    }
}

function devRun(tree, argv) {
  return withLaneLock(TAG, () => {
    const t0 = Date.now();
    const r = spawnSync(process.execPath, [join(tree, 'tools/dev/run.mjs'), '--timeout=1500', ...argv],
      { cwd: tree, encoding: 'utf8', windowsHide: true, maxBuffer: 64 << 20 });
    const waited = /mem-budget: waiting/.test(r.stdout + r.stderr) ? ' (mem-budget waited)' : '';
    return { status: r.status, seconds: Math.round((Date.now() - t0) / 1000), last: r.stdout.trim().split('\n').at(-1) + waited };
  }, { lock: LOCK });
}

/** A temp detached worktree at `rev` with the kind probe files copied in; `action(tree, sha)`; removed after. */
export function inRevTree(rev, action, root = ROOT) {
  const sha = spawnSync('git', ['-C', root, 'rev-parse', '--verify', rev + '^{commit}'], { encoding: 'utf8' }).stdout.trim();
  if (!sha) throw new Error('unknown --rev ' + rev);
  const tree = join(tmpdir(), `gtai-foes-kinds-${sha.slice(0, 9)}-${process.pid}`);
  const git = (...g) => { const r = spawnSync('git', ['-C', root, ...g], { encoding: 'utf8' }); if (r.status) throw new Error(r.stderr); };
  git('worktree', 'add', '--detach', '--quiet', tree, sha);
  try {
    writeFileSync(join(tree, MARKER), JSON.stringify({ root: resolve(root) }), { flag: 'wx' });
    copyRuntime(root, tree);
    seedImportCache(root, tree);
    mkdirSync(join(tree, PROBE_DIR), { recursive: true });
    cpSync(join(root, PROBE_DIR), join(tree, PROBE_DIR), { recursive: true,
      filter: (src) => src === join(root, PROBE_DIR) || basename(src).startsWith('kind_') });
    return action(tree, sha);
  } finally {
    removeWorktree({ root, path: tree });
  }
}

function attempt(tree, job, log) {
  const r = devRun(tree, job.argv);
  const ok = r.status === 0 && existsSync(job.file);
  log(`${job.profile} seed ${job.seed}: exit ${r.status}, ${r.seconds} s; ${r.last}`);
  return { ...r, ok };
}

function runAll(a, tree, log) {
  const times = [];
  for (const job of plan(a)) {
    let r = attempt(tree, job, log);
    const row = { profile: job.profile, seed: job.seed, seconds: r.seconds, status: r.status };
    if (!r.ok) {
      log(`${job.profile} seed ${job.seed}: failed, re-running once`);
      r = attempt(tree, job, log);
      Object.assign(row, { rerun: true, rerun_status: r.status, rerun_seconds: r.seconds });
    }
    times.push(row);
    if (!a.parity) continue;
    const p = devRun(tree, job.plain);
    const diff = existsSync(job.plainFile) && existsSync(job.result)
      ? resultDiff(JSON.parse(readFileSync(job.result, 'utf8')), JSON.parse(readFileSync(job.plainFile, 'utf8'))) : 'missing result';
    row.parity = diff || 'identical';
    log(`parity ${job.profile} seed ${job.seed}: plain exit ${p.status}; ${diff || 'run results identical'}`);
  }
  return times;
}

function readRuns(dir) {
  return readdirSync(dir).filter((n) => /^[a-z]+-\d+\.json$/.test(n)).sort()
    .map((n) => JSON.parse(readFileSync(join(dir, n), 'utf8'))).filter((d) => d.schema === SCHEMA);
}

export function method(meta) {
  return [`Method: \`node tools/gauntlet/kinds.mjs ${meta.argv.join(' ')}\` at rev \`${meta.rev}\`, ` +
    `${meta.started} to ${meta.ended}; gauntlet --bot=<profile> --pick=greedy --controls=wheel --waves=${meta.waves}.`,
  'Each living squad member gets ONE class per tick, priority flee > tell > fire > cover > flank > close > back > hold ' +
    '(project/dev/foes_n33/kind_class.gd). From sim state: flee (SquadMind.motion or EnemyAgent.state PANIC), tell ' +
    '(EnemyAgent.state WINDUP, Fighter.swing_left/tell_left windups, FoeTurret.phase TELL), fire (EnemyAgent.shot_tick this ' +
    'tick, a new melee FIRE state, Fighter.burst_left inside a burst, FoeTurret SWEEP, FoeShield lunge), cover (motion COVER ' +
    'and within 0.75 m of its goal spot), flank (motion FLANK, while moving). From motion: moving = own step > 0.25 m/s; close / back = ' +
    'the sign of that step on the line to Rivet; hold = not moving (a stunned foe counts as hold). `side` = moving with under 38 % ' +
    'of the step radial (extra, not a class). Damage to Rivet is each tick\'s HP drop split over the kinds whose weapon ' +
    'struck him (CombatArena.struck) or that released a melee strike/stomp that tick; deaths by cause read the killing weapon ' +
    '(kill_landed) and killer (Events.actor_killed): a Rivet weapon id, `ghost` (ReactTable ghost wound), else `other`.'].join('\n\n');
}

export function main(argv, { log = console.log } = {}) {
  const a = parse(argv);
  if (a.check) return a.rev ? inRevTree(a.rev, (tree) => devCheck(tree, log)) : devCheck(ROOT, log);
  const meta = { argv, rev: a.rev ?? 'live tree', waves: a.waves, started: new Date().toISOString() };
  if (!a.from) {
    mkdirSync(join(a.out, 'runs'), { recursive: true });
    meta.runs = a.rev ? inRevTree(a.rev, (tree, sha) => { meta.rev = sha; return runAll(a, tree, log); }) : runAll(a, ROOT, log);
  }
  meta.ended = new Date().toISOString();
  const out = a.out ?? a.from;
  const prev = a.from && existsSync(join(a.from, 'kinds.json')) ? JSON.parse(readFileSync(join(a.from, 'kinds.json'), 'utf8')).meta : null;
  const m = prev ?? meta;
  const summary = aggregate(readRuns(join(a.from ?? a.out, 'runs')));
  writeFileSync(join(out, 'kinds.json'), JSON.stringify({ ...summary, meta: m }, null, 2) + '\n');
  writeFileSync(join(out, 'kinds.md'), markdown(summary, { method: method(m) }));
  log(`wrote ${join(out, 'kinds.md')}`);
  return 0;
}

function devCheck(tree, log) {
  return withLaneLock(TAG, () => {
    const r = spawnSync(process.execPath, [join(tree, 'tools/godot/check.mjs'), ...PROBE_RES], { cwd: tree, encoding: 'utf8', windowsHide: true });
    log((r.stdout + r.stderr).trim());
    return r.status ?? 1;
  }, { lock: LOCK });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  try { process.exit(main(process.argv.slice(2))); } catch (e) { console.error('kinds: ' + e.message); process.exit(2); }
}
