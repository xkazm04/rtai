// What `judge.mjs` reads about one lane, out of git objects only (no checkout, nothing written): its diff,
// what it touches, its switches, the smells in it and the tests it reaches. Tests: judge.test.mjs.
import { spawnSync } from 'node:child_process';
import { changedFlags } from '../flags/diff.mjs';
import { mergeTree, sequence } from '../merge/preview.mjs';
import { longFunctions } from '../style/check_gd.mjs';
import { buildReach, parseAutoloads, reachOf } from '../tests/reach_index.mjs';
import { mapScenarios } from '../tests/scenario_map.mjs';

export const REGISTRY = 'project/data/tables/launch_flags.json';
export const GUARD = 'project/tests/support/state_guard.gd';
/** Reads every script and names no file, so no map finds it: always run. */
export const ALWAYS = 'test_crowd_readback';

/** What a run may not touch: quests (the owner's word, 30 December 2026; the run's `nogo.mjs`). */
export const QUEST = [/^project\/quests\//, /^project\/features\/(quest|missions|campaign)\//, /^project\/boot\/(prologue|collect_call)\//,
  /^project\/boot\/quest1/, /^project\/data\/.*(quest|prologue|collect_call|dialog|campaign|story)/i];
export const questFiles = (files) => files.filter((f) => QUEST.some((r) => r.test(f)));

/** The text of `path` at `ref`, or null. */
export const show = (git, ref, path) => { const r = git(['show', `${ref}:${path}`]); return r.status === 0 ? r.stdout : null; };

/** Where a lane is judged from: {base, tip, merged}. A lane the base holds already is judged against the
 *  first parent of the merge that brought its last commit in; `merged` is that merge. */
export function sides(git, base, lane) {
  const sha = (ref) => git(['rev-parse', '--verify', '-q', `${ref}^{commit}`]).stdout.trim();
  const [b, tip] = [sha(base), sha(lane)];
  if (!b || !tip) return { error: `git does not know ${!b ? base : lane}` };
  const holds = (c) => git(['merge-base', '--is-ancestor', tip, c]).status === 0;
  if (!holds(b)) return { base: b, tip, merged: null };
  let merge = null;
  for (const l of git(['log', '--first-parent', '--merges', '--format=%H %P', b]).stdout.split('\n').filter(Boolean)) {
    const [commit, first, ...others] = l.split(' ');
    if (others.includes(tip) || (holds(commit) && !holds(first))) { merge = { commit, first }; break; }
    if (!holds(commit)) break;
  }
  return merge ? { base: merge.first, tip, merged: merge.commit } : { error: `${lane} has nothing that ${base} does not have, and no merge brought it` };
}

