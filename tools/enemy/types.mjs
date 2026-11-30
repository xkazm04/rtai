// Damage types as the game resolves them (n35 contract, `DamageTypes` in
// project/features/combat/damage/damage_types.gd): a weapon row's own `damage_type` in the weapon
// tables wins, then the provisional MAP in damage_types.gd, then the register's `route_types`
// (death-route ids that are not weapons, such as `burn` or `electric_shutdown`). Untyped = ''.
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

/** Every {id, damage_type} row found anywhere in a parsed table. */
export function tableTypes(doc, out = {}) {
  if (Array.isArray(doc)) {
    for (const v of doc) tableTypes(v, out);
  } else if (doc && typeof doc === 'object') {
    if (typeof doc.id === 'string' && typeof doc.damage_type === 'string') out[doc.id] = doc.damage_type;
    for (const v of Object.values(doc)) tableTypes(v, out);
  }
  return out;
}

/** The resolver: {all, typeOf(id), dealt: Set of types some weapon deals}. */
export function loadTypes(root, routeTypes = {}) {
  const gdPath = join(root, TYPES_GD);
  const gd = existsSync(gdPath) ? parseTypesGd(readFileSync(gdPath, 'utf8')) : { all: [], map: {} };
  const fromTables = {};
  for (const name of WEAPON_TABLES) {
    const p = join(root, 'project', 'data', 'tables', `${name}.json`);
    if (existsSync(p)) tableTypes(JSON.parse(readFileSync(p, 'utf8')), fromTables);
  }
  const weapons = { ...gd.map, ...fromTables };
  const typeOf = (id) => weapons[id] ?? routeTypes[id] ?? '';
  const dealt = new Set(Object.values(weapons).filter((t) => gd.all.includes(t)));
  return { all: gd.all, typeOf, dealt };
}
