// Film one ordinary-wave contact grid per family, start and pitch. The subject is a real
// spawned fighter, the last hit is injected at CombatArena.damage. Keep natural play separate.
// node tools/film/finale_cases.mjs --out=build/falls --only=claw-moving-55 -- --finales-n42=on
import { execFileSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';
import { runGodot } from '../lib/godot.mjs';
import { main as take } from './take.mjs';

const KINDS = [
  'patrol_cop', 'contractor', 'robot_thug', 'robot_gunner', 'riot_cop',
  'swat', 'rocket_trooper', 'shield_robot', 'sentry_turret',
  'pouncer', 'winch', 'lobber', 'snapper',
];
const HUMAN = new Set(['patrol_cop', 'contractor', 'riot_cop', 'swat', 'rocket_trooper']);
const FAMILIES = {
  impact: ['pistol', 'machine_pistol', 'assault_rifle', 'gloria', 'gatling'],
  heavy: ['hand_cannon', 'rocket_launcher', 'mini_nuke'],
  claw: ['claw'],
  blade: ['katana', 'plasma_sword', 'chainsaw'],
  electric: ['electro_gun', 'electro_baton', 'claw_shock'],
  fire: ['molotov', 'burn'],
  energy: ['plasma_rifle', 'ray_gun', 'homing_shard'],
};
const STARTS = ['moving', 'committed', 'interrupted'];
const HIT = 36;
const SCENE = 'res://dev/cast/finale_study.tscn';

export function batches() {
  const groups = new Map();
  let next = 1;
  for (const [k, actor_kind] of KINDS.entries()) {
    for (const [family, actions] of Object.entries(FAMILIES)) {
      for (const [s, pose] of STARTS.entries()) {
        for (const [p, pitch_deg] of [55, 70].entries()) {
          const key = [family, pose, pitch_deg].join('-');
          if (!groups.has(key)) groups.set(key, []);
          groups.get(key).push({
            case_id: 'N42-' + String(next++).padStart(3, '0'),
            group: k < 9 ? 'established' : 'in_pipeline',
            actor_kind, body_type: HUMAN.has(actor_kind) ? 'human' : 'robot', family,
            start: s === 0 && actor_kind === 'sentry_turret' ? 'scanning' : pose,
            pitch_deg, ppm: 32, proposed_action: actions[(k * 6 + s * 2 + p) % actions.length],
            sector: (k + s * 2 + p) % 6,
          });
        }
      }
    }
  }
  return groups;
}

// A visibility or motion judgment needs the frames. Check only facts the counters can prove.
export function checkTrace(records, rows, frames) {
  if (records.length < frames) throw Error(`short trace (${records.length} of ${frames})`);
  for (let i = 0; i < frames; ++i) {
    const r = records[i];
    if (r.frame !== i || r.actors.length !== rows.length) throw Error(`bad cast at frame ${i}`);
    const lethal = Number(i >= HIT);
    if (r.kills !== rows.length * lethal) throw Error(`wrong kill count at frame ${i}`);
    for (const [j, a] of r.actors.entries()) {
      if (a.id !== records[0].actors[j].id || a.events !== lethal || (a.hp <= 0) !== Boolean(lethal))
        throw Error(`${rows[j].case_id} inconsistent death at frame ${i}`);
      if (a.holder && a.fx) throw Error(`${rows[j].case_id} two owners at frame ${i}`);
      if (i === HIT && a.request?.case_id !== rows[j].case_id) throw Error(`wrong case at row ${j}`);
    }
  }
}

export async function main(argv) {
  const split = argv.indexOf('--');
  const game = split < 0 ? [] : argv.slice(split + 1);
  const { values: opt } = parseArgs({
    args: split < 0 ? argv : argv.slice(0, split),
    options: {
      out: { type: 'string' }, only: { type: 'string' }, frames: { type: 'string' },
      'dry-run': { type: 'boolean' }, 'body-only': { type: 'boolean' },
    },
  });
  const frames = Number(opt.frames ?? 490);
  if (!Number.isSafeInteger(frames) || frames <= HIT || frames > 1800) throw Error('use 37..1800 frames');
  const all = batches();
  const names = new Set(opt.only?.split(',') ?? all.keys());
  for (const name of names) if (!all.has(name)) throw Error(`unknown batch ${name}`);
  console.log(`staged: ${names.size} takes, ${names.size * KINDS.length} cases, ${frames} frames each`);
  if (opt['dry-run']) {
    console.log([...names].join(' '));
    return;
  }
  if (!opt.out) throw Error('pass --out=<directory>');
  const revision = execFileSync('git', ['rev-parse', 'HEAD'], { encoding: 'utf8' }).trim();
  const dir = resolve(opt.out);
  mkdirSync(dir, { recursive: true });
  for (const name of names) {
    const rows = all.get(name);
    const base = join(dir, name).replaceAll('\\', '/');
    const spec = { revision, flags: game, rows, seed: 0, pitch: rows[0].pitch_deg,
      length: frames + 2, body_only: Boolean(opt['body-only']) };
    writeFileSync(base + '.json', JSON.stringify(spec, null, 2) + '\n');
    const code = await take([SCENE, '--out=' + base + '.mp4', '--frames=' + frames, '--crf=15', '--', ...game], {
      runner: (args, opts) => runGodot(args, { ...opts, env: { ...opts.env, GTAI_STUDY: base } }),
    });
    if (code !== 0) throw Error(`take failed: ${name}`);
    const records = readFileSync(base + '.jsonl', 'utf8').trim().split('\n').map(JSON.parse);
    checkTrace(records, rows, frames);
  }
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href)
  main(process.argv.slice(2)).catch(e => { console.error(e.message); process.exitCode = 1; });