/** The lane's diff against where it forked: [{file, added, removed, lines: [{n, text}], gone: [text]}]. */
export function parseDiff(text) {
  const files = [];
  let cur = null;
  let n = 0;
  let body = false;
  for (const l of text.split('\n')) {
    if (l.startsWith('diff --git ')) { cur = { file: l.replace(/^.* b\//, ''), added: 0, removed: 0, lines: [], gone: [] }; files.push(cur); body = false; continue; }
    if (!cur) continue;
    const hunk = /^@@ -\S+ \+(\d+)/.exec(l);
    if (hunk) { n = Number(hunk[1]); body = true; continue; }
    if (!body) { if (/^(---|\+\+\+) [ab]\//.test(l)) cur.file = l.slice(6).trim(); else if (l.startsWith('new file mode')) cur.fresh = true; continue; }
    if (l.startsWith('+')) { cur.added += 1; cur.lines.push({ n, text: l.slice(1) }); n += 1; }
    else if (l.startsWith('-')) { cur.removed += 1; cur.gone.push(l.slice(1)); }
  }
  return files;
}
export const diffOf = (git, base, tip) => parseDiff(git(['-c', 'core.quotepath=off', 'diff', '--no-color', '--no-ext-diff', '--no-renames', '-U0', `${base}...${tip}`]).stdout);

/** Files by folder, three levels deep, the most lines first: [{dir, files, added, removed}]. */
export function byFolder(diff) {
  const dirs = new Map();
  for (const f of diff) {
    const dir = f.file.split('/').slice(0, -1).slice(0, 3).join('/') || '(root)';
    const d = dirs.get(dir) ?? { dir, files: 0, added: 0, removed: 0 };
    d.files += 1; d.added += f.added; d.removed += f.removed;
    dirs.set(dir, d);
  }
  return [...dirs.values()].sort((a, b) => b.added + b.removed - a.added - a.removed);
}

/** What any lane may write beside what it owns: its report, a decision, its flag row, its debt lines. */
const common = (branch) => (f) => ['docs/decisions.md', REGISTRY, 'tools/debt/accepted.jsonl'].includes(f)
  || (f.startsWith('docs/night/') && f.split('/')[3] === branch);
/** The changed files outside `owns` (path beginnings, `*` allowed; a new test or a new
 *  file under project/dev/ is nobody's). */
export function outside(diff, owns, branch) {
  const res = owns.map((o) => new RegExp(`^${o.replace(/[.+?^${}()|[\]\\]/g, '\\$&').replace(/\*+/g, '.*')}`));
  return diff.filter((d) => !(d.fresh && /^project\/(tests|dev)\//.test(d.file))).map((d) => d.file).filter((f) => !common(branch)(f) && !res.some((r) => r.test(f)));
}

/** The paths a brief's **Owns:** line names, read roughly: the first sentence's backticks, `{a,b}` as `*`, a bare
 *  file name anywhere. */
export function ownsOf(brief) {
  const line = /\*\*Owns:\*\*(.*)/.exec(brief)?.[1].split(/\.\s/)[0] ?? '';
  return [...line.matchAll(/`([^`]+)`/g)].map((m) => m[1].replace(/\{[^}]*\}/g, '*')).filter((p) => /[/.*]/.test(p) && !p.startsWith('--')).map((p) => (p.includes('/') ? p : `*${p}`));
}

/** How the lane meets the base: {state: 'clean'|'rows'|'CONFLICT', files, tree}. `rows`: git stops, and
 *  `night.mjs merge` settles it (tables row by row, the baseline). */
export function meets(git, base, tip) {
  const m = mergeTree(git, base, tip);
  if (m.error) return { state: 'CONFLICT', files: [m.error], tree: tip };
  if (!m.files.length) return { state: 'clean', files: [], tree: m.tree };
  const s = sequence(git, base, [tip]);
  const code = s.error ? [s.error] : s.steps[0].code;
  return code.length ? { state: 'CONFLICT', files: code, tree: tip } : { state: 'rows', files: m.files, tree: tip };
}

const rowsAt = (git, ref) => { try { return JSON.parse(show(git, ref, REGISTRY) ?? '{}').flags ?? {}; } catch { return null; } };

/** The lane's switches: {rows: [{flag, kind, default, sim, was}], expected, problems}. `tree` is the merged tree. */
export function switches(git, { fork, tip, tree, branch, night, diff }) {
  const now = rowsAt(git, tip);
  const problems = [];
  if (!now) return { rows: [], expected: null, problems: [`${REGISTRY} does not parse`] };
  const list = Object.values(now);
  const old = new Map(Object.values(rowsAt(git, fork) ?? {}).map((r) => [r.flag, r]));
  const changed = changedFlags(show(git, fork, REGISTRY), show(git, tip, REGISTRY)) ?? [];
  const expected = `--${branch.slice(night.length + 1)}-${night}`;
  const rows = list.filter((r) => changed.includes(r.flag) || r.lane === branch || r.flag === expected)
    .map((r) => ({ flag: r.flag, kind: r.kind, default: r.default, sim: r.sim === true, was: old.get(r.flag) ?? null, changed: changed.includes(r.flag) }));
  for (const f of changed) if (!list.some((r) => r.flag === f)) problems.push(`${f}: its row was removed`);
  for (const r of rows.filter((x) => x.changed && x.default === 'on')) {
    if (r.kind === 'experiment') problems.push(`${r.flag}: an experiment with default on: the night's umbrella ignores that default`);
    if (r.was?.default !== 'on') problems.push(`${r.flag}: on in a normal launch by this lane`);
  }
  const known = new Set(list.map((r) => r.flag));
  const read = new Set(diff.filter((f) => /^project\/(boot|core|features)\/.*\.gd$/.test(f.file)).flatMap((f) => f.lines.flatMap((l) => [...l.text.matchAll(/"(--[a-z0-9-]+-n\d+)"/g)].map((m) => m[1]))));
  for (const f of read) if (!known.has(f)) problems.push(`${f}: read in the code, and it has no row`);
  problems.push(...guardMissing(Object.values(rowsAt(git, tree) ?? {}), show(git, tree, GUARD)).map((f) => `${f}: default on and sim, not in comparison_flags of ${GUARD}`));
  return { rows, expected, problems };
}

/** Default-on `sim` rows named after a night that the comparison profile's list does not hold. Older rows
 *  (`--claw-graze`) are not written out by the profile and do not belong there. */
export function guardMissing(rows, guard) {
  if (guard === null) return [];
  const held = new Set([...guard.matchAll(/"(--[a-z0-9-]+)=off"/g)].map((m) => m[1]));
  return rows.filter((r) => /-n\d+$/.test(r.flag) && r.default === 'on' && r.sim === true && !held.has(r.flag)).map((r) => r.flag).sort();
}

const TUNED = /health|(^|_)hp(_|$)|damage|(^|_)dmg|cooldown/i;
/** Every number of a table by its path; a list's rows by their id. */
function numbers(v, path = [], out = new Map()) {
  if (typeof v === 'number') out.set(path.join('.'), v);
  else if (Array.isArray(v)) v.forEach((x, i) => numbers(x, [...path, x?.id ?? i], out));
  else if (v && typeof v === 'object') for (const [k, x] of Object.entries(v)) numbers(x, [...path, k], out);
  return out;
}
/** Numbers of health, damage or cooldown a data table changed: ['weapons.pistol.damage 4 -> 5']. */
export function tunedNumbers(before, after) {
  let a; let b;
  try { a = numbers(JSON.parse(before)); b = numbers(JSON.parse(after)); } catch { return []; }
  return [...a].filter(([k, v]) => TUNED.test(k) && b.get(k) !== v).map(([k, v]) => `${k} ${v} -> ${b.get(k) ?? 'gone'}`);
}

/** A script line without its strings and its comment (`"a # b"` keeps its quotes, loses its inside). */
export const bare = (line) => line.replace(/"(?:\\.|[^"\\])*"|'(?:\\.|[^'\\])*'/g, '""').replace(/#.*$/, '');
/** Calls that only ask: an assert may hold them. */
const ASKS = /^(is|has|can|get|find|count|size|length|len|abs|min|max|mini|maxi|minf|maxf|clamp|contains|begins_with|ends_with|exists|equals|str|int|float|bool|typeof|assert|not|and|or|in|if|else|[A-Z]\w*)$|^(is|has|can|get|find)_/;
/** The names an `assert(...)` calls that may do work, or 'an assignment'; null when it only asks. */
export function workIn(argument) {
  if (/(^|[^=!<>])=($|[^=])/.test(argument)) return 'an assignment';
  const calls = [...argument.matchAll(/([A-Za-z_]\w*)\s*\(/g)].map((m) => m[1]).filter((c) => !ASKS.test(c));
  return calls.length ? `${[...new Set(calls)].join(', ')}()` : null;
}
/** The argument of the assert that opens in lines[at], over as many lines as its brackets take. */
function assertBody(lines, at) {
  let text = '';
  for (let i = at; i < Math.min(lines.length, at + 12); i++) {
    text += `${i > at ? ' ' : ''}${bare(lines[i])}`;
    const from = text.search(/\bassert\s*\(/);
    let depth = 0;
    for (let k = text.indexOf('(', from); k < text.length; k++) {
      depth += text[k] === '(' ? 1 : text[k] === ')' ? -1 : 0;
      if (!depth) return text.slice(text.indexOf('(', from) + 1, k);
    }
  }
  return text;
}

const RANDOM = /(?<![\w.])(randf|randi|randf_range|randi_range|randfn|seed|randomize)\s*\(|\.(shuffle|pick_random)\s*\(/;
/** Smells of one changed file: [{line, what}]. `before` and `after` are its whole texts. */
export function smellsOf(f, before, after) {
  const out = [];
  if (f.file.endsWith('.json') && f.file.startsWith('project/data/') && before && after) {
    for (const what of tunedNumbers(before, after)) {
      const key = what.split(' ')[0].split('.').at(-1);
      out.push({ line: f.lines.find((l) => l.text.includes(`"${key}"`))?.n ?? 1, what: `number changed: ${what}` });
    }
  }
  if (!f.file.endsWith('.gd') || after === null) return out;
  const lines = after.split(/\r?\n/);
  for (const { n, text } of f.lines) {
    const code = bare(text);
    if (/\bprint\s*\(/.test(code)) out.push({ line: n, what: 'print(' });
    const r = RANDOM.exec(code);
    if (r) out.push({ line: n, what: `global random: ${r[1] ?? r[2]}(` });
    const work = /\bassert\s*\(/.test(code) ? workIn(assertBody(lines, n - 1)) : null;
    if (work) out.push({ line: n, what: `work inside assert: ${work}` });
  }
  const was = new Map(longFunctions((before ?? '').split(/\r?\n/)).map((x) => [x.name, x.lines]));
  for (const x of longFunctions(lines)) {
    if (was.get(x.name) === x.lines) continue;
    const at = lines.findIndex((l) => new RegExp(`^\\s*(static\\s+)?func ${x.name}\\b`).test(l));
    out.push({ line: at + 1, what: `func ${x.name}: ${x.lines} lines${was.has(x.name) ? ` (was ${was.get(x.name)})` : ''}` });
  }
  return out;
}
/** Every smell of a diff: [{file, line, what}], quest paths first. */
export function smells(git, diff, fork, tip) {
  const quest = questFiles(diff.map((f) => f.file)).map((file) => ({ file, line: 1, what: 'QUEST path touched' }));
  const code = diff.filter((f) => /^project\/.*\.(gd|json)$/.test(f.file) && !f.file.startsWith('project/addons/') && f.file !== REGISTRY);
  return [...quest, ...code.flatMap((f) => smellsOf(f, show(git, fork, f.file), show(git, tip, f.file)).map((s) => ({ file: f.file, ...s })))];
}

const SOURCE = /^project\/(boot|core|features|dev|data\/tables)\/.*\.(gd|tscn|tres|gdshader|json)$/;
const TEST = /^project\/tests\/(unit|integration)\/(?:.*\/)?test_[^/]*\.gd$/;
const SCENARIO = /^project\/tests\/scenarios\/scenario_[^/]+\.gd$/;
/** The texts of the files of `tree` that `keep` takes, by path under project/, in one git call. */
export function treeTexts(cwd, tree, keep) {
  const opts = { cwd, windowsHide: true, maxBuffer: 1 << 29 };
  const list = String(spawnSync('git', ['-c', 'core.quotepath=off', 'ls-tree', '-r', tree, '--', 'project'], opts).stdout).split('\n')
    .map((l) => /^\d+ blob ([0-9a-f]+)\t(.+)$/.exec(l)).filter((m) => m && keep(m[2]));
  const blob = spawnSync('git', ['cat-file', '--batch'], { ...opts, input: list.map((m) => `${m[1]}\n`).join('') }).stdout;
  const out = {};
  let at = 0;
  for (const [, , path] of list) {
    const end = blob.indexOf(10, at);
    const size = Number(blob.toString('latin1', at, end).split(' ')[2]);
    out[path.slice('project/'.length)] = blob.toString('utf8', end + 1, end + 1 + size);
    at = end + 1 + size + 1;
  }
  return out;
}

/** The tests a change reaches on `tree`: {unit: {full, near, names}, scenarios: {full, names, notes}}. `near` are the
 *  changed tests and those that name a changed file or its class; `names` also those one file further (a change to
 *  a boss reaches 500 that way, through fighter.gd). The rules are test_map.mjs's and scenario_map.mjs's; only their
 *  index is read out of git, so a cleaned lane can be asked too. */
export function reached(cwd, tree, files, flags) {
  const texts = treeTexts(cwd, tree, (p) => SOURCE.test(p) || TEST.test(p) || SCENARIO.test(p) || p === 'project/project.godot');
  const pick = (re) => Object.fromEntries(Object.entries(texts).filter(([p]) => re.test(`project/${p}`)));
  const reach = buildReach({ sources: pick(SOURCE), autoloads: parseAutoloads(texts['project.godot'] ?? '') });
  const classNames = (local) => [...(texts[local] ?? '').matchAll(/^class_name\s+(\w+)/gm)].map((m) => m[1]);
  const unit = reachOf(files, { tests: pick(TEST), classNames, reach, changedFlags: flags });
  const scen = mapScenarios(files, { tests: pick(SCENARIO), classNames, reach, changedFlags: flags });
  const always = Object.keys(texts).some((p) => p.endsWith(`/${ALWAYS}.gd`)) ? [ALWAYS] : [];
  const stems = (tests) => [...new Set([...tests.map((t) => t.split('/').pop().replace(/\.gd$/, '')), ...always])];
  const all = Object.keys(unit.reached);
  return { unit: { full: unit.full, names: stems(all), near: stems(all.filter((t) => unit.reached[t].some((chain) => chain.length <= 2))) }, scenarios: scen };
}
