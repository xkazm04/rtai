#!/usr/bin/env node
// The flag-registry codemod (09 CH-01). Idempotent: a second run changes nothing.
//   node tools/flags/migrate.mjs [--root=<repo>] [--check] [--adopt[=<ref>,...]] [--to-const]
// 1. Every "--x" line of a `const KNOWN_FLAGS` in boot/launch_args.gd becomes a row of
//    project/data/tables/launch_flags.json (its comments -> `note`, a lane tag -> `lane`), the flags of
//    core/replay/replay_log.gd's `SIM_FLAGS` get `sim: true`, dev/gauntlet's `ON_OFF` and value `match`
//    arms give `values`. Then those const blocks are deleted.
// 2. `LaunchArgs.KNOWN_FLAGS` -> `LaunchArgs.known()`, `ReplayLog.SIM_FLAGS` -> `FlagRegistry.shared().sim_flags()`.
// 3. The copied game flags (any live row) leave the entry lists in ENTRY_FILES (an entry declares only
//    its own flags and accepts every live row: FP-1).
// --adopt: after a merge, also reads those blocks from HEAD, MERGE_HEAD and each <ref> (git show), so a
//    flag a lane added to an old list becomes a row even when the conflict kept the registry's side.
// --to-const: prints a KNOWN_FLAGS const of the live rows (the rollback escape hatch); changes nothing.
// --check: changes nothing; exit 1 when a run would change something.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { ROOT } from '../lib/repo.mjs';
import { SCHEMA_ID, TABLE_REL, idOf } from './registry.mjs';

export const LAUNCH_ARGS = 'project/boot/launch_args.gd';
export const REPLAY_LOG = 'project/core/replay/replay_log.gd';
export const GAUNTLET = 'project/dev/gauntlet/gauntlet.gd';
/** Entries whose KNOWN_FLAGS lose every flag that is a live row (CH-01 part a: 3; part b: the rest). */
export const ENTRY_FILES = [GAUNTLET, 'project/dev/survival/survival.gd', 'project/boot/prologue/prologue_game.gd',
  // CH-01b: entries whose check also accepts LaunchArgs.is_known() (dev/foes_n3x stays area 04's this week)
  'project/dev/fight_n33/matrix/react_matrix.gd', 'project/dev/frames/quest1_clip.gd', 'project/dev/bench/city_bench.gd',
  // CH-01b session 3: entries whose list is a validity check that now also accepts rows, or only the dev runner's spec
  'project/dev/bench/quest1_frames.gd',
  'project/dev/bench/rig_bench_run.gd',
  'project/dev/bench/vehicle_cards_cost_run.gd',
  'project/dev/controls/arena_opening_film.gd',
  'project/dev/controls/guard_pose_film.gd',
  'project/dev/controls/keys_film.gd',
  'project/dev/controls/quest_opening_film.gd',
  'project/dev/enemy_ai/fight_probe.gd',
  'project/dev/enemy_ai/foe_duel.gd',
  'project/dev/enemy_ai/squad_cost.gd',
  'project/dev/fight_n33/flash/flash_probe.gd',
  'project/dev/fight_n33/moves/move_measure.gd',
  'project/dev/ghost-forms/bond_film.gd',
  'project/dev/ghost-forms/bond_measure.gd',
  'project/dev/ghost-forms/quest_bond_tape.gd',
  'project/dev/ghost-powers/ghost_review.gd',
  'project/dev/ghost_n31/ghost_n31_take.gd',
  'project/dev/ground_n31/drift_log_probe.gd',
  'project/dev/ground_n31/drift_probe.gd',
  'project/dev/ground_n31/pilot_stall_probe.gd',
  'project/dev/ground_n31/play_film.gd',
  'project/dev/ground_n31/quest1_drift.gd',
  'project/dev/ground_n32/continue_probe.gd',
  'project/dev/ground_n32/yard_rounds.gd',
  'project/dev/guard/guard_film.gd',
  'project/dev/melee_n31/play_baseline.gd',
  'project/dev/melee_n31/play_baseline_take.gd',
  'project/dev/melee_n31/sweep_clip.gd',
  'project/dev/melee_n32/plasma_group.gd',
  'project/dev/melee_n32/round_probe.gd',
  'project/dev/moves/move_film.gd',
  'project/dev/prologue/newgame_pilot.gd',
  'project/dev/prologue/prologue_film.gd',
  'project/dev/prologue/prologue_stills.gd',
  'project/dev/prologue_yard/yard_film.gd',
  'project/dev/prologue_yard/yard_frame_probe.gd',
  'project/dev/recoil_n34/recoil_probe.gd',
  'project/dev/rivet_motion/walk_slide.gd',
  'project/dev/sim/city_drive.gd',
  'project/dev/sim/far_cop_frame.gd',
  'project/dev/sim/heat_clip.gd',
  'project/dev/view/zone_frame.gd',
  'project/dev/view/zone_traffic_film.gd',
];
/** Flags whose value check stays in the entry's own `match` (entry meaning, not the game's). They stay
 *  in an entry's list even when they are rows: the dev runner forwards `--result` only to an entry
 *  that declares it, and `--seed`/`--bot` take the entry's values. */
