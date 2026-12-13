#!/usr/bin/env node
// The lint job (TST-04 job 1): every check runs; exit 1 if any fails.
//   node tools/lint/lint.mjs [--json] [--timing] [--no-cache] [--no-tool-tests] [--scope=<file of staged paths>]   (--scope: tools/lint/scope.mjs)
// --no-tool-tests is for a caller that runs them itself, once (the night merge lints after every lane).
// gdformat and gdlint skip a file that passed with the same bytes, tool version and rc files
// (tools/lint/pass_cache.mjs, n39); --no-cache judges every file. The gates (runLint() from
// tools/evidence/run.mjs) never use the cache.
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { basename, dirname, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { PROJECT, ROOT, ownGdFiles, readJson, rel, run, walk } from '../lib/repo.mjs';
import { checkAll as styleChecks } from '../style/check_gd.mjs';
import { uidCheck } from '../style/uid_files.mjs';
import { launchFlagsCheck } from '../style/launch_flags.mjs';
import { flagRoutesCheck } from '../style/flag_routes.mjs';
import { check as constantsCheck } from '../gen_constants/gen.mjs';
import { validate } from '../lib/mini_schema.mjs';
import { check as layersCheck } from './layers.mjs';
import { check as debtCheck } from '../debt/debt.mjs';
import { lintCheck as enemyRegisterCheck } from '../enemy/register.mjs';
import { narrow, readScope, toolTestInputs } from './scope.mjs';
import { loadPlugins, runPlugins } from './plugins.mjs';
import { oneProcess, readTiers, split, toolTests } from '../tests/run_tools.mjs';
import { cacheDir, configKey, load, partition, rcBytes, save } from './pass_cache.mjs';
import * as toolStamp from './tool_test_stamp.mjs';

/** tools/lint/checks/*.mjs (CH-05): loaded once, run after the built-in checks. */
const PLUGINS = await loadPlugins();

// Windows caps a command line at 32767 chars and the gdtoolkit launchers fail silently past it
// (exit 1, no output: 810 files were 32633 chars), so file lists go in batches of FILE_BATCH.
const FILE_BATCH = 200;
/** Issue lines a check prints before the rest go to a file (failing test names are never capped). */
export const SHOWN = 40;

/** Every failing test of a `node --test` run, as `<file:line:col> <name>`, from the spec reporter's
 *  closing "failing tests:" section. On 2026-11-10 a 40-line cap hid which tool test failed on CI. */
export function failingTests(out) {
  const lines = String(out).split(/\r?\n/);
  const start = lines.findIndex((l) => /^✖ failing tests:/.test(l));
  if (start < 0) return [];
  const names = [];
  for (let i = start + 1; i < lines.length - 1; i++) {
    const at = /^test at (.+)$/.exec(lines[i]);
    const nm = at && /^✖ (.+?)(?: \([\d.]+m?s\))?$/.exec(lines[i + 1]);
    if (nm) names.push(`${at[1]} ${nm[1]}`);
  }
  return names;
}

/** The lines lint prints for one check: every failing test name, then at most SHOWN issue lines;
 *  past that, `spill(check)` writes them all to a file and the last line names it with the count. */
export function report(c, spill) {
  const lines = [];
  if (c.failing?.length) lines.push(`${c.failing.length} failing test(s):`, ...c.failing.map((f) => `  FAILED ${f}`));
  lines.push(...c.issues.slice(0, SHOWN));
  if (c.issues.length > SHOWN) lines.push(`... ${c.issues.length - SHOWN} more not shown: all ${c.issues.length} lines in ${spill(c)}`);
  return lines;
}

/** A green check's spill file from an earlier red run is removed: `build/lint/tool-tests.txt` kept listing
 *  four FAILED tests through three green lints (n39), and reads as a failure to whoever opens it. */
export function clearSpill(c, dir = join(ROOT, 'build', 'lint')) {
  if (c.ok) rmSync(join(dir, `${c.name}.txt`), { force: true });
}

const spillFile = (c) => {
  const dir = join(ROOT, 'build', 'lint');
  mkdirSync(dir, { recursive: true });
  const file = join(dir, `${c.name}.txt`);
  writeFileSync(file, `${[...(c.failing ?? []).map((f) => `FAILED ${f}`), ...c.issues].join('\n')}\n`, 'utf8');
  return rel(file);
};

const tool = (name, cmd, flags, files = null, env = null, onPass = null) => {
  const batches = [];
  for (let i = 0; files && i < files.length; i += FILE_BATCH) batches.push(files.slice(i, i + FILE_BATCH));
  const issues = [];
  const failing = [];
  let ok = true;
  for (const batch of files ? batches : [[]]) {
    const res = run(cmd, [...flags, ...batch], { cwd: ROOT, ...(env ? { env } : {}) });
    if (res.status === 0) { if (onPass) onPass(batch); continue; }
    ok = false;
    const out = res.out.split('\n').filter((l) => l.trim());
    issues.push(...(out.length ? out : [`${cmd} exit ${res.status} with no output`]));
    failing.push(...failingTests(res.out));
  }
  return { name, ok, issues, ...(failing.length ? { failing } : {}) };
};

let toolkit = null;
/** gdtoolkit's version line, asked once per run: a new version empties the pass cache. */
const toolkitVersion = () => (toolkit ??= run('gdlint', ['--version'], { cwd: ROOT }).out.trim());

/** `tool` for a check whose verdict on a file depends on that file alone: files that passed with the
 *  same bytes under the same version, flags and rc files are not judged again (pass_cache.mjs). */
export function cachedTool(name, cmd, flags, files, rc, { root = ROOT, dir = cacheDir(root), version = toolkitVersion, runTool = tool } = {}) {
  const config = configKey([name, cmd, flags, version(), ...rcBytes(root, rc)]);
  const passed = load(dir, name, config);
  const { todo, keys } = partition(files, passed, root);
  const before = passed.size;
  const r = runTool(name, cmd, flags, todo, null, (batch) => { for (const f of batch) if (keys.has(f)) passed.add(keys.get(f)); });
  if (passed.size !== before) save(dir, name, config, passed);
  return { ...r, cached: files.length - todo.length };
}

function jsonCanonical() {
  const files = [
    ...walk(join(PROJECT, 'data'), (n) => n.endsWith('.json')),
    ...walk(join(ROOT, 'steam'), (n) => n.endsWith('.json')),
    join(PROJECT, '.gutconfig.json'),
  ];
  const issues = [];
  for (const f of files) {
    const text = readFileSync(f, 'utf8');
    try {
      if (canonicalJson(JSON.parse(text)) !== text) issues.push(`${rel(f)}: not canonical (sorted keys, 2-space, LF)`);
    } catch (e) {
      issues.push(`${rel(f)}: ${e.message}`);
    }
  }
  return { name: 'json-canonical', ok: !issues.length, issues };
}

/** `signal name(a: int, b: StringName)` -> {name: 'a:int,b:StringName'} from events.gd. */
export function declaredSignals(src) {
  const out = {};
  for (const m of src.matchAll(/^signal\s+(\w+)\s*(?:\(([^)]*)\))?/gm)) {
    const params = (m[2] ?? '').split(',').map((p) => p.trim()).filter(Boolean);
    out[m[1]] = params.map((p) => p.replace(/\s+/g, '')).join(',');
  }
  return out;
}

