// The named shots of tools/film: each one knows its scene, its bot and its loadout, so a film can
// never again boot the title because the scene path or --loadout was left off (FRICTION, 9 lanes).
// Every id a shot takes is checked against the tree being filmed before anything launches.
import { createHash } from 'node:crypto';
import { existsSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { didYouMean } from '../dev/entries.mjs';
import { projectIndex, unreadFlags } from '../dev/flag_index.mjs';
import { walk } from '../lib/repo.mjs';
import { stripComment } from '../style/check_gd.mjs';

const ARENA = 'res://dev/arena/arena.tscn';
const REEL = ['--bot=reel', '--loadout=pistol'];

export const SHOTS = {
  arena: { doc: 'the arena fight (showcase reel, pistol)', ticks: 1800, flags: () => REEL },
  city: { doc: 'a city street fight with a crowd', ticks: 1200,
    travels: true, flags: () => ['--arena=city', '--crowd=120', '--bot=gunplay', '--weapon=pistol', '--reach=6'] },
  chapter: { doc: 'one director chapter: chapter:<id>', ticks: 600, needs: 'chapter',
    flags: (id) => [...REEL, '--reel=director', `--chapter=${id}`] },
  weapon: { doc: 'one lone kill with a table weapon: weapon:<id>', ticks: 900, needs: 'weapon',
    travels: true, flags: (id) => ['--arena=city', `--weapon=${id}`, '--bot=gunplay', '--lone', '--reach=6'] },
  melee: { doc: 'one six-tick primary click on a cop: melee:<hands or weapon>', ticks: 90, needs: 'melee',
    scene: fileURLToPath(new URL('./melee_click.tscn', import.meta.url)), flags: (id) => id === 'hands' ? [] : [`--loadout=${id}`] },
  // The kill lab (KillLab via BrutalityHook) on the city block: one guard 3 m from Rivet, turned
  // --sig-dir degrees, killed by the weapon's signature death (n16 tools: tools/film/kill_reel.mjs).
  // Rivet stands 10 m west of his start: at the start the 19 station dummies and the street cops take
  // all 16 full rigs (RigSelect), and a lab guard ranked past them was drawn by nothing (n16 s2).
  kill: { doc: 'one signature kill in the kill lab on the city block: kill:<weapon> (gun, blade or claw_shock)', ticks: 420, needs: 'sigweapon',
    flags: (id) => ['--arena=city', '--sig-lab', `--sig-gun=${id}`, '--sig-solo=start:-10,0'] },
  // Quest 1 runs through its own recorder: --stills (even ticks) only, no numbers, no locked camera.
  quest1: { doc: 'quest 1 through its scripted pad: --stills required (even ticks)', ticks: 0, script: 'res://dev/frames/quest1_clip.gd',
    flags: () => ['--rigs'] },
};

const read = (tree, rel) => JSON.parse(readFileSync(join(tree, 'project', rel), 'utf8'));

/** Lab weapons no table lists (kills-new REQUEST 16:28): Rivet's charged bare claw, `PlayerShock.WEAPON`
 *  (`--sig-gun=claw_shock`), read from the filmed tree's player_shock.gd; [] when that tree has none. */
export function labWeapons(tree) {
  const file = join(tree, 'project/features/player/player_shock.gd');
  if (!existsSync(file)) return [];
  const m = /^const WEAPON: StringName = &"(\w+)"/m.exec(readFileSync(file, 'utf8'));
  return m ? [m[1]] : [];
}

const ids = {
  melee: (tree) => ['hands', ...Object.keys(read(tree, 'data/tables/melee_weapons.json').weapons)],
  weapon: (tree) => read(tree, 'data/tables/weapons.json').weapons.map((w) => w.id),
  sigweapon: (tree) => [...ids.weapon(tree), ...Object.keys(read(tree, 'data/tables/melee_weapons.json').weapons), ...labWeapons(tree)],
  view: (tree) => read(tree, 'data/tables/view.json').views.map((v) => v.id),
  chapter: (tree) => {
    const file = join(tree, 'project/dev/showcase/reel_chapters.gd');
    return existsSync(file) ? chapterIds(readFileSync(file, 'utf8')) : [];
  },
};

/** Every chapter id reel_chapters.gd builds: the literal `Chapter.new(&"<id>"` ones, plus the run-by-name
 *  extras a loop builds as `StringName(<var> + "_left")` over `for <var>... in [&"a", &"b"]` (combat n15
 *  REQUEST: `chapter:electro_baton_left` was refused although the director runs it). Comments are dropped. */
export function chapterIds(source) {
  const code = String(source).split('\n').map(stripComment).join('\n');
  const ids = [...code.matchAll(/Chapter\.new\(\s*&"([a-z0-9_]+)"/g)].map((m) => m[1]);
  for (const loop of code.matchAll(/for\s+([a-z_]\w*)\s*(?::\s*\w+)?\s+in\s+\[([^\]]*)\]\s*:/g)) {
    const names = [...loop[2].matchAll(/&?"([a-z0-9_]+)"/g)].map((m) => m[1]);
    const built = new RegExp(String.raw`Chapter\.new\(\s*StringName\(\s*${loop[1]}\s*\+\s*"([a-z0-9_]+)"\s*\)`, 'g');
    for (const suffix of [...code.matchAll(built)].map((m) => m[1])) ids.push(...names.map((n) => n + suffix));
  }
  return [...new Set(ids)];
}

/** The `--feel=` a film passes: `auto` turns the camera feel off whenever the camera is locked (a shake
 *  would move the frame), `on`/`off` say it outright (combat n15 REQUEST: a feel-on film with a locked
 *  camera; HitFeel.feel_flag reads the FIRST `--feel=`, so a trailing `-- --feel=on` never worked). */
export function feelArgs(feel, lock) {
  if (feel === 'on' || feel === 'off') return [`--feel=${feel}`];
  return lock === 'off' ? [] : ['--feel=off'];
}

/** Checks `value` against the tree's real ids: null, or one line naming the nearest. */
export function checkId(kind, value, tree) {
  const known = ids[kind](tree);
  if (known.includes(value)) return null;
  const near = didYouMean(value, known);
  return `unknown ${kind} ${value} in ${tree}: ${near ? `did you mean ${near}?` : `known: ${known.join(' ')}`}`;
}

const scans = new Map();

/** `compute(tree)` once per state of the tree's .gd files (path, size and mtime of each: about 100 ms on
 *  3.5 k files, against 200-700 ms for a scan that reads them). A reel plans each film about four times on one
 *  tree, and every plan read the whole project twice (n39: 22 s of the reel scout test, ~20 s of a real reel). */
export function perTreeState(kind, tree, compute) {
  const h = createHash('sha1');
  for (const file of walk(join(tree, 'project'), (n) => n.endsWith('.gd'))) {
    const st = statSync(file, { throwIfNoEntry: false });
    h.update(`${file}\0${st?.size ?? -1}\0${st?.mtimeMs ?? -1}\n`);
  }
  const stamp = h.digest('hex');
  const key = `${kind}\0${tree}`;
  const hit = scans.get(key);
  if (hit?.stamp === stamp) return hit.value;
  const value = compute(tree);
  scans.set(key, { stamp, value });
  return value;
}

/** Every `"--flag` literal the tree's game code reads: the arena has no central flag list. Shared: do not mutate. */
export function knownFlags(tree) {
  return perTreeState('flags', tree, scanFlags);
}

function scanFlags(tree) {
  const flags = new Set();
  for (const f of walk(join(tree, 'project'), (n) => n.endsWith('.gd'))) {
    if (/[\\/](addons|\.godot)[\\/]/.test(f)) continue;
    for (const line of readFileSync(f, 'utf8').split('\n')) {
      for (const m of stripComment(line).matchAll(/"(--[a-z][a-z0-9-]*)/g)) flags.add(m[1]);
    }
  }
  return flags;
}

/** One line per flag no script in the tree reads, or a value no exact read accepts (empty = all
 *  known): the dev runner's index (tools/dev/flag_index.mjs). */
export function checkFlags(extra, tree) {
  if (!extra.some((a) => a.startsWith('--'))) return [];
  return unreadFlags(extra, perTreeState('index', tree, (t) => projectIndex(join(t, 'project')))).map((p) =>
    `no script in ${tree} reads ${p.flag}${p.suggestion ? `: did you mean ${p.suggestion}?` : ''}`);
}

/** {name, arg, shot} from `chapter:pistol`, or {error}. */
export function parseShot(text) {
  const [name, arg, stray] = String(text ?? '').split(':');
  const shot = Object.hasOwn(SHOTS, name) ? SHOTS[name] : null;
  if (stray !== undefined) return { error: `shot ${text} has more than one id` };
  if (!shot) {
    return { error: `unknown shot ${name}: ${Object.entries(SHOTS).map(([k, s]) => `${k} (${s.doc})`).join(', ')}` };
  }
  if (shot.needs && !arg) return { error: `shot ${name} needs an id: ${name}:<${shot.needs}>` };
  if (!shot.needs && arg) return { error: `shot ${name} takes no id` };
  return { name, arg, shot };
}

/** The Godot args (after --path project) of one fixed-seed, fixed-step film. Pure. */
export function godotArgs({ arg, shot }, o) {
  if (shot.script) {
    return ['--rendering-driver', 'd3d12', '--resolution', o.res, '-s', shot.script, '--', ...shot.flags(arg),
      `--out=${o.dir}`, `--view=${o.view}`, `--ppm=${o.ppm}`, `--stills=${o.stills.join(',')}`, ...o.extra];
  }
  const head = ['--rendering-driver', 'd3d12', '--resolution', o.res, '--fixed-fps', '60',
    ...(shot === SHOTS.melee ? ['--position', '0,1440'] : []),
    ...(o.movie ? ['--write-movie', o.movie] : []), '--quit-after', String(o.ticks), shot.scene ?? ARENA, '--'];
  const stills = [...(o.stills.length ? [`--film-stills=${o.stills.join(',')}`] : []), ...(o.onText ? [`--film-on=${o.onText}`] : [])];
  const lock = o.lock === 'off' ? [] : [`--cam-lock=${o.lock}`];
  const feel = feelArgs(o.feel ?? 'auto', o.lock);
  return [...head, ...shot.flags(arg), `--seed=${o.seed}`, `--view=${o.view}`, `--ppm=${o.ppm}`,
    '--rigs', '--clean', '--silent', `--film-dir=${o.dir}`, ...stills, ...lock, ...feel, ...o.extra];
}

/** The camera lock a shot gets when none is asked for. Rivet walks far in the street shots, so the
 *  camera follows him and freezes at the first tick that matters: `from`, or the --on event. */
export function autoLock(shot, from, onEvent = false) {
  if (!shot.travels) return 'spawn';
  if (from !== null) return `at:${from}`;
  return onEvent ? 'trigger' : 'off';
}

const MAX_STILLS = 240;

/** `300,310-315` -> ticks, or {error}. A reversed or huge range is refused, never reordered. */
export function parseStills(text) {
  const ticks = [];
  for (const raw of (text ? String(text).split(',') : [])) {
    const part = raw.trim();
    if (!part) return { error: `--stills has an empty entry in ${text}` };
    const span = /^(\d+)-(\d+)$/.exec(part);
    if (!span) { ticks.push(Number(part)); continue; }
    const [from, to] = [Number(span[1]), Number(span[2])];
    if (!Number.isSafeInteger(from) || !Number.isSafeInteger(to)) return { error: `--stills range ${part} is not a tick` };
    if (to < from) return { error: `--stills range ${part} runs backwards` };
    if (to - from >= MAX_STILLS) return { error: `--stills range ${part} is over ${MAX_STILLS} frames` };
    for (let t = from; t <= to; t += 1) ticks.push(t);
  }
  return ticks.length > MAX_STILLS ? { error: `--stills asks for ${ticks.length} frames, over ${MAX_STILLS}` } : ticks;
}

/** `fire:3+4,kill:1` -> [{kind, nth, after}], or {error}. */
export function parseOn(text) {
  const rules = [];
  for (const part of (text ? String(text).split(',') : [])) {
    const m = /^(fire|kill):([1-9]\d*)(?:\+(\d+))?$/.exec(part);
    if (!m) return { error: `--on takes fire:<n>[+<frames after>] or kill:<n>[+<frames after>], got ${part}` };
    const after = Number(m[3] ?? 0);
    if (after >= MAX_STILLS) return { error: `--on ${part} is over ${MAX_STILLS} frames` };
    rules.push({ kind: m[1], nth: Number(m[2]), after });
  }
  return rules;
}

/** The ticks --on resolved to in this run. What never happened is a reason, never an empty pass. */
export function triggeredTicks(rules, events, runTicks) {
  const ticks = [];
  const reasons = [];
  for (const { kind, nth, after } of rules) {
    const happened = events?.[kind];
    const name = `${kind}:${nth}`;
    if (!Array.isArray(happened)) { reasons.push(`--on ${name}: this probe records no ${kind} events`); continue; }
    if (happened.length < nth) { reasons.push(`--on ${name} never happened: ${happened.length} ${kind} event(s) in ${runTicks} ticks`); continue; }
    const at = happened[nth - 1];
    if (!Number.isInteger(at) || at < 0) { reasons.push(`--on ${name} at tick ${at}: not a tick of this run`); continue; }
    if (at + after >= runTicks) reasons.push(`--on ${name} at tick ${at}: its last frame ${at + after} is past the end of the run (${runTicks} ticks)`);
    for (let t = at; t <= Math.min(at + after, runTicks - 1); t += 1) ticks.push(t);
  }
  return { ticks, reasons };
}

export const shotLabel = (s) => (s.arg ? `${s.name}-${s.arg}` : s.name);

// --victim=<kind> (combat n11 REQUEST line 225): the weapon shot's lone guard drawn as another kind.
// The kinds are the card rows StreetDeadPlan.CLASS_OF knows in the filmed tree; the game must read
// --victim (checkFlags refuses it otherwise) and say `gunplay: lone victim <kind>`, or the film
// cannot tell a thug's fall from the patrol cop's and is unverifiable, never a pass.
const DEAD_PLAN = 'project/features/characters/street_dead_plan.gd';

/** The victim kinds the tree draws: CLASS_OF's keys, in file order ([] when the table is absent). */
export function victimKinds(tree) {
  const file = join(tree, DEAD_PLAN);
  if (!existsSync(file)) return [];
  // Comments go first (a commented-out table, a `}` in a row's comment), then the one live
  // `const CLASS_OF` (not CLASS_OF_OLD) up to its closing brace, every key on each line.
  const code = readFileSync(file, 'utf8').split('\n').map(stripComment).join('\n');
  const body = /^const CLASS_OF\b[^{=]*=\s*\{([^}]*)\}/m.exec(code);
  return body ? [...body[1].matchAll(/"([^"]+)"\s*:/g)].map((m) => m[1]) : [];
}

/** null, or why `--victim=<kind>` cannot be filmed with this shot in this tree. */
export function checkVictim(kind, shot, tree) {
  if (shot.name !== 'weapon' && shot.name !== 'kill') return `--victim is for the weapon and kill shots only, not ${shot.name}`;
  const known = victimKinds(tree);
  if (!known.length) return `${tree} has no ${DEAD_PLAN} CLASS_OF table to check --victim=${kind} against`;
  if (known.includes(kind)) {
    if (knownFlags(tree).has('--victim')) return null;
    return `no script in ${tree} reads --victim: the lone guard's kind is the game's choice (gunplay_hook.gd lone()), and that hook must read --victim and log "gunplay: lone victim <kind>"`;
  }
  const near = didYouMean(kind, known);
  return `unknown victim ${kind} in ${tree}: ${near ? `did you mean ${near}?` : `known: ${known.join(' ')}`}`;
}

/** What the run said its victim was: null (it never said), or the kind. */
export function victimSaid(out) {
  const m = /\bgunplay: lone victim (\S+)/.exec(String(out ?? ''));
  return m ? m[1] : null;
}

/** Why the victim drawn in a film is not `kind` (null = it is): the card row the probe saw on the first
 *  hostile to die, the tick before it died. The log line only says the game was asked (n16: a lab guard
 *  asked for `thug` stood as the riot cop), so the drawn row decides. */
export function victimDrawn(probe, kind) {
  const kill = probe?.events?.kill?.[0];
  if (!Number.isInteger(kill)) return `no kill, so the drawn victim is not seen (asked ${kind})`;
  const at = (t) => probe.rows?.find((r) => r.tick === t)?.fighters ?? [];
  const alive = new Map(at(kill - 1).filter((f) => f.role === 'hostile' && f.alive).map((f) => [f.id, f]));
  const died = at(kill).find((f) => f.role === 'hostile' && !f.alive && alive.has(f.id));
  if (!died) return `no hostile died on tick ${kill} in the numbers (asked ${kind})`;
  const row = alive.get(died.id).row;
  if (row === undefined) return `this probe records no card rows, so the drawn victim is not seen (asked ${kind})`;
  if (row === '') return `the victim (id ${died.id}) had no card the tick before it died (asked ${kind})`;
  return row === kind ? null : `the victim (id ${died.id}) was drawn as ${row}, not the asked ${kind}`;
}
