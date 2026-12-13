// The stages the register computes. Each takes (kind id, register row, inputs) and returns
// {state: 'pass'|'fail', detail, evidence} or null when it cannot judge (a hand stage, or evidence
// not loaded). TABLE stages read code and data only (lint runs them); EVIDENCE stages read judged
// evidence (register.mjs runs them); HAND stages are recorded by a person.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { spawnSets } from './spawn.mjs';
import { ROOT } from '../lib/repo.mjs';
import { ENEMIES, KILLS, NEW_FOE_SOUND, PITCHES, STAGE_AUDIO } from './sources.mjs';

/** A score of this much or more reads (react matrix 0-3: 2 = reads at play speed). */
export const READ_MIN = 2;
/** Judges out of three who must name a kind (silhouette flat sheet, dot paths). */
/** A judged stage passes when at least two thirds of its blind judges name the kind (n35 judges: any count of judges). */
export const JUDGE_SHARE = [2, 3];
/** Fewer blind judges than this cannot pass a judged stage (one judge's answer is noise). */
export const JUDGE_MIN = 3;
/** Pixels at 32 px/m that must change between the idle still and the mid-tell still. */
export const TELL_MIN_PX = 300;
/** Robots: the best damage type's TTK must be at most the worst type's divided by this (lane types T4). */
export const TTK_SPREAD = 2.5;

const pass = (detail, evidence) => ({ state: 'pass', detail, evidence });
const fail = (detail, evidence) => ({ state: 'fail', detail, evidence });
const enemyRow = (kind, inp) => inp.enemies.find((r) => r.id === kind);

function data(kind, _reg, inp) {
  const row = enemyRow(kind, inp);
  if (!row) return fail('no enemies.json row', ENEMIES);
  const missing = ['body', 'tier', 'hp', 'weapon', 'doc', 'hit_fx'].filter((k) => row[k] === undefined);
  if (!Object.hasOwn(inp.enemyWeapons ?? {}, row.weapon)) missing.push(`weapon row ${row.weapon}`);
  if (missing.length) return fail(`missing ${missing.join(', ')}`, ENEMIES);
  return pass(`${row.body}, tier ${row.tier}, hp ${row.hp}, ${row.weapon}`, ENEMIES);
}

function behaviour(kind, _reg, inp) {
  const sig = enemyRow(kind, inp)?.signature;
  if (!sig) return fail('no movement signature (enemies.json `signature`)', ENEMIES);
  // A signature only counts if play runs it: the squad's default set (enemies.json `squad.signature`) must name the kind.
  const on = inp.table?.('enemies')?.squad?.signature;
  const runs = typeof on !== 'string' || on === 'all' || (on !== 'none' && on.split('+').includes(kind));
  if (!runs) return fail(`signature ${sig.kind} is off by default (not in squad.signature)`, ENEMIES);
  return pass(`signature ${sig.kind}`, ENEMIES);
}

// Literal selections shared by the Godot sheet pickers. Resolve WALK/PLANTED aliases from
// the anchor scripts so switching a shipped four/eight selector also changes the checked file.
const CHARACTERS = 'project/features/characters';
const CARD_TABLE = 'project/data/tables/cast_cards.json';
const COP_HEAD = { patrol_cop: 'cop/head_cap', riot_cop: 'cop/head_helmet', swat: 'cop/head_swat' };
const ROBOT_VIEWS = ['robot_thug', 'robot_gunner', 'shield_robot', 'war_machine', 'sentry_turret'];
const selectors = new WeakMap();