export const ENTRY_VALUE_FLAGS = new Set(['--bot', '--pick', '--seed', '--result', '--pick-view', '--waves', '--wave-timeout']);

/** The `const <name>: PackedStringArray = [...]` block: {start, end, open, body, close, oneLine} or null.
 *  `start..end` spans whole lines (end after the newline). */
export function findBlock(src, name) {
  const m = new RegExp(`^const ${name}\\s*:\\s*PackedStringArray\\s*=\\s*\\[`, 'm').exec(src);
  if (!m) return null;
  let i = m.index + m[0].length;
  let depth = 1;
  for (; i < src.length && depth; i++) {
    const c = src[i];
    if (c === '"') i = src.indexOf('"', i + 1);
    else if (c === '#') i = src.indexOf('\n', i) - 1;
    else if (c === '[') depth++;
    else if (c === ']') depth--;
    if (i < 0) return null;
  }
  const close = i - 1;
  const nl = src.indexOf('\n', close);
  const end = nl < 0 ? src.length : nl + 1;
  const body = src.slice(m.index + m[0].length, close);
  return { start: m.index, end, open: src.slice(m.index, m.index + m[0].length), body, oneLine: !body.includes('\n') };
}

/** The flags of a block body in order: [{flag, note}] (note = the comments above it and on its line). */
export function blockEntries(body) {
  const out = [];
  let pending = [];
  for (const line of body.split('\n')) {
    const hash = line.indexOf('#');
    const code = hash < 0 ? line : line.slice(0, hash);
    const comment = hash < 0 ? '' : line.slice(hash + 1).trim();
    const flags = [...code.matchAll(/"([^"]*)"/g)].map((x) => x[1]);
    if (!flags.length) {
      if (comment) pending.push(comment);
      continue;
    }
    for (const flag of flags) out.push({ flag, note: [...pending, comment].filter(Boolean).join(' ') });
    pending = [];
  }
  return out;
}

/** Where a const's `##` doc lines start (they go with the block), unless they are the script's own
 *  doc right under `extends`/`class_name`. */
export function docStart(src, start) {
  const lines = src.slice(0, start).split('\n');
  lines.pop(); // the empty tail after the last newline
  let n = lines.length;
  while (n > 0 && lines[n - 1].startsWith('##')) n--;
  if (n === lines.length || (n > 0 && /^(extends|class_name)\b/.test(lines[n - 1]))) return start;
  return lines.slice(0, n).join('\n').length + (n ? 1 : 0);
}

/** `src` with the block's flags for which `drop(flag)` is true removed (with the comment lines above
 *  them); the block itself is removed when `whole` is true. */
