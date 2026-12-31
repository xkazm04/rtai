#!/usr/bin/env node
// The umbrella smoke: every game mode of the play page (tools/play/modes.json: the menu, the prologue,
// quest 1, the gauntlet, the arena once per boss, survival, the range, the city, the test menu) and the main dev
// entries (tools/night/smoke.json), each launched for a short fixed number of frames with a bot where the mode
// has one, once per arm: the night off (smoke.json `night`: `--n40=off` beside the shipped `--n39=on`), on (`--n40=on`)
// and on with `--stance=on`. One Godot at a
// time, through the one launcher (governor, run ledger, tree-kill timeout).
//   node tools/night/smoke.mjs [--tree=<worktree>|--rev=<ref>|--night=<name>] [--only=<id,...>] [--arms=off,on,on+stance]
//     [--frames=<n>] [--windowed|--both|--quick|--soak] [--gates] [--no-dev] [--report=<file.md>] [--append] [--out=<dir>] [--list] [--again=<dir>]
// What a run is judged on: a crash (a crash handler line or an NTSTATUS exit), a timeout, SCRIPT ERROR / Parse
// Error / Compile Error lines (warnings are errors in this project, so a warning in a script is a parse error),
// a flag the game refuses, a non-zero exit, every ERROR / WARNING line the `off` arm of the same case does not
// print, and the frames over 25 ms the game's own hitch recorder logs (`--hitch-log`), read after a warm-up and
// against the `off` arm. The owner of a failing line is the lane of the commit that last wrote it (git blame),
// else the folder's lane (smoke.json owners).
// HEADLESS (the default) builds no views (World skips them) and the gauntlet and survival step the whole run
// inside _ready, so it proves the sim, the tables and every script that loads; it does NOT run drawing code.
// --windowed runs the same lines in a window on the second screen (`--position 0,1440`): the draw code runs and
// the frame times include the render.
// --quick is the close's pass (night close --smoke=quick, its default, about 20 minutes): the headless pass on the
// off and on arms only, a windowed pass of the four cases of smoke.json `quick`, then each boss 40 s, the night on.
// --both is the whole check in one command and on ONE tree: the headless pass, then the windowed pass (the arms
// and frames of smoke.json `windowed`), one report with both, a last line that sums them.
// --soak is the long look the short passes cannot take: the fights a person will actually play (the gauntlet,
// each boss, survival, quest 1, the city, the lanes' fight scenes), windowed, the night ON, 90 seconds each with
// the bot (smoke.json `soak`: 5400 frames, five waves instead of one). It reaches a boss's second phase and the
// third wave, where the short passes stop after a few blows. About 20 minutes for 12 runs; no `off` arm, so a
// base error line is told from the night's by its commit, as for any case with no `off` arm. `--both --soak`
// is all three passes on one tree.
// --rev=<ref> runs a throwaway snapshot of that commit (tools/lib/snapshot.mjs: removed when this process ends).
// --night=<name> runs what the night's merge WOULD produce now: every lane's committed head merged, tooling
// first, onto int-<name> in a throwaway worktree (branch rehearse-<name>-smoke<pid>, both removed at the end)
// that gets the DLLs, the bake and the import cache of a worktree that has them. A lane that conflicts is left
// out and named; uncommitted work is in no lane's head and so not in the run. Nothing else is written.
// --gates (with --night) then runs the merge's two long gates on that same merged tree, `run_unit.mjs` and
// `run_scenarios.mjs`, one after the other, and adds their verdict lines to the report: a clash between two
// lanes' tests, or a digest that moved with every flag off, is known hours before the merge window instead of
// in it. About 16 minutes more. It is ONE suite run by one lane; the lanes' own closes still run --changed only.
// --again=<dir> judges an earlier run's <dir>/smoke.json, logs and hitch files again and launches nothing (a
// changed threshold or rule, or the report in another file).
// Output: <out>/<case>@<arm>.log, <out>/smoke.json, the report when --report names one (--append adds this pass
// under the report already there: a headless pass, then a windowed one, one file), ONE verdict line last.
// Exit: 0 PASS, 1 FAIL, 2 usage.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join, resolve as resolvePath } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { resolve as resolveEntry } from '../dev/entries.mjs';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { ROOT } from '../lib/repo.mjs';
import { screenState } from '../lib/screen_state.mjs';
import { copyRuntime, donorsOf, ensureSnapshot } from '../lib/snapshot.mjs';
import { eachValues } from '../play/play.mjs';
import { defaultOrder, dirtyLanes, git as nightGit, intBranch, nightTrees, parseFlags } from './lib.mjs';
import { nodeIn, rehearseLane } from './rehearse.mjs';
import { adoptNewErrors, compare, forNight, frameCost, hitchSummary, machineNote, presentLine, judge, ownerOf, plan, report, sharedErrors, verdict } from './smoke_lib.mjs';