function viewSelectors(inp) {
  if (selectors.has(inp)) return selectors.get(inp);
  const scripts = new Map();
  function source(script) {
    if (!scripts.has(script)) scripts.set(script, readFileSync(join(inp.root ?? ROOT, CHARACTERS, `${script}.gd`), 'utf8'));
    return scripts.get(script);
  }
  function constants(script) {
    const values = {};
    for (const [, key, value] of source(script).matchAll(/^const (\w+): (?:String|bool|float) = ("[^"]*"|true|false|[0-9.]+|[A-Z_]+)[ \t]*(?:#.*)?\r?$/gm)) {
      values[key] = /^[A-Z_]+$/.test(value) ? values[value] : JSON.parse(value);
    }
    return values;
  }
  // The rig tables are literal string maps. WALKS also references a named facing map per pitch.
  function dictionary(script, key) {
    const declaration = new RegExp(`^const ${key}: Dictionary[^=\\n]*= (\\{[^\\n]*\\}|\\{[\\s\\S]*?^\\})[ \\t]*\\r?$`, 'm');
    const literal = source(script).match(declaration)?.[1];
    if (!literal) return {};
    const expanded = literal.replace(/(:\s*)([A-Z][A-Z_0-9]*)\b/g,
      (_, colon, name) => colon + JSON.stringify(dictionary(script, name)));
    return JSON.parse(expanded.replace(/,\s*([}\]])/g, '$1'));
  }
  const enabled = (script, flag) => constants(script)[flag] === true;
  const anchors = Object.fromEntries(['contractor', 'gunner', 'thug', 'warden', 'lancer', 'war', 'door', 'riot', 'swat']
    .map((id) => [id, constants(`cast_${id}_anchors`)]));
  anchors.mulroney = constants('street_mulroney_anchors');
  const fall = 'street_walker_fall';
  const view = {
    anchors, patrol: constants('street_cop_walk'), swatRunSpeed: constants('cast_card_kinds').RUN_MPS,
    fallback: constants(fall).FALLBACK,
    armed: enabled('street_cop_walk', 'ENABLED') ? dictionary('street_cop_walk', 'WALKS') : {},
    hit: enabled('street_walker_hit', 'DRAWN') && enabled('street_walker_hit', 'ON') ? dictionary('street_walker_hit', 'GRIDS') : {},
    fall: enabled(fall, 'DRAWN') ? dictionary(fall, enabled(fall, 'LONG') ? 'LONG_FALLS' : 'FALLS') : {},
    between: enabled('street_fall_between', 'ON') ? dictionary('street_fall_between', 'GRIDS') : {},
  };
  selectors.set(inp, view);
  return view;
}

// CastCards._sheets substitutes on the configured input filename, including on each pitch
// independently. The door and war machine apply one further substitution on their own views.
function cardWalk(kind, configured, a) {
  for (const id of ['warden', 'lancer', 'gunner', 'thug', 'contractor', 'mulroney']) {
    const entry = a[id];
    if (configured && (configured === entry.FOUR || (id === 'thug' && configured === entry.EIGHT))) {
      return { walk: entry.WALK, run: entry.RUN_EIGHT };
    }
  }
  const own = { war_machine: a.war, shield_robot: a.door }[kind];
  return { walk: own && configured === own.FOUR ? own.WALK : configured };
}

function rigSheets(kind, pitch, view, mobile, needsRun) {
  const head = COP_HEAD[kind];
  const anchor = { patrol_cop: view.patrol, riot_cop: view.anchors.riot, swat: view.anchors.swat }[kind];
  const patrol = kind === 'patrol_cop';
  const armed = view.armed[pitch]?.[head];
  const walk = armed === (patrol ? anchor.ORIGINAL : anchor.FOUR) ? (patrol ? anchor.PLANTED : anchor.WALK) : armed;
  const fallPitch = view.fall[pitch]?.[head] ? pitch : view.fallback;
  const fall = `${fallPitch}/${view.fall[fallPitch]?.[head] ?? ''}`;
  // ArenaWaveCards._configure keeps the original riot/SWAT four outside the rig pool.
  const walks = new Set(patrol ? [walk] : [walk, armed]);
  const roles = mobile ? { walk: [...walks].map((file) => file && `${pitch}/${file}`) } : {};
  // The patrol retreats in the prologue and SWAT bounds between firing positions.
  if (needsRun) {
    const run = walk === anchor.EIGHT && (patrol ? anchor.RUN : anchor.RUN_EIGHT);
    roles.run = run && `${pitch}/${run}`;
  }
  return { ...roles, hit: view.hit[head], fall: view.between[fall] ?? fall };
}

