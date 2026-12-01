// The stages the register computes. Each takes (kind id, register row, inputs) and returns
// {state: 'pass'|'fail', detail, evidence} or null when it cannot judge (a hand stage, or evidence
// not loaded). TABLE stages read code and data only (lint runs them); EVIDENCE stages read judged
// evidence (register.mjs runs them); HAND stages are recorded by a person.
import { ART, ENEMIES, KILLS, STAGE_AUDIO } from './sources.mjs';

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
  return sig ? pass(`signature ${sig.kind}`, ENEMIES) : fail('no movement signature (enemies.json `signature`)', ENEMIES);
}

/** The sheet roles a kind needs, as [role, pitches, test(file name)]. */
export function sheetRoles(art, mobile) {
  const own = (n) => n.startsWith(`${art}_`);
  const roles = [
    ['attack', ['p70', 'p55'], (n) => n === `${art}_attack.png`],
    ['hit', ['p70'], (n) => own(n) && n.endsWith('hit.png')],
    ['fall', ['p70', 'p55'], (n) => own(n) && n.endsWith('fall.png')],
  ];
  if (!mobile) return roles;
  return [
    ['walk', ['p70', 'p55'], (n) => [`${art}_planted8_armed_walk.png`, `${art}_armed_walk.png`, `${art}_walk.png`].includes(n)],
    ['run', ['p70', 'p55'], (n) => own(n) && n.endsWith('run.png')],
    ...roles,
  ];
}

function sheets(kind, reg, inp) {
  if (!reg.art) return fail('no `art` sheet prefix in the register row', ART);
  const mobile = (enemyRow(kind, inp)?.speed_mps ?? 0) > 0;
  const missing = [];
  for (const [role, pitches, test] of sheetRoles(reg.art, mobile)) {
    const absent = pitches.filter((p) => ![...inp.art[p]].some(test));
    if (absent.length) missing.push(`${role} ${absent.join('/')}`);
  }
  const roles = sheetRoles(reg.art, mobile).map((r) => r[0]).join(', ');
  return missing.length ? fail(`missing ${missing.join(', ')}`, `${ART}/{p70,p55}/${reg.art}_*`) : pass(roles, `${ART}/{p70,p55}/${reg.art}_*`);
}

function fatality(kind, _reg, inp) {
  const rows = inp.kills.filter((k) => k.variants && Object.hasOwn(k.variants, kind)).map((k) => k.id);
  return rows.length ? pass(rows.join(', '), KILLS) : fail('no signature_kills.json row names this kind in `variants`', KILLS);
}

function audio(kind, _reg, inp) {
  const weapon = enemyRow(kind, inp)?.weapon;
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

/** The damage types a death route exists for on this kind: signature kills (a human takes every
 *  row but the robot shutdowns; a robot only rows that name it in `variants`), plus the register
 *  row's hand-attested `death_routes`. */
export function routeTypes(kind, reg, inp) {
  const human = enemyRow(kind, inp)?.body === 'human';
  const out = new Set(Object.keys(reg.death_routes ?? {}));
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
  for (const r of rows) byType[r.type] = Math.min(byType[r.type] ?? Infinity, r.median_s);
  const types = Object.keys(byType);
  if (enemyRow(kind, inp)?.body !== 'robot') return pass(`${types.length} types measured`, ev.ttkPath);
  const best = Math.min(...Object.values(byType));
  const worst = Math.max(...Object.values(byType));
  const line = `best ${best.toFixed(2)} s vs worst ${worst.toFixed(2)} s over ${types.length} types (bar /${TTK_SPREAD})`;
  return types.length >= 2 && best <= worst / TTK_SPREAD ? pass(line, ev.ttkPath) : fail(line, ev.ttkPath);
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