const USAGE = 'usage: node tools/night/smoke.mjs [--tree=<worktree>|--rev=<ref>|--night=<name>] [--only=<id,...>] [--arms=off,on,on+stance] [--frames=<n>] [--windowed|--both|--quick|--soak] [--gates] [--no-dev] [--report=<file.md>] [--append] [--out=<dir>] [--list] [--again=<dir>]';
const SPEC = { tree: 'value', rev: 'value', night: 'value', only: 'value', arms: 'value', frames: 'value', windowed: 'switch', both: 'switch', quick: 'switch', soak: 'switch', gates: 'switch', 'no-dev': 'switch', report: 'value', append: 'switch', out: 'value', list: 'switch', again: 'value' };
const here = (name) => fileURLToPath(new URL(name, import.meta.url));
const SCREEN = ['--position', '0,1440'];

const gitOut = (tree, args) => { try { return execFileSync('git', ['-C', tree, ...args], { encoding: 'utf8', windowsHide: true, stdio: ['ignore', 'pipe', 'ignore'] }).trim(); } catch { return null; } };

/** The subject of the commit that last wrote `file:line` in `tree`; null when nothing says so, as where a shallow clone (CI) ends: git marks it `boundary`. */
export function blameSubject(tree, file, line) {
  const text = gitOut(tree, ['blame', '-L', `${line},${line}`, '--porcelain', '--', file]);
  return /^boundary$/m.test(text ?? '') ? null : /^summary (.*)$/m.exec(text ?? '')?.[1] ?? null;
}

/** What the night's merge would produce now, able to run the game: every lane's committed head merged (tooling
 *  first) onto int-<night> in a throwaway worktree. {tree, branch, covers: [lines for the report], remove()} or {error}. */
export function mergedTree({ night, root, tmp = tmpdir(), pid = process.pid, run = nightGit, copy = copyRuntime, donors = donorsOf, date = new Date().toISOString().slice(0, 10) }) {
  const trees = nightTrees(root, night, run);
  const base = intBranch(night);
  const short = (ref) => run(root, ['rev-parse', '--short', ref]).stdout.trim();
  if (!trees.lanes.length) return { error: `no worktree is on a ${night}-* branch` };
  if (!run(root, ['rev-parse', '--verify', '-q', `${base}^{commit}`]).ok) return { error: `git does not know ${base}` };
  const tree = join(tmp, `gtai-rehearse-${night}-smoke${pid}`);
  const branch = `rehearse-${night}-smoke${pid}`;
  const added = run(root, ['worktree', 'add', '-q', '-b', branch, tree, base]);
  if (!added.ok) return { error: `could not make the throwaway worktree: ${added.out.trim().split('\n').at(-1)}` };
  const remove = () => {
    if (!run(root, ['worktree', 'remove', '--force', tree]).ok) rmSync(tree, { recursive: true, force: true });
    run(root, ['worktree', 'prune']);
    run(root, ['branch', '-D', branch]);
  };
  try {
    const lanes = defaultOrder(trees);
    const rows = lanes.map((lane) => rehearseLane({ tree, lane, lintMode: 'off', date }));
    const out = rows.filter((r) => r.merge === 'CONFLICT');
    const dirty = dirtyLanes(trees, lanes, run);
    copy(donors(root), tree);
    return { tree, branch, remove, covers: [
      `what the merge would produce now: ${base} (${short(base)}) + the committed heads of ${rows.filter((r) => r.merge !== 'CONFLICT').map((r) => `${r.lane.slice(night.length + 1)} ${short(r.lane)}`).join(', ')}, merged in a throwaway worktree; ${base} itself was not touched`,
      ...(out.length ? [`LEFT OUT, the lane conflicts with the ones before it: ${out.map((r) => `${r.lane} (${r.note})`).join('; ')}`] : []),
      ...(dirty.length ? [`not in this run (uncommitted in the lane's worktree): ${dirty.map((d) => `${d.branch.slice(night.length + 1)} ${d.files} file(s)`).join(', ')}`] : [])] };
  } catch (e) { remove(); return { error: String(e.message).split('\n')[0] }; }
}

