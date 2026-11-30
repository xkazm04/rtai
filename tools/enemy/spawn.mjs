// Which kinds each wave table can spawn. The register's `spawners` name the tables: `rule: roster`
// is the gauntlet composer (GauntletComposer._init: every enemies.json row but `roster_exclude`,
// tier from the row or the table's `tier_map`, kept when 1 <= tier <= tier_unlock_wave.size());
// otherwise `path` walks the table: `a.b[]` = every item of array b, `*` = every value of an object.

/** The string values at `path` in `doc` ("curves.*[].groups[].arch"). */
export function pick(doc, path) {
  let nodes = [doc];
  for (const raw of path.split('.')) {
    const each = raw.endsWith('[]');
    const key = each ? raw.slice(0, -2) : raw;
    const next = [];
    for (const n of nodes) {
      if (!n || typeof n !== 'object') continue;
      const vals = key === '*' ? Object.values(n) : [n[key]];
      for (const v of vals) {
        if (v === undefined) continue;
        if (each) next.push(...(Array.isArray(v) ? v : []));
        else next.push(v);
      }
    }
    nodes = next;
  }
  return nodes.filter((n) => typeof n === 'string');
}

/** The gauntlet composer's roster (see the header). */
export function gauntletRoster(rules, enemies) {
  const exclude = rules.roster_exclude ?? [];
  const unlocks = (rules.tier_unlock_wave ?? []).length;
  return enemies.filter((r) => !exclude.includes(r.id)).filter((r) => {
    const tier = r.tier ?? rules.tier_map?.[r.id];
    return Number.isInteger(tier) && tier >= 1 && tier <= unlocks;
  }).map((r) => r.id);
}

/** [{id, table, kinds: [...]}] for every spawner; a spawner whose table is missing gets `error`. */
export function spawnSets(spawners, table, enemies) {
  return spawners.map((s) => {
    const doc = table(s.table);
    if (!doc) return { ...s, kinds: [], error: `table ${s.table} missing` };
    const kinds = s.rule === 'roster' ? gauntletRoster(doc, enemies) : pick(doc, s.path);
    return { ...s, kinds: [...new Set(kinds)].sort() };
  });
}