// SquadMind assigns the walker, turret, shield and rocket controllers before ArenaSquad
// can reach FoeGaitDrive. Prologue formation members use their own movement instead.
function needsRun(actor, inp, view) {
  const sets = spawnSets(inp.register.spawners, inp.table, inp.enemies).filter((s) => s.kinds.includes(actor.id));
  const prologue = inp.table('prologue_stage');
  if (sets.some((s) => s.id === 'prologue')) {
    if (actor.id === 'patrol_cop' && prologue?.arrival?.retreat_mps > view.patrol.RUN_MPS) return true;
    if (actor.id === 'swat' && prologue?.command?.rifle_bound_mps > view.swatRunSpeed) return true;
  }
  const squad = sets.some((s) => s.rule === 'roster' || ['arena_pit', 'arena_pit_full'].includes(s.id));
  return squad && inp.table('enemies')?.squad?.gait !== 'legacy' && !inp.enemyWeapons?.[actor.weapon]?.melee
    && !['war_machine', 'shield_robot'].includes(actor.id) && !['turret_gun', 'rocket'].includes(actor.weapon);
}

function sheets(kind, _reg, inp) {
  const actor = enemyRow(kind, inp);
  const card = inp.table('cast_cards')?.archetypes?.[kind];
  const rig = !card?.enabled && Object.hasOwn(COP_HEAD, kind);
  if (!actor || (!rig && (!card?.enabled || (actor.body === 'robot' && !ROBOT_VIEWS.includes(kind))))) {
    return fail('no equipped sheet view', CARD_TABLE);
  }
  const view = viewSelectors(inp);
  const mobile = actor.speed_mps > 0;
  const travel = mobile && needsRun(actor, inp, view);
  const missing = [];
  const checked = new Set();
  for (const pitch of PITCHES) {
    let roles;
    if (rig) {
      roles = rigSheets(kind, pitch, view, mobile, travel);
    } else {
      const row = card[pitch] ?? {};
      const { walk, run } = cardWalk(kind, row.armed_walk, view.anchors);
      const names = { ...(mobile && { walk }), ...(travel && { run }), attack: row.attack,
        ...(kind === 'war_machine' && { stomp: row.stomp }), hit: row.hit, fall: row.fall };
      roles = Object.fromEntries(Object.entries(names).map(([role, file]) => [role, file && `${pitch}/${file}`]));
    }
    for (const [role, selection] of Object.entries(roles)) {
      checked.add(role);
      for (const path of Array.isArray(selection) ? selection : [selection]) {
        const [art, file] = (path || '').split('/');
        if (!file || !inp.art[art]?.has(file) || path !== `${art}/${file}`) {
          missing.push(`${role} ${pitch} (${path || 'unselected'})`);
        }
      }
    }
  }
  const evidence = rig ? `${CHARACTERS}/street_cop_walk.gd` : CARD_TABLE;
  return missing.length ? fail(`missing ${missing.join(', ')}`, evidence) : pass([...checked].join(', '), evidence);
}

function fatality(kind, _reg, inp) {
  const rows = inp.kills.filter((k) => k.variants && Object.hasOwn(k.variants, kind)).map((k) => k.id);
  return rows.length ? pass(rows.join(', '), KILLS) : fail('no signature_kills.json row names this kind in `variants`', KILLS);
}

function audio(kind, _reg, inp) {
  const weapon = enemyRow(kind, inp)?.weapon;
  if (inp.ownCueWeapons?.has(weapon)) return pass(`${weapon} has its own strike cue (NewFoeSound)`, NEW_FOE_SOUND);
  return inp.audioWeapons.has(weapon)
    ? pass(`${weapon} has its own shot cue`, STAGE_AUDIO)
    : fail(`${weapon}: no attack sound of its own (StageAudio.shot_cue)`, STAGE_AUDIO);
}

/** The kind's react-matrix cells: [{weapon, hit, reaction, death}]. */
export function matrixCells(kind, matrix) {
  return Object.entries(matrix ?? {}).filter(([k]) => k.split('/')[1] === kind)
    .map(([k, v]) => ({ weapon: k.split('/')[0], ...v }));
}

const reads = (score) => Number.isInteger(score) && score >= READ_MIN;