/** One case launched: the judged result with its log path. `runner` is runGodot (tests inject one). */
export async function runCase(c, { tree, outDir, frames, timeoutMs, windowed, warmup, runner }) {
  const hitchFile = join(outDir, `${c.key.replace(/[:@+]/g, '_')}.hitches.jsonl`);
  const framesFile = join(outDir, `${c.key.replace(/[:@+]/g, '_')}.frames.json`);
  for (const f of [hitchFile, framesFile]) rmSync(f, { force: true });
  // Both are the game's own instruments and registry rows every entry accepts: the hitch log wherever a World
  // runs, the fight frame log in the arena, the gauntlet, survival and the range.
  const flags = [`--quit-after=${frames}`, '--fixed-fps=60', ...c.flags, `--hitch-log=${hitchFile.replace(/\\/g, '/')}`, `--frames=${framesFile.replace(/\\/g, '/')}`];
  const r = resolveEntry(c.scene, flags, { projectDir: join(tree, 'project'), literals: false });
  const args = r.ok ? [...(windowed ? SCREEN : []), ...r.godotArgs] : [];
  const command = `godot ${windowed ? '' : '--headless '}--path project ${args.join(' ')}`.replace(/ --(hitch-log|frames)=\S+/g, '');
  const res = r.ok ? await runner(args, { cwd: tree, headless: !windowed, timeoutMs, name: `smoke-${c.id}`, stopOn: SCRIPT_ERROR })
    : { status: 2, out: `smoke: ${r.error}`, timedOut: false, durationMs: 0 };
  const log = join(outDir, `${c.key.replace(/[:@+]/g, '_')}.log`);
  writeFileSync(log, `# ${command}\n# ${describe(res)}\n${res.out}`);
  const hitches = hitchSummary(existsSync(hitchFile) ? readFileSync(hitchFile, 'utf8') : null, warmup);
  let cost = null;
  try { if (existsSync(framesFile)) cost = frameCost(JSON.parse(readFileSync(framesFile, 'utf8')), warmup); } catch { /* a torn log prices nothing */ }
  rmSync(framesFile, { force: true }); // twelve series a run: only the summary is kept
  return { ...c, ...judge(res, { own: r.spec ?? [] }), command, status: res.status, seconds: Number((res.durationMs / 1000).toFixed(1)), hitches, cost, log };
}

const stamp = (d) => d.toISOString().slice(0, 16).replace(/[-:]/g, '').replace('T', '-');

export async function main(argv, deps = {}) {
  const { err = console.error, root = ROOT, merged = mergedTree } = deps;
  const { flags, error } = parseFlags(argv, SPEC, 'smoke');
  if (error || [flags.tree, flags.rev, flags.night].filter(Boolean).length > 1) { err(`${error ?? 'smoke: one of --tree, --rev, --night'}\n${USAGE}`); return 2; }
  if (flags.again) return again(flags, deps);
  if (flags.quick && (flags.both || flags.windowed)) { err(`smoke: --quick is its own headless + windowed pair (smoke.json quick)\n${USAGE}`); return 2; }
  if (flags.windowed && (flags.both || flags.soak)) { err(`smoke: --windowed is one pass; --both and --soak bring their own (and go together: --both --soak is all three)\n${USAGE}`); return 2; }
  if (flags.gates && !flags.night) { err(`smoke: --gates runs the merge's gates on the merged lanes: it needs --night=<name>\n${USAGE}`); return 2; }
  const go = (flags.both || flags.quick) && !flags.list ? both : run;
  if (!flags.night || flags.list) return go(flags, deps, {});
  const m = merged({ night: flags.night, root });
  if (m.error) { err(`smoke: --night=${flags.night}: ${m.error}\n${USAGE}`); return 2; }
  for (const c of m.covers) err(`smoke: ${c}`);
  const onSignal = () => { m.remove(); process.exit(130); };
  process.once('SIGINT', onSignal);
  try {
    const code = await go(flags, deps, { tree: m.tree, covers: m.covers });
    return flags.gates && code !== 2 ? Math.max(code, gates(flags, deps, m.tree)) : code;
  } finally { process.removeListener('SIGINT', onSignal); m.remove(); }
}

