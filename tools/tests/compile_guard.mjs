// The compile guard of `run_unit --changed` (09 CH-08): `--changed` runs only the unit tests a change
// reaches and skips `load_all`, so a dev/ probe that names a constant or class a shipped change renamed only
// broke at the gate (n33: flash_take.gd, move_shape.gd). The guard lists the dev/ scripts that name a changed
// script's class_name or res:// path, and run_unit load-checks exactly those through
// `tests/load_all.gd -- --only=<list>`.
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { PROJECT, rel, walk } from '../lib/repo.mjs';

const escapeRe = (s) => s.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');

/** Pure. changed: repo-relative paths; dev: {res path: text}; classOf(local) -> [class names].
 *  The res:// dev scripts naming a changed path or class, sorted (a changed dev script itself included). */
export function guardList(changed, dev, classOf) {
  const local = changed.filter((p) => p.startsWith('project/') && /\.(gd|tscn|tres|json)$/.test(p)).map((p) => p.slice(8));
  const paths = local.map((p) => `res://${p}`);
  const names = local.filter((p) => p.endsWith('.gd')).flatMap((p) => classOf(p));
  const re = names.length ? new RegExp(`\\b(${names.map(escapeRe).join('|')})\\b`) : null;
  const out = new Set(paths.filter((p) => p in dev));
  for (const [res, text] of Object.entries(dev)) {
    if (paths.some((p) => text.includes(p)) || (re && re.test(text))) out.add(res);
  }
  return [...out].sort();
}

/** {res path: text} of every dev/ .gd and .tscn. */
export function devSources(project = PROJECT) {
  return Object.fromEntries(walk(join(project, 'dev'), (n) => /\.(gd|tscn)$/.test(n))
    .map((f) => [`res://${rel(f).slice('project/'.length)}`, readFileSync(f, 'utf8')]));
}