function hitReact(kind, _reg, _inp, ev) {
  if (!ev) return null;
  const cells = matrixCells(kind, ev.matrix);
  if (!cells.length) return fail('not in the react matrix', ev.matrixPath);
  const hit = cells.filter((c) => !reads(c.hit)).length;
  const react = cells.filter((c) => !reads(c.reaction)).length;
  return hit || react ? fail(`under ${READ_MIN} of ${cells.length}: hit ${hit}, reaction ${react}`, ev.matrixPath)
    : pass(`${cells.length} weapons: hit and reaction >= ${READ_MIN}`, ev.matrixPath);
}

function reactMatrix(kind, _reg, inp, ev) {
  if (!ev) return null;
  if (!ev.matrix) return fail('no react matrix file', ev.matrixPath);
  const weapons = [...new Set(Object.keys(ev.matrix).map((k) => k.split('/')[0]))];
  const cells = matrixCells(kind, ev.matrix);
  const scored = cells.filter((c) => [c.hit, c.reaction, c.death].every(Number.isInteger)).length;
  return scored === weapons.length ? pass(`${scored} of ${weapons.length} weapons scored`, ev.matrixPath)
    : fail(`${scored} of ${weapons.length} weapons scored`, ev.matrixPath);
}

/** The robot type deaths the game plays (n36 routes R1): `project/data/tables/robot_deaths.json`
 *  `deaths`, read by RobotDeathTable at runtime. A type with no row keeps the power-down. */
export const ROBOT_DEATHS = 'project/data/tables/robot_deaths.json';

/** The types robot_deaths.json declares a death for (only known damage types count); with `kind`,
 *  also that boss's own rows (`bosses.<kind>.deaths`, n36 routes2 W2: the war machine's overload). */
export function robotDeathTypes(inp, kind) {
  const table = inp.table?.('robot_deaths');
  const rows = { ...(table?.deaths ?? {}), ...(table?.bosses?.[kind]?.deaths ?? {}) };
  return Object.keys(rows).filter((t) => inp.types.all.includes(t) && rows[t]?.death);
}

/** The damage types a death route exists for on this kind: signature kills (a human takes every
 *  row but the robot shutdowns; a robot only rows that name it in `variants`), a robot's type
 *  deaths (robot_deaths.json), plus the register row's hand-attested `death_routes`. */
export function routeTypes(kind, reg, inp) {
  const body = enemyRow(kind, inp)?.body;
  const human = body === 'human';
  const out = new Set(Object.keys(reg.death_routes ?? {}));
  if (body === 'robot') for (const t of robotDeathTypes(inp, kind)) out.add(t);
  for (const k of inp.kills) {
    const named = k.variants && Object.hasOwn(k.variants, kind);
    if (!(named || (human && k.style !== 'shutdown'))) continue;
    for (const w of [k.weapon, ...(k.also_weapons ?? [])]) if (inp.types.typeOf(w)) out.add(inp.types.typeOf(w));
  }
  return out;
}

function deathsByType(kind, reg, inp, ev) {
  if (!ev) return null;
  const cells = matrixCells(kind, ev.matrix);
  if (!cells.length) return fail('not in the react matrix', ev.matrixPath);
  const routes = routeTypes(kind, reg, inp);
  const measured = inp.types.all.filter((t) => cells.some((c) => inp.types.typeOf(c.weapon) === t));
  const missing = [];
  for (const t of measured) {
    const best = Math.max(...cells.filter((c) => inp.types.typeOf(c.weapon) === t).map((c) => c.death ?? -1));
    if (!routes.has(t)) missing.push(`${t} (no route)`);
    else if (best < READ_MIN) missing.push(`${t} (death reads ${best})`);
  }
  const unmeasured = inp.types.all.filter((t) => !measured.includes(t) && inp.types.dealt.has(t));
  for (const t of unmeasured) missing.push(`${t} (no matrix weapon)`);
  const ok = measured.length - missing.filter((m) => !/no matrix/.test(m)).length;
  return missing.length ? fail(`${ok} of ${measured.length + unmeasured.length} types; missing ${missing.join(', ')}`, ev.matrixPath)
    : pass(`${measured.length} types: ${measured.join(', ')}`, ev.matrixPath);
}