/** --gates: the merge's unit and scenario gates on the merged tree, early. Their verdict lines go to the report. */
function gates(flags, { out = console.log, err = console.error, node = nodeIn }, tree) {
  const rows = [];
  for (const [name, script, re] of [['unit', 'tools/tests/run_unit.mjs', /^unit-tests:/], ['scenarios', 'tools/tests/run_scenarios.mjs', /^scenario-tests:/]]) {
    err(`smoke: the ${name} gate on the merged tree (as the merge will run it) ...`);
    const t0 = Date.now();
    const r = node(tree, [script], process.env, 40 * 60000);
    const lines = r.out.split(/\r?\n/);
    const line = lines.filter((l) => re.test(l)).at(-1) ?? `${name}: exit ${r.status}, no verdict line`;
    const failing = lines.filter((l) => /^\s+FAIL |^\s+DIVERGED |digest/i.test(l) && !/passed/.test(l)).slice(0, 12).map((l) => l.trim());
    rows.push({ name, ok: r.status === 0, line, failing, seconds: Math.round((Date.now() - t0) / 1000) });
    out(`smoke: gate ${name}: ${r.status === 0 ? 'green' : 'RED'} in ${rows.at(-1).seconds} s: ${line}`);
  }
  if (flags.report) {
    const file = resolvePath(flags.report);
    const text = ['', '---', '', '# The merge\'s gates, early, on the same merged tree', '',
      ...rows.flatMap((r) => [`- **${r.name}: ${r.ok ? 'green' : 'RED'}** (${r.seconds} s): \`${r.line.replace(/`/g, "'")}\``, ...r.failing.map((f) => `  - \`${f.replace(/`/g, "'").slice(0, 220)}\``)]), ''].join('\n');
    writeFileSync(file, `${existsSync(file) ? readFileSync(file, 'utf8').trimEnd() : ''}\n${text}`);
  }
  return rows.every((r) => r.ok) ? 0 : 1;
}

/** --both: the headless pass, then the windowed one, on the same tree; one report, one last line for the two. */
async function both(flags, deps, given) {
  const { out = console.log, root = ROOT, now = () => new Date() } = deps;
  const cfg = forNight(JSON.parse(readFileSync(here('./smoke.json'), 'utf8')), flags.night);
  const base = resolvePath(flags.out ?? join(root, 'build', 'night', 'smoke', stamp(now())));
  const lines = [];
  const say = { ...deps, out: (l) => { lines.push(l); out(l); } };
  // --quick: the close's pair (smoke.json quick): the headless pass on fewer arms, a short windowed pass on a few cases.
  const q = flags.quick ? cfg.quick : null;
  const w = q?.windowed ?? cfg.windowed;
  const a = await run({ ...flags, both: false, soak: false, quick: false, arms: flags.arms ?? q?.arms.join(','), out: join(base, 'headless') }, say, given);
  if (a === 2) return 2;
  const b = await run({ ...flags, both: false, soak: false, quick: false, windowed: true, arms: flags.arms ?? w.arms.join(','), only: flags.only ?? w.only?.join(','), frames: String(w.frames), out: join(base, 'windowed'), append: Boolean(flags.report) }, say, given);
  // --quick: the bosses a little longer (smoke.json quick.bosses), the night on: n40's play-pass found a lane's
  // crash 17-80 s into four boss fights that a 10 s run never reaches.
  const lb = q?.bosses && !flags.only ? await run({ ...flags, both: false, soak: false, quick: false, windowed: true, arms: q.bosses.arms.join(','), only: q.bosses.only.join(','), frames: String(q.bosses.frames), out: join(base, 'bosses'), append: Boolean(flags.report) }, say, given) : null;
  // --both --soak: the long pass last, on the same tree.
  const c = flags.soak ? await run({ ...flags, both: false, out: join(base, 'soak'), append: Boolean(flags.report) }, say, given) : null;
  const word = (code) => (code === 0 ? 'PASS' : 'FAIL');
  const worst = Math.max(a, b, lb ?? 0, c ?? 0);
  out(`smoke: ${word(worst)}: ${c === null ? (q ? 'quick, both' : 'both') : 'all three'} passes: headless ${word(a)}, windowed ${word(b)}${lb === null ? '' : `, bosses ${word(lb)}`}${c === null ? '' : `, soak ${word(c)}`}${worst ? `; ${lines.filter((l) => /^smoke: FAIL/.test(l)).map((l) => l.replace(/^smoke: FAIL: /, '')).join(' | ')}` : ''}`);
  return worst;
}

