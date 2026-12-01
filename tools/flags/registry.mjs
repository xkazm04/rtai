// The launch-flag registry as the Node tools read it (09 CH-01, FP-1): project/data/tables/launch_flags.json,
// one row per flag a game scene or shipped script reads. The game reads the same table through
// project/core/flags/flag_registry.gd; LaunchArgs accepts exactly the live rows (and family prefixes).
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT } from '../lib/repo.mjs';

export const TABLE_REL = 'project/data/tables/launch_flags.json';
export const SCHEMA_ID = 'gtai.launch_flags/1';

/** The row id of a flag: `--riot-tell` -> `riot_tell`. */
export const idOf = (flag) => flag.replace(/^--/, '').replace(/-+$/, '').replace(/-/g, '_');

/** {rows, live: Set<flag>, families: [prefix], retired: Map<flag,row>, error?} from `projectDir`. A missing
 *  or unreadable table is an empty registry with `error` set (callers decide whether that is fatal). */
export function readRegistry(projectDir = PROJECT) {
  const path = join(projectDir, 'data', 'tables', 'launch_flags.json');
  const empty = { rows: {}, live: new Set(), families: [], retired: new Map() };
  if (!existsSync(path)) return { ...empty, error: `${TABLE_REL}: missing` };
  let table;
  try {
    table = JSON.parse(readFileSync(path, 'utf8'));
  } catch (e) {
    return { ...empty, error: `${TABLE_REL}: ${e.message}` };
  }
  if (table?.schema !== SCHEMA_ID || typeof table.flags !== 'object') return { ...empty, error: `${TABLE_REL}: not ${SCHEMA_ID}` };
  const reg = { ...empty, rows: table.flags };
  for (const row of Object.values(table.flags)) {
    if (row.status === 'retired') reg.retired.set(row.flag, row);
    else if (row.family) reg.families.push(row.flag);
    else reg.live.add(row.flag);
  }
  return reg;
}

/** True when `flag` (no `=value`) is a live row or starts with a live family prefix. */
export const isKnown = (reg, flag) => reg.live.has(flag) || reg.families.some((p) => flag.startsWith(p) && flag.length > p.length);