function eventsRegistry() {
  const reg = readJson(join(PROJECT, 'data', 'schemas', 'events.json'));
  const declared = declaredSignals(readFileSync(join(PROJECT, 'core', 'events', 'events.gd'), 'utf8'));
  const issues = [];
  for (const s of Object.keys(declared)) {
    if (!reg.signals.some((r) => r.name === s)) issues.push(`signal ${s} missing from events.json`);
  }
  for (const sig of reg.signals) {
    const listed = sig.params.map((p) => `${p.name}:${p.type}`).join(',');
    if (!(sig.name in declared)) issues.push(`events.json lists ${sig.name}, not declared in Events`);
    else if (declared[sig.name] !== listed) {
      issues.push(`${sig.name}: Events declares (${declared[sig.name]}), events.json says (${listed})`);
    }
    if (!sig.emitter || !sig.doc || typeof sig.wired !== 'boolean') {
      issues.push(`${sig.name}: needs emitter, doc and a boolean wired (ARC-06)`);
    }
  }
  const count = Object.keys(declared).length;
  if (count > reg.cap) issues.push(`${count} signals > cap ${reg.cap} (ARC-06)`);
  return { name: 'events-registry', ok: !issues.length, issues };
}

/** Per-lane registration dirs under data/tables -> the schema every file in them obeys. */
const LANE_TABLE_DIRS = { arena_stations: 'arena_station', card_sets: 'card_set' };