export function pruneBlock(src, name, drop, whole = false) {
  const b = findBlock(src, name);
  if (!b) return src;
  if (whole) return src.slice(0, docStart(src, b.start)) + src.slice(b.end);
  const kept = blockEntries(b.body).filter((e) => !drop(e.flag));
  if (kept.length === blockEntries(b.body).length) return src;
  let text;
  if (!kept.length) text = `${b.open}]\n`;
  else if (b.oneLine) text = `${b.open}${kept.map((e) => `"${e.flag}"`).join(', ')}]\n`;
  else {
    const out = [];
    let pending = [];
    for (const line of b.body.split('\n')) {
      const code = line.replace(/#.*$/, '');
      const flags = [...code.matchAll(/"([^"]*)"/g)].map((x) => x[1]);
      if (!flags.length) {
        if (line.trim()) pending.push(line);
        continue;
      }
      const keep = flags.filter((f) => !drop(f));
      if (keep.length === flags.length) out.push(...pending, line);
      else if (keep.length) out.push(...pending, `\t${keep.map((f) => `"${f}"`).join(', ')},`);
      pending = [];
    }
    text = `${b.open}\n${out.join('\n')}\n]\n`;
  }
  return src.slice(0, b.start) + text + src.slice(b.end);
}

/** A lane tag at the start of a note: `n35 types2 Y1: ...` -> `n35-types2`, `lane move n19` -> `n19-move`. */
export function laneOf(note) {
  const lane = /^lane (\w+) (n\d+)/.exec(note);
  if (lane) return `${lane[2]}-${lane[1]}`;
  const m = /^([nd]\d+[a-z]?)(?:[- ]([a-z][a-z0-9]*))?\b/.exec(note);
  return m ? (m[2] ? `${m[1]}-${m[2]}` : m[1]) : null;
}

/** {flag: values[]} from an entry's `ON_OFF` const and its `"--a", "--b": valid = s in [...]` match arms. */
export function entryValues(src) {
  const out = {};
  const onOff = findBlock(src, 'ON_OFF');
  for (const e of onOff ? blockEntries(onOff.body) : []) out[e.flag] = ['off', 'on'];
  for (const m of src.matchAll(/^\t+((?:"--[a-z0-9-]+",?\s*)+):\s*\n\t+valid = s in \[([^\]]*)\]/gm)) {
    const values = [...m[2].matchAll(/"([^"]*)"/g)].map((x) => x[1]);
    for (const f of [...m[1].matchAll(/"([^"]+)"/g)].map((x) => x[1])) if (!ENTRY_VALUE_FLAGS.has(f)) out[f] = values;
  }
  return out;
}

/** The flag sources of one tree state: {known: [{flag, note}], sim: [flag], values: {flag: [..]}}. */
export function sourcesOf(read) {
  const la = read(LAUNCH_ARGS);
  const rl = read(REPLAY_LOG);
  const ga = read(GAUNTLET);
  const kb = la && findBlock(la, 'KNOWN_FLAGS');
  const sb = rl && findBlock(rl, 'SIM_FLAGS');
  return {
    known: kb ? blockEntries(kb.body) : [],
    sim: sb ? blockEntries(sb.body).map((e) => e.flag) : [],
    values: ga ? entryValues(ga) : {},
  };
}

const sortedValues = (v) => [...new Set(v)].sort();

/** Folds sources into the table's `flags` (new rows for unknown flags; sim and values added, never removed). */
export function adopt(flags, sources, today) {
  const byFlag = new Map(Object.values(flags).map((r) => [r.flag, r]));
  const added = [];
  for (const src of sources) {
    for (const { flag, note } of src.known) {
      if (byFlag.has(flag)) continue;
      const row = { added: today, area: 'unclassified', flag, kind: 'unclassified', sim: false, status: 'live' };
      if (note) row.note = note;
      const lane = note && laneOf(note);
      if (lane) row.lane = lane;
      const id = idOf(flag);
      if (flags[id]) throw new Error(`row id ${id} of ${flag} is taken by ${flags[id].flag}`);
      flags[id] = row;
      byFlag.set(flag, row);
      added.push(flag);
    }
  }
  for (const src of sources) {
    for (const flag of src.sim) if (byFlag.has(flag)) byFlag.get(flag).sim = true;
    for (const [flag, values] of Object.entries(src.values)) {
      const row = byFlag.get(flag);
      if (row && !row.values) row.values = sortedValues(values);
    }
  }
  return added;
}

const gitShow = (root, ref, path) => {
  try {
    return execFileSync('git', ['-C', root, 'show', `${ref}:${path}`], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] });
  } catch {
    return null;
  }
};

function gdFiles(root) {
  const out = execFileSync('git', ['-C', root, 'ls-files', '--cached', '--others', '--exclude-standard', 'project/*.gd'], { encoding: 'utf8' });
  return out.split('\n').filter((f) => f.endsWith('.gd') && !f.startsWith('project/addons/'));
}

/** `LaunchArgs.KNOWN_FLAGS` / `ReplayLog.SIM_FLAGS` call sites rewritten in code, never in a comment. */
export function rewriteCalls(src) {
  return src.split('\n').map((line) => {
    const hash = line.indexOf('#');
    const code = hash < 0 ? line : line.slice(0, hash);
    const rest = hash < 0 ? '' : line.slice(hash);
    return code.replaceAll('LaunchArgs.KNOWN_FLAGS', 'LaunchArgs.known()').replaceAll('ReplayLog.SIM_FLAGS', 'FlagRegistry.shared().sim_flags()') + rest;
  }).join('\n');
}