/** Judges (of a pack) who named `kind` right on at least one of its images or clips. */
export function judgesNaming(kind, pack) {
  const items = pack.key.filter((r) => r.kind === kind).map((r) => r.img ?? r.clip);
  if (!items.length) return null;
  let named = 0;
  for (const { answers } of pack.judges) {
    const said = Array.isArray(answers) ? Object.fromEntries(answers.map((a) => [a.clip ?? a.img, a.kind])) : answers;
    if (items.some((i) => said[i] === kind)) named += 1;
  }
  return named;
}

const judged = (label) => (kind, _reg, _inp, ev) => {
  if (!ev) return null;
  const pack = ev[label];
  if (!pack) return fail(`no ${label} pack`, undefined);
  const named = judgesNaming(kind, pack);
  if (named === null) return fail(`not in the ${label} pack`, pack.dir);
  const line = `${named} of ${pack.judges.length} judges named it`;
  const enough = pack.judges.length >= JUDGE_MIN;
  const share = JUDGE_SHARE[1] * named >= JUDGE_SHARE[0] * pack.judges.length;
  return enough && share ? pass(line, pack.dir) : fail(line, pack.dir);
};

function tells(kind, _reg, _inp, ev) {
  if (!ev) return null;
  if (!ev.tells) return fail('no tell stills file', ev.tellsPath);
  const shots = Object.entries(ev.tells.kinds ?? {}).filter(([, v]) => v.archetype === kind);
  if (!shots.length) return fail('not in tell_stills', ev.tellsPath);
  const bad = shots.filter(([, v]) => (v.diff?.idle_32_mid?.changed_px ?? 0) < TELL_MIN_PX || v.cells?.mid === v.cells?.idle);
  const px = shots.map(([l, v]) => `${l} ${v.diff?.idle_32_mid?.changed_px ?? 0} px`).join(', ');
  return bad.length ? fail(`no drawn tell: ${bad.map(([l]) => l).join(', ')} (${px})`, ev.tellsPath) : pass(px, ev.tellsPath);
}

function ttkBand(kind, _reg, inp, ev) {
  if (!ev) return null;
  if (!ev.ttk) return fail('no ttk.json', ev.ttkPath);
  const rows = (ev.ttk.rows ?? []).filter((r) => r.kind === kind && (r.face ?? 'front') === 'front');
  if (!rows.length) return fail('no front rows for this kind', ev.ttkPath);
  const byType = {};
  // A row without a median timed out: that weapon could not kill it, the worst result (never 0 s, which Math.min(null) would give).
  const secs = (r) => (typeof r.median_s === 'number' ? r.median_s : Infinity);
  for (const r of rows) byType[r.type] = Math.min(byType[r.type] ?? Infinity, secs(r));
  const types = Object.keys(byType);
  if (enemyRow(kind, inp)?.body !== 'robot') return pass(`${types.length} types measured`, ev.ttkPath);
  const best = Math.min(...Object.values(byType));
  const worst = Math.max(...Object.values(byType));
  const show = (v) => (Number.isFinite(v) ? `${v.toFixed(2)} s` : 'timeout');
  const line = `best ${show(best)} vs worst ${show(worst)} over ${types.length} types (bar /${TTK_SPREAD})`;
  const ok = types.length >= 2 && Number.isFinite(best) && best <= worst / TTK_SPREAD;
  return ok ? pass(line, ev.ttkPath) : fail(line, ev.ttkPath);
}

export const TABLE = { data, behaviour, sheets, fatality, audio };
export const EVIDENCE = {
  hit_react: hitReact, react_matrix: reactMatrix, deaths_by_type: deathsByType,
  silhouette: judged('silhouette'), dots: judged('dots'), tells, ttk_band: ttkBand,
};
export const HAND = ['facings', 'feet_scale'];

/** The computed result of `stage` for `kind` (null: hand stage, or evidence not loaded). */
export function compute(stage, kind, reg, inp, ev = null) {
  if (TABLE[stage]) return TABLE[stage](kind, reg, inp);
  if (EVIDENCE[stage]) return EVIDENCE[stage](kind, reg, inp, ev);
  return null;
}