/** DAT-03: every data/tables/<name>.json has data/schemas/<name>.schema.json and passes it. */
function dataTables() {
  const issues = [];
  for (const table of walk(join(PROJECT, 'data', 'tables'), (n) => n.endsWith('.json'))) {
    // <dir>/<lane>.json: one file per lane, all under the dir's one schema (LANE_TABLE_DIRS)
    const base = LANE_TABLE_DIRS[basename(dirname(table))] ?? basename(table, '.json');
    const schemaPath = join(PROJECT, 'data', 'schemas', `${base}.schema.json`);
    let schema;
    try {
      schema = readJson(schemaPath);
    } catch {
      issues.push(`${rel(table)}: no schema at ${rel(schemaPath)}`);
      continue;
    }
    for (const e of validate(schema, readJson(table))) issues.push(`${rel(table)}: ${e}`);
  }
  return { name: 'data-tables', ok: !issues.length, issues };
}

/** ARC-02: at most seven autoloads; an eighth needs a decisions.md line and this cap raised. */
export const AUTOLOAD_CAP = 7;
function autoloadBudget() {
  const text = readFileSync(join(PROJECT, 'project.godot'), 'utf8');
  const section = /^\[autoload\]\n([\s\S]*?)(?=^\[|(?![\s\S]))/m.exec(text)?.[1] ?? '';
  const names = section.split('\n').filter((l) => /^\w+=/.test(l)).map((l) => l.split('=')[0]);
  const ok = names.length <= AUTOLOAD_CAP;
  const issues = ok ? [] : [`${names.length} autoloads (${names.join(', ')}) > ${AUTOLOAD_CAP} (ARC-02)`];
  return { name: 'autoload-budget', ok, issues };
}

/** The Node tools no other gate runs: about 300 tests in a second, so they cannot rot unseen. */
/** The environment without git's own variables. Inside the pre-commit hook git sets GIT_DIR and
 *  GIT_INDEX_FILE, so a tool test running `git -C <tmp>` would commit into THIS repo and re-init its
 *  shared config (it did, n11 tools 01:39: core.bare=true broke the main checkout). */
export const withoutGitEnv = (env = process.env) => Object.fromEntries(Object.entries(env).filter(([k]) => !/^GIT_/i.test(k)));
/** The tool tests' environment: no GIT_* of a hook, and not the caller's lint cache (a test that lints must
 *  use its own temp folder: with the hook's GTAI_LINT_CACHE_DIR inherited, pass_cache.test.mjs wrote into the real one). */
export const toolTestEnv = (env = process.env) => Object.fromEntries(Object.entries(withoutGitEnv(env)).filter(([k]) => !['GTAI_LINT_CACHE_DIR', 'GTAI_DEBT_WORKTREE'].includes(k)));

/** The tool tests as lint runs them (n39 round 2): the fast tier in ONE node process when this node can
 *  (run_tools.mjs `oneProcess`: most of its 193 files cost more to start than to run), and a red run there is
 *  run again a process per file, which is the verdict; the slow tier always a process per file. */
function toolTestRun(node, files, conc, { one = oneProcess(), slowSet = new Set(Object.keys(readTiers().slow ?? {})) } = {}) {
  const fast = files.filter((f) => !slowSet.has(f));
  const slow = files.filter((f) => slowSet.has(f));
  const go = (flags, list) => tool('tool-tests', node, ['--test', '--test-reporter=spec', ...flags, ...list], null, toolTestEnv());
  const parts = [];
  if (fast.length) {
    const first = one.length ? go(one, fast) : null;
    parts.push(first?.ok ? first : go(conc, fast));
  }
  if (slow.length) parts.push(go(conc, slow));
  const failing = parts.flatMap((p) => p.failing ?? []);
  return { name: 'tool-tests', ok: parts.every((p) => p.ok), issues: parts.flatMap((p) => p.issues), ...(failing.length ? { failing } : {}) };
}

/** The tool tests lint runs (09 CH-05b): EVERY tools/**\/*.test.mjs, tiered by tools/tests/tool_tiers.json.
 *  The commit hook (a --scope run) takes the fast tier; a full lint (gates, evidence) takes fast + slow. */
export function toolTestFiles(tier = 'all') {
  const s = split(toolTests(), readTiers());
  return tier === 'fast' ? s.fast : [...s.fast, ...s.slow];
}

/** The scope a `--scope=<file>` names (null: the full lint), with a line saying which. */
export function scopeOf(argv) {
  const arg = argv.find((a) => a.startsWith('--scope='));
  if (!arg) return { scope: null, line: null };
  const staged = readScope(arg.slice('--scope='.length));
  if (!staged) return { scope: null, line: `lint: scope file ${arg.slice(8)} unreadable: full lint` };
  const testFiles = toolTestFiles('fast').map((f) => join(ROOT, f));
  const scope = narrow(staged, ownGdFiles().map(rel), toolTestInputs(testFiles.map((f) => readFileSync(f, 'utf8'))));
  return { scope, line: scope ? scope.line : 'lint: the commit stages a path outside project/: full lint' };
}

/** Runs `fn` and stamps the check(s) it returns with their wall ms (`--timing`). */
const timed = (fn) => {
  const t0 = Date.now();
  const r = fn();
  const ms = Date.now() - t0;
  for (const c of [].concat(r)) c.ms = Array.isArray(r) ? Math.round(ms / Math.max(1, r.length)) : ms;
  return [].concat(r);
};

/** What the caches skipped, for the summary line: files gdformat/gdlint did not judge again, tool tests not run. */
export const skipNote = (checks) => {
  const hit = checks.filter((c) => c.cached > 0).map((c) => `${c.name}: ${c.cached} file(s) unchanged since they passed`);
  const notes = [...hit, ...checks.filter((c) => c.note).map((c) => `${c.name} ${c.note}`)];
  return notes.length ? ` (${notes.join('; ')}; --no-cache judges everything)` : '';
};

export function runLint(scope = null, { toolTier = 'all', cache = false, toolTests = true } = {}) {
  const all = ownGdFiles().map(rel);
  const gd = scope ? scope.gd : all;
  const node = process.execPath;
  const gen = join('tools', 'achievements', 'gen.mjs');
  const conc = process.env.GTAI_CAP_STATUS ? ['--test-concurrency=1'] : [];
  const checks = [
    () => (cache ? cachedTool('gdformat', 'gdformat', ['--check', '--line-length', '100'], gd, ['gdformatrc']) : tool('gdformat', 'gdformat', ['--check', '--line-length', '100'], gd)),
    () => (cache ? cachedTool('gdlint', 'gdlint', [], gd, ['gdlintrc']) : tool('gdlint', 'gdlint', [], gd)),
    () => styleChecks(),
    () => uidCheck(),
    () => launchFlagsCheck(),
    () => flagRoutesCheck(),
    () => jsonCanonical(),
    () => eventsRegistry(),
    () => autoloadBudget(),
    () => dataTables(),
    () => constantsCheck(),
    () => layersCheck(),
    () => debtCheck(),
    () => enemyRegisterCheck(),
    () => tool('achievements-validate', node, [gen, 'validate']),
    () => tool('achievements-drift', node, [gen, '--check']),
    () => runPlugins(PLUGINS, { scope, root: ROOT }),
    ...(scope && !scope.toolTests ? [] : [() => {
      if (!toolTests) return { name: 'tool-tests', ok: true, issues: [], note: 'not run: --no-tool-tests' };
      const files = toolTestFiles(toolTier);
      // Only the full lint asks the stamp: a scoped (hook) run was already narrowed by its staged paths.
      const d = cache && !scope ? toolStamp.decide(cacheDir(ROOT), { root: ROOT, tier: toolTier, allGd: all,
        inputs: toolTestInputs(files.map((f) => readFileSync(join(ROOT, f), 'utf8'))) }) : null;
      if (d?.skip) return { name: 'tool-tests', ok: true, issues: [], note: `not run: ${d.reason}` };
      const r = toolTestRun(node, files, conc);
      if (d && r.ok) toolStamp.save(cacheDir(ROOT), d.state, toolTier);
      return r;
    }]),
  ].flatMap(timed);
  const failed = checks.filter((c) => !c.ok);
  const summary = failed.length
    ? `lint: ${failed.length} of ${checks.length} checks failed (${failed.map((c) => c.name).join(', ')})`
    : `lint: all ${checks.length} checks pass over ${scope ? `${gd.length} staged of ${all.length}` : gd.length} GDScript files${skipNote(checks)}`;
  return { ok: !failed.length, checks, summary, fileCount: gd.length };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { scope, line } = scopeOf(process.argv);
  if (line) console.log(line);
  // the commit hook always passes --scope (even when it widens to a full lint): it runs the fast tier
  const result = runLint(scope, { toolTier: process.argv.some((a) => a.startsWith('--scope=')) ? 'fast' : 'all', cache: !process.argv.includes('--no-cache'),
    toolTests: !process.argv.includes('--no-tool-tests') });
  if (process.argv.includes('--json')) {
    console.log(JSON.stringify(result, null, 2));
  } else {
    for (const c of result.checks) {
      console.log(`${c.ok ? 'ok  ' : 'FAIL'} ${c.name}${process.argv.includes('--timing') ? ` (${c.ms} ms${c.cached ? `, ${c.cached} file(s) unchanged since they passed` : ''})` : ''}${c.note ? ` (${c.note})` : ''}`);
      for (const i of report(c, spillFile)) console.log(`     ${i}`);
      clearSpill(c);
    }
    console.log(result.summary);
  }
  process.exit(result.ok ? 0 : 1);
}