/** Runs the codemod on `root`. Returns {changed: [paths], added: [flags], table}. Writes unless `dry`. */
export function migrate({ root = ROOT, refs = [], dry = false, today = new Date().toISOString().slice(0, 10) } = {}) {
  const readWt = (p) => (existsSync(join(root, p)) ? readFileSync(join(root, p), 'utf8') : null);
  const tablePath = join(root, TABLE_REL);
  const before = readWt(TABLE_REL);
  const table = before ? JSON.parse(before) : { flags: {}, schema: SCHEMA_ID };
  const sources = [sourcesOf(readWt), ...refs.map((ref) => sourcesOf((p) => gitShow(root, ref, p)))];
  const added = adopt(table.flags, sources, today);
  const live = new Set(Object.values(table.flags).filter((r) => r.status !== 'retired' && !r.family).map((r) => r.flag));
  const edits = new Map();
  const edit = (p, fn) => {
    const cur = edits.get(p) ?? readWt(p);
    if (cur === null) return;
    const next = fn(cur);
    if (next !== cur) edits.set(p, next);
  };
  edit(LAUNCH_ARGS, (s) => pruneBlock(s, 'KNOWN_FLAGS', () => true, true));
  edit(REPLAY_LOG, (s) => pruneBlock(s, 'SIM_FLAGS', () => true, true));
  edit(GAUNTLET, (s) => pruneBlock(s, 'ON_OFF', () => true, true));
  for (const p of ENTRY_FILES) edit(p, (s) => pruneBlock(s, 'KNOWN_FLAGS', (f) => live.has(f) && !ENTRY_VALUE_FLAGS.has(f)));
  for (const p of gdFiles(root)) {
    edit(p, rewriteCalls);
  }
  const tableText = canonicalJson(table);
  const changed = [...edits.keys()];
  if (tableText !== before) changed.unshift(TABLE_REL);
  if (!dry) {
    if (tableText !== before) {
      mkdirSync(dirname(tablePath), { recursive: true });
      writeFileSync(tablePath, tableText, 'utf8');
    }
    for (const [p, text] of edits) writeFileSync(join(root, p), text, 'utf8');
  }
  return { changed, added, table };
}

/** A `const KNOWN_FLAGS` of the table's live rows, sorted (the `--to-const` rollback). */
export function toConst(table) {
  const flags = Object.values(table.flags).filter((r) => r.status !== 'retired' && !r.family).map((r) => r.flag).sort();
  return `const KNOWN_FLAGS: PackedStringArray = [\n${flags.map((f) => `\t"${f}",`).join('\n')}\n]\n`;
}

function refsOf(argv, root) {
  const arg = argv.find((a) => a === '--adopt' || a.startsWith('--adopt='));
  if (!arg) return [];
  const given = arg.includes('=') ? arg.slice(8).split(',').filter(Boolean) : [];
  const merging = existsSync(join(root, '.git')) && gitShow(root, 'MERGE_HEAD', LAUNCH_ARGS) !== null;
  return [...new Set(['HEAD', ...(merging ? ['MERGE_HEAD'] : []), ...given])];
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const argv = process.argv.slice(2);
  const root = argv.find((a) => a.startsWith('--root='))?.slice(7) ?? ROOT;
  if (argv.includes('--to-const')) {
    process.stdout.write(toConst(JSON.parse(readFileSync(join(root, TABLE_REL), 'utf8'))));
    process.exit(0);
  }
  const dry = argv.includes('--check');
  const { changed, added } = migrate({ root, refs: refsOf(argv, root), dry });
  for (const f of added) console.log(`row added: ${f} (fill kind, area, default, before, retire: tools/flags/README.md FP-2)`);
  for (const p of changed) console.log(`${dry ? 'would change' : 'changed'}: ${p}`);
  const gd = changed.filter((p) => p.endsWith('.gd'));
  if (!dry && gd.length) console.log(`next: gdformat ${gd.join(' ')}`);
  console.log(`migrate: ${changed.length} file(s) ${dry ? 'would change' : 'changed'}, ${added.length} row(s) added`);
  process.exit(dry && changed.length ? 1 : 0);
}