/** --again: the saved results of <dir> with their hitch files read again, compared and reported; no Godot. */
function again(flags, { out = console.log, err = console.error }) {
  const dir = resolvePath(flags.again);
  let saved;
  try { saved = JSON.parse(readFileSync(join(dir, 'smoke.json'), 'utf8')); } catch (e) { err(`smoke: --again: no readable smoke.json in ${dir} (${e.message.split('\n')[0]})`); return 2; }
  const cfg = forNight(JSON.parse(readFileSync(here('./smoke.json'), 'utf8')), flags.night);
  const results = saved.results.map((r) => {
    const file = join(dir, `${r.key.replace(/[:@+]/g, '_')}.hitches.jsonl`);
    const log = join(dir, `${r.key.replace(/[:@+]/g, '_')}.log`);
    // the lines again too, from the log under its two header lines: a changed rule judges them anew
    const j = existsSync(log) ? judge({ status: r.status, out: readFileSync(log, 'utf8').split('\n').slice(2).join('\n'), timedOut: r.state === 'TIMEOUT', stopped: null }) : {};
    return { ...r, errors: j.errors ?? r.errors, errorAt: j.errorAt ?? r.errorAt, warnings: j.warnings ?? r.warnings, machine: j.machine ?? r.machine, hitches: hitchSummary(existsSync(file) ? readFileSync(file, 'utf8') : null, cfg.warmup_frames) };
  });
  const covers = [...(saved.covers ?? []).filter((c) => !/^the machine: /.test(c)), ...[machineNote(results)].filter(Boolean)];
  return finish({ flags, cfg, results, head: saved.head, outDir: dir, covers, out, err, blameTree: saved.head.tree });
}

/** Compares the arms, names the owners, writes smoke.json and the report, prints the verdict: the exit code. */
function finish({ flags, cfg, results, head, outDir, covers, out, err, blameTree }) {
  const owners = new Map();
  const owner = (at) => { if (!owners.has(at)) owners.set(at, ownerOf(at, { owners: cfg.owners, night: cfg.night, blame: (file, line) => blameSubject(blameTree, file, line) })); return owners.get(at); };
  // A line with a known place whose last commit is not the night's is the base's, also where no `off` arm ran.
  const isBase = (at) => Boolean(at) && owner(at).older === true;
  const diff = compare(results, { hitchMs: cfg.hitch_ms, isBase });
  adoptNewErrors(results, diff);
  for (const r of results) if (r.state !== 'ok' || diff[r.key].newErrors.length) r.owner = owner(r.at);
  const shared = sharedErrors(results, { isBase }).map((e) => ({ ...e, owner: owner(e.at) }));
  const v = verdict(results, diff, shared);
  writeFileSync(join(outDir, 'smoke.json'), `${JSON.stringify({ schema: 'gtai.night-smoke-result/1', head, covers, verdict: v.line, shared, results, diff }, null, 1)}\n`);
  if (flags.report) {
    const file = resolvePath(flags.report);
    mkdirSync(dirname(file), { recursive: true });
    const text = report({ results, diff, head, covers, shared });
    writeFileSync(file, flags.append && existsSync(file) ? `${readFileSync(file, 'utf8').trimEnd()}\n\n---\n\n${text}` : text);
    err(`smoke: report ${file}`);
  }
  err(`smoke: logs ${outDir}`);
  out(v.line);
  return v.ok ? 0 : 1;
}

