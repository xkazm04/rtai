// Damage types as the game resolves them (n35 contract, `DamageTypes` in
// project/features/combat/damage/damage_types.gd): a weapon row's own `damage_type` in the weapon
// tables (read as DamageTypes.read_tables does) wins over the director stub's MAP (gone once lane
// types lands); ids that are no weapon row resolve through damage_types.gd ALIASES and then the
// register's `route_types` (death-route ids such as `electric_shutdown`). Untyped = ''.
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

export const TYPES_GD = 'project/features/combat/damage/damage_types.gd';
/** Tables whose rows may carry `damage_type` (lane types T1). */
export const WEAPON_TABLES = ['weapons', 'melee_weapons', 'rivet_melee', 'combat'];

/** {consts: {PIERCE: 'pierce'}, all: ['pierce', ...], map: {pistol: 'pierce'}} from the GDScript source. */
export function parseTypesGd(src) {
  const consts = {};
  for (const m of src.matchAll(/^const\s+([A-Z_]+)\s*:\s*StringName\s*=\s*&"([a-z_]*)"/gm)) consts[m[1]] = m[2];
  const allBody = /^const\s+ALL\s*:[^=]*=\s*\[([^\]]*)\]/m.exec(src)?.[1] ?? '';
  const all = allBody.split(',').map((s) => s.trim()).filter(Boolean).map((n) => consts[n] ?? n);
  const map = {};
  const mapBody = /^const\s+MAP\s*:[^=]*=\s*\{([\s\S]*?)^\}/m.exec(src)?.[1] ?? '';
  for (const m of mapBody.matchAll(/&"([\w-]+)"\s*:\s*([A-Z_]+)/g)) map[m[1]] = consts[m[2]] ?? '';
  return { consts, all, map };
}

/** Typed weapon ids the way DamageTypes.read_tables reads them (lane types T1): combat.json
 *  `weapons` keys, rivet_melee.json `claw` (claw) and `shock` (claw_shock), melee_weapons.json
 *  `weapons` keys, weapons.json `weapons[].id` (wins for an id in two). `docs` = {name: parsed}. */
export function tableTypes(docs, shockId = 'claw_shock') {
  const out = {};
  const put = (id, row) => { if (id && typeof row?.damage_type === 'string') out[id] = row.damage_type; };
  for (const [id, row] of Object.entries(docs.combat?.weapons ?? {})) put(id, row);
  put('claw', docs.rivet_melee?.claw);
  put(shockId, docs.rivet_melee?.shock);
  for (const [id, row] of Object.entries(docs.melee_weapons?.weapons ?? {})) put(id, row);
  for (const row of Array.isArray(docs.weapons?.weapons) ? docs.weapons.weapons : []) put(row?.id, row);
  return out;
}

/** ALIASES (hit ids that are no weapon row, e.g. burn) and SHOCK_ID from damage_types.gd. */
export function parseAliases(src, consts) {
  const body = /^const\s+ALIASES\s*:[^=]*=\s*\{([^}]*)\}/m.exec(src)?.[1] ?? '';
  const aliases = {};
  for (const m of body.matchAll(/&"([\w-]+)"\s*:\s*([A-Z_]+)/g)) aliases[m[1]] = consts[m[2]] ?? '';
  const shock = /^const\s+SHOCK_ID\s*:[^=]*=\s*&"([\w-]+)"/m.exec(src)?.[1] ?? 'claw_shock';
  return { aliases, shock };
}

/** The resolver: {all, typeOf(id), dealt: Set of types some weapon deals}. */
export function loadTypes(root, registerRoutes = {}) {
  const gdPath = join(root, TYPES_GD);
  const src = existsSync(gdPath) ? readFileSync(gdPath, 'utf8') : '';
  const gd = parseTypesGd(src);
  const { aliases, shock } = parseAliases(src, gd.consts);
  const docs = {};
  for (const name of WEAPON_TABLES) {
    const p = join(root, 'project', 'data', 'tables', `${name}.json`);
    if (existsSync(p)) docs[name] = JSON.parse(readFileSync(p, 'utf8'));
  }
  const known = (t) => gd.all.includes(t);
  const fromTables = Object.fromEntries(Object.entries(tableTypes(docs, shock)).filter(([, t]) => known(t)));
  const weapons = { ...gd.map, ...fromTables };
  const routes = { ...registerRoutes, ...aliases };
  const typeOf = (id) => weapons[id] ?? routes[id] ?? '';
  const dealt = new Set(Object.values(weapons).filter((t) => gd.all.includes(t)));
  return { all: gd.all, typeOf, dealt };
}
