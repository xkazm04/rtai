// A three-way merge for the data tables, by key instead of by line (n39). Every lane of a night adds
// its row to `project/data/tables/launch_flags.json`; two rows added into the same gap of the sorted
// file are a textual conflict for git and no conflict at all for the table. Objects merge key by key,
// recursively; an array or a scalar is one value. A key both sides set to different values (or one side
// changed and the other removed) is a real conflict and is named by its path: nothing is guessed.
// The result is canonical JSON (tools/lib/canonical_json.mjs), the form lint requires of every table.
import { canonicalJson } from '../lib/canonical_json.mjs';

/** The files this merge may settle: the game's data tables. */
export const isTable = (path) => /^project\/data\/tables\/[^/]+\.json$/.test(path);

const isObject = (v) => v !== null && typeof v === 'object' && !Array.isArray(v);
const same = (a, b) => JSON.stringify(sortDeep(a)) === JSON.stringify(sortDeep(b));
function sortDeep(v) {
  if (Array.isArray(v)) return v.map(sortDeep);
  if (isObject(v)) return Object.fromEntries(Object.keys(v).sort().map((k) => [k, sortDeep(v[k])]));
  return v;
}
const NONE = Symbol('absent');

/** {value, conflicts}: `conflicts` are the dotted paths both sides changed differently. NONE = the key is absent. */
function merge(base, ours, theirs, path, conflicts) {
  if (ours === NONE && theirs === NONE) return NONE;
  if (ours !== NONE && theirs !== NONE && same(ours, theirs)) return ours;
  if (base !== NONE && ours !== NONE && same(base, ours)) return theirs; // only theirs changed (or removed) it
  if (base !== NONE && theirs !== NONE && same(base, theirs)) return ours;
  if (isObject(ours) && isObject(theirs)) {
    const b = isObject(base) ? base : {};
    const out = {};
    for (const k of new Set([...Object.keys(b), ...Object.keys(ours), ...Object.keys(theirs)])) {
      const pick = (o) => (Object.prototype.hasOwnProperty.call(o, k) ? o[k] : NONE);
      const v = merge(pick(b), pick(ours), pick(theirs), path ? `${path}.${k}` : k, conflicts);
      if (v !== NONE) out[k] = v;
    }
    return out;
  }
  if (base === NONE && ours === NONE) return theirs; // added by theirs only
  if (base === NONE && theirs === NONE) return ours;
  conflicts.push(path || '(the whole file)');
  return ours;
}

/** Three parsed values -> {value, conflicts}. `base` may be undefined (the file is new on both sides). */
export function merge3(base, ours, theirs) {
  const conflicts = [];
  const value = merge(base === undefined ? NONE : base, ours, theirs, '', conflicts);
  return { value, conflicts };
}

/** Three file texts -> {text, conflicts} or {error}. `baseText` null = no common ancestor of the file. */
export function mergeTexts(baseText, oursText, theirsText) {
  let sides;
  try { sides = [baseText === null ? undefined : JSON.parse(baseText), JSON.parse(oursText), JSON.parse(theirsText)]; }
  catch (e) { return { error: `a side is not JSON (${e.message})` }; }
  const r = merge3(...sides);
  return { text: canonicalJson(r.value), conflicts: r.conflicts };
}