async function run(flags, { out = console.log, err = console.error, runner = runGodot, now = () => new Date(), root = ROOT, snapshot = ensureSnapshot, screen = screenState }, given) {
  const cfg = forNight(JSON.parse(readFileSync(here('./smoke.json'), 'utf8')), flags.night);
  const { modes } = JSON.parse(readFileSync(here('../play/modes.json'), 'utf8'));
  let tree = resolvePath(given.tree ?? flags.tree ?? root);
  if (flags.rev && !flags.list) {
    const snap = snapshot({ root, rev: flags.rev, kind: 'smoke' });
    tree = snap.path;
    err(`smoke: ${snap.created ? 'made' : 'reusing'} the snapshot of ${flags.rev} (${snap.sha.slice(0, 9)}) at ${tree}; it is removed when this run ends`);
  }
  if (!existsSync(join(tree, 'project', 'project.godot'))) { err(`smoke: no project at ${tree}\n${USAGE}`); return 2; }
  const soak = flags.soak ? cfg.soak : null;
  const frames = Number(flags.frames ?? soak?.frames ?? cfg.frames);
  const arms = flags.arms?.split(',').filter(Boolean) ?? soak?.arms ?? null;
  if (!(frames > 0) || arms?.some((a) => !cfg.arms[a])) { err(`smoke: --frames takes a count, --arms any of ${Object.keys(cfg.arms).join(',')}\n${USAGE}`); return 2; }
  const planned = plan({ modes, cfg, eachValues: (each) => eachValues(tree, each), only: flags.only?.split(',').filter(Boolean) ?? soak?.only ?? null, arms, dev: !flags['no-dev'] })
    // a soak has no `off` arm of its own, and plays on: the flags that end a short run early are swapped
    .map((c) => (soak ? { ...c, based: false, flags: c.flags.map((f) => soak.swap?.[f] ?? f) } : c));
  // a lane's scene that is not in this tree (the lane not merged, or not yet) is left out and named, not failed
  const inTree = (c) => !c.scene.startsWith('res://') || existsSync(join(tree, 'project', c.scene.slice(6)));
  const cases = planned.filter(inTree);
  const absent = [...new Set(planned.filter((c) => !inTree(c)).map((c) => c.id))];
  if (absent.length) given = { ...given, covers: [...(given.covers ?? []), `not in this tree, left out: ${absent.join(', ')}`] };
  if (!cases.length) { err(`smoke: nothing matches --only=${flags.only}; ids: ${[...new Set(plan({ modes, cfg, eachValues: (each) => eachValues(tree, each) }).map((c) => c.id))].join(', ')}`); return 2; }
  if (flags.list) { for (const c of cases) out(`${c.key.padEnd(28)} ${c.scene} -- ${c.flags.join(' ')}`); out(`smoke: ${cases.length} run(s) planned, nothing launched`); return 0; }
  const t0 = now();
  const windowed = Boolean(flags.windowed || soak);
  const screens = windowed ? screen() : null; // what the screens were doing: a throttled present names it
  const outDir = resolvePath(flags.out ?? join(root, 'build', 'night', 'smoke', stamp(t0)));
  mkdirSync(outDir, { recursive: true });
  const results = [];
  for (const c of cases) {
    const r = await runCase(c, { tree, outDir, frames, timeoutMs: (soak?.timeout_s ?? cfg.timeout_s) * 1000, windowed, warmup: cfg.warmup_frames, runner });
    results.push(r);
    err(`smoke: ${String(results.length).padStart(2)}/${cases.length} ${r.key.padEnd(28)} ${r.state}${r.first ? `: ${r.first.slice(0, 110)}` : ''} (${r.seconds} s)`);
  }
  const head = { when: `${t0.toTimeString().slice(0, 5)}, ${new Date(t0.getTime() - t0.getTimezoneOffset() * 60000).toISOString().slice(0, 10)}`, tree, branch: gitOut(tree, ['rev-parse', '--abbrev-ref', 'HEAD']) ?? '?', sha: gitOut(tree, ['rev-parse', '--short', 'HEAD']) ?? '?',
    display: soak ? 'SOAK: WINDOWED, the night on, the bot playing on (no off arm: an error line is the night\'s unless its commit is older)' : flags.windowed ? 'WINDOWED (views built, draw code runs, frame times include the render)' : 'HEADLESS (World builds no views and the gauntlet steps inside _ready: the sim, the tables, every script that loads; little drawing code)',
    frames, seconds: Math.round((now() - t0) / 1000) };
  const covers = [...(given.covers ?? []), ...(windowed ? [screens.line, presentLine(results, frames, cfg.warmup_frames)] : Object.entries(cfg.modes).filter(([, m]) => m.ends).map(([id, m]) => `${id}: ${m.ends}`)), ...[machineNote(results)].filter(Boolean)];
  return finish({ flags, cfg, results, head, outDir, covers, out, err, blameTree: tree });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
