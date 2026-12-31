// The pure half of tools/night/smoke.mjs: the plan (which scene under which flags), the judgement of
// one run's log, the comparison of a case's arms, who owns a failing line, and the report. No Godot,
// no clock: smoke.test.mjs pins every rule on planted logs.
import { scriptErrors, unknownArgs } from '../lib/dev_verdict.mjs';

const CRASH = /CrashHandlerException|Program crashed with signal|handle_crash:|Segmentation fault|Unhandled exception/;
const ENGINE_ERROR = /^\s*(?:ERROR:|\[ERROR\]|USER ERROR:)\s*(.*)$/;
const WARNING = /^\s*(?:WARNING:|\[WARN\]|USER WARNING:)\s*(.*)$/;
const LOCATION = /(res:\/\/[^\s():]+):(\d+)/;
/** Lines every run prints that are not the build's fault: the smoke's own cut-off. */
const EXPECTED = [/headless tick cap reached/];

/** What every Godot exit prints in this project: not an error of a run. */
const EXIT_NOISE = /still in use at exit|Pages in use exist at exit|were leaked at exit|was leaked\./;

/** smoke.json for one night: `{night}` in an arm's flags becomes the night's name (`--{night}=on` -> `--n40=on`),
 *  so the arms follow the night the table (or `--night`) names instead of a name written into each row. */
export function forNight(cfg, night = cfg.night) {
  if (!night) return cfg;
  const arms = Object.fromEntries(Object.entries(cfg.arms).map(([k, flags]) => [k, flags.map((f) => f.replaceAll('{night}', night))]));
  return { ...cfg, night, arms };
}

/** The runs of a smoke: one per case and arm, in the order they run (a case's arms together). */
export function plan({ modes, cfg, eachValues = () => [], only = null, arms = null, dev = true }) {
  const out = [];
  const armsOf = (row) => (row?.arms ?? Object.keys(cfg.arms)).filter((a) => !arms || arms.includes(a));
  const push = (id, title, scene, flags, row) => {
    if (only && !only.some((o) => id === o || id.startsWith(`${o}:`))) return;
    // `based`: the case has an `off` arm by its own row (whether or not this run was narrowed to leave it out).
    const based = (row?.arms ?? Object.keys(cfg.arms)).includes('off');
    for (const arm of armsOf(row)) out.push({ id, arm, key: `${id}@${arm}`, title, scene, based, flags: [...flags, ...cfg.arms[arm]] });
  };
  for (const mode of modes) {
    const row = cfg.modes?.[mode.id] ?? {};
    const values = eachValues(mode.each);
    for (const v of values.length ? values : [null]) {
      const own = [...(v ? [`${mode.each.flag}=${v}`] : []), ...(mode.flags ?? []), ...(row.bot ?? [])];
      push(v ? `${mode.id}:${v}` : mode.id, v ? `${mode.title} (${v})` : mode.title, mode.scene, own, row);
    }
  }
  if (dev) for (const d of cfg.dev ?? []) push(d.id, d.title, d.entry, d.flags ?? [], d);
  return out;
}

const norm = (line) => line.trim().replace(/0x[0-9a-f]+|\d+(?:\.\d+)?/gi, '#').slice(0, 200);
const pick = (out, re) => String(out ?? '').split(/\r?\n/).filter((l) => re.test(l) && !EXPECTED.some((e) => e.test(l))).map((l) => l.trim());

/** A Windows crash leaves an NTSTATUS exit code (0xC0000005 ...), a POSIX one a signal: never 0, 1 or 2. */
export const crashed = (res) => CRASH.test(res.out ?? '') || (!res.timedOut && !res.stopped && ![0, 1, 2, -1].includes(res.status));

/** One run judged: {state, first, at, scriptErrors, errors, warnings, unknown}. state: ok | CRASH | TIMEOUT |
 *  SCRIPT ERROR | REFUSED (the game refused a flag on the line) | EXIT <n> (a non-zero end with no script error). */
export function judge(res, { expectExit = [0], own = [] } = {}) {
  const script = scriptErrors(res.out);
  const unknown = unknownArgs(res.out, own); // `own`: the flags the entry declares itself
  const all = pick(res.out, ENGINE_ERROR).filter((l) => !/SCRIPT ERROR/.test(l));
  const allWarnings = pick(res.out, WARNING);
  const machine = [...all, ...allWarnings].filter((l) => machineLine(res.out, l));
  const errors = all.filter((l) => !machine.includes(l));
  const warnings = allWarnings.filter((l) => !machine.includes(l));
  const capped = EXPECTED.some((e) => e.test(res.out ?? ''));
  let state = 'ok';
  if (crashed(res)) state = 'CRASH';
  else if (res.timedOut) state = 'TIMEOUT';
  else if (script.length || res.stopped) state = 'SCRIPT ERROR';
  else if (unknown.length || res.status === 2) state = 'REFUSED';
  else if (!expectExit.includes(res.status) && !(capped && res.status === 1)) state = `EXIT ${res.status}`;
  const firstLine = script[0]?.text ?? (state === 'ok' ? null : errors[0] ?? (unknown[0] ? `unknown arg ${unknown[0]}` : null));
  const at = script[0]?.at ?? LOCATION.exec(errorBlock(res.out, firstLine))?.[0] ?? null;
  const errorAt = Object.fromEntries(errors.map((l) => [l, LOCATION.exec(errorBlock(res.out, l))?.[0] ?? null]));
  return { state, first: firstLine, at, scriptErrors: script.length, errors, errorAt, warnings, unknown, capped, machine };
}

/** Engine lines about the machine, not the build: no audio output device (n40 soak, 00:54: WASAPI could not open
 *  the output while the screens slept, 12 runs of 12, and the game ran on the dummy driver). Told by the `at:`
 *  line Godot prints right under the message. */
const MACHINE_AT = /^\s*at: .*\((drivers\/wasapi\/|servers\/audio\/audio_server\.cpp)/;
function machineLine(out, line) {
  const lines = String(out ?? '').split(/\r?\n/);
  const i = lines.findIndex((l) => l.trim() === line);
  return i >= 0 && MACHINE_AT.test(lines[i + 1] ?? '');
}

/** One line for a pass: the runs where the machine had no audio output (the game used the dummy driver). */
export function machineNote(results) {
  const hit = results.filter((r) => r.machine?.length);
  return hit.length ? `the machine: no audio output device in ${hit.length} of ${results.length} run(s) (WASAPI could not open it; the game ran on the dummy driver): not the build's, not counted` : null;
}

/** The line and the four under it (Godot prints `at: fn (res://x.gd:12)` below the message). */
function errorBlock(out, line) {
  if (!line) return '';
  const lines = String(out ?? '').split(/\r?\n/);
  const i = lines.findIndex((l) => l.trim() === line);
  return i < 0 ? '' : lines.slice(i, i + 5).join('\n');
}

/** Causes the hitch recorder gives a frame the build did not make slow: the whole process stalled (`outside`) or
 *  the driver / compositor held the swap chain (`present`). On a machine ten builders share these are the
 *  neighbours, so they are counted but never called the night's. */
export const NOT_OURS = ['outside', 'present'];

/** The hitch log of one run (core/log/hitch_recorder.gd: every frame over 25 ms, a session header first):
 *  {count, settled, foreign, worst: {ms, frame, tick, cause}}: `settled` = the frames after the warm-up whose cause
 *  is the game's own (script, game, flush, pump, render, pipeline, unexplained), `worst` the worst of those,
 *  `foreign` the settled frames blamed on `outside` / `present`. null = no log (no World in the tree, or the run
 *  stepped inside _ready and drew no frame). */
export function hitchSummary(text, warmup = 120) {
  if (text === null || text === undefined) return null;
  const recs = String(text).split(/\r?\n/).filter(Boolean).map((l) => { try { return JSON.parse(l); } catch { return null; } })
    .filter((r) => r && r.kind !== 'session' && typeof r.wall_ms === 'number');
  const late = recs.filter((r) => (r.frame ?? 0) > warmup);
  const own = late.filter((r) => !NOT_OURS.includes(r.cause));
  const top = [...own].sort((a, b) => b.wall_ms - a.wall_ms)[0];
  return { count: recs.length, settled: own.length, foreign: late.length - own.length, worst: top ? { ms: top.wall_ms, frame: top.frame, tick: top.tick, cause: top.cause ?? '?' } : null };
}

/** One line on presentation for a windowed pass: the runs where at least one settled frame in ten waited on the
 *  compositor (`present` / `outside`), which makes every wall time of the pass the display's, not the game's
 *  (n39 round 4: 900 frames took 90 s instead of 15). */
export function presentLine(results, frames, warmup = 120) {
  const span = Math.max(1, frames - warmup);
  const hit = results.filter((r) => r.hitches && r.hitches.foreign >= span / 10);
  if (!hit.length) return `presentation: not throttled (no run had one settled frame in ten waiting on the compositor)`;
  return `presentation THROTTLED in ${hit.length} of ${results.length} run(s): ${hit.slice(0, 6).map((r) => `${r.key} ${Math.round((100 * r.hitches.foreign) / span)} %`).join(', ')} of the settled frames waited on the compositor; wall times are the display's, not the game's`;
}

const pct = (sorted, q) => (sorted.length ? sorted[Math.min(sorted.length - 1, Math.floor(sorted.length * q))] : 0);
const round1 = (x) => Math.round(x * 10) / 10;

/** What a frame costs in one run, from the fight frame log (`--frames=<json>`, dev/bench/fight_frames.gd: the
 *  arena, the gauntlet, survival and the range write one), after the warm-up: the CPU work of a frame (every
 *  node's _process, the flush with script _draw, the render server's CPU share) and the GPU time, median and
 *  p99 in ms. These do not depend on vsync, so off against on is the night's price. null = no log. */
export function frameCost(doc, warmup = 120) {
  const n = doc?.process_ms?.length ?? 0;
  if (!doc || n <= warmup + 30) return null;
  const at = (key, i) => Number(doc[key]?.[i] ?? 0);
  const cpu = [];
  const gpu = [];
  for (let i = warmup; i < n; i++) { cpu.push(at('process_ms', i) + at('flush_ms', i) + at('render_cpu_ms', i)); gpu.push(at('render_gpu_ms', i)); }
  cpu.sort((a, b) => a - b);
  gpu.sort((a, b) => a - b);
  return { frames: n - warmup, cpu_p50: round1(pct(cpu, 0.5)), cpu_p99: round1(pct(cpu, 0.99)), gpu_p50: round1(pct(gpu, 0.5)), gpu_p99: round1(pct(gpu, 0.99)) };
}

/** Does `on` cost clearly more a frame than `off`: the median at least DOUBLE and 3 ms more, CPU or GPU. Nothing
 *  finer can be said from one run an arm on a machine ten builders share: measured 2026-12-13 03:50, the same
 *  gauntlet pair read 8.5 -> 12.4 ms (+46 %) and, five minutes later, 8.8 -> 6.3 ms (-28 %). A real price is
 *  min-of-k on a quiet machine (tools/perf). */
export const costsMore = (off, on) => Boolean(off && on && ((on.cpu_p50 >= off.cpu_p50 * 2 && on.cpu_p50 - off.cpu_p50 >= 3) || (on.gpu_p50 >= off.gpu_p50 * 2 && on.gpu_p50 - off.gpu_p50 >= 3)));

/** What an arm shows that the `off` arm of the same case does not. Mutates nothing: returns
 *  {key: {newErrors, newWarnings, baseFails, slow}}. */
export function compare(results, { hitchMs = 50, isBase = () => false } = {}) {
  const out = {};
  const base = new Map(results.filter((r) => r.arm === 'off').map((r) => [r.id, r]));
  for (const r of results) {
    const off = r.arm === 'off' ? null : base.get(r.id);
    const seen = (list) => new Set((list ?? []).map(norm));
    // A case with no `off` arm of its own (a scene that only exists with the night on) has no base run to
    // excuse an error line: every one is new, except exit noise and a line `isBase` knows is older than the
    // night (its last commit is not the night's). A run merely narrowed to leave `off` out (--arms=on) cannot
    // be judged this way and claims nothing.
    const alone = r.arm !== 'off' && r.based === false;
    // exit noise is never new: a leak report at exit is no error of a run (n40: the quick smoke on the merged lanes
    // failed 5 runs on "158 resources still in use at exit" that the off arm happened not to print)
    const fresh = (mine, theirs) => (off ? mine.filter((l) => !EXIT_NOISE.test(l) && !seen(theirs).has(norm(l)))
      : alone ? mine.filter((l) => !EXIT_NOISE.test(l) && !isBase(r.errorAt?.[l] ?? null)) : []);
    const newErrors = fresh(r.errors ?? [], off?.errors);
    const newWarnings = fresh(r.warnings ?? [], off?.warnings);
    const worst = r.hitches?.worst?.ms ?? 0;
    const offWorst = off?.hitches?.worst?.ms ?? 0;
    const slow = Boolean(off && r.hitches && off.hitches && worst > hitchMs && (worst > 2 * offWorst || r.hitches.settled > 2 * off.hitches.settled + 5));
    out[r.key] = { newErrors, newWarnings, slow, dearer: costsMore(off?.cost, r.cost), baseFails: Boolean(off && off.state !== 'ok' && off.state === r.state) };
  }
  return out;
}

/** The error lines a run with the night OFF prints (exit noise aside), one entry a distinct line and place:
 *  [{line, at, runs: [keys]}]. They are not new, so `compare` passes them: either the base's own (said, with its
 *  owner) or a line the night added and did not gate (`sharedErrors` + `ownerOf` tell which). */
export function sharedErrors(results, { isBase = () => false } = {}) {
  const seen = new Map();
  for (const r of results) {
    for (const line of r.errors ?? []) {
      if (EXIT_NOISE.test(line)) continue;
      const at = r.errorAt?.[line] ?? null;
      const key = `${norm(line)}@${at}`;
      if (!seen.has(key)) seen.set(key, { line, at, runs: [], off: false });
      const e = seen.get(key);
      e.runs.push(r.key);
      // also a line of a case with no `off` arm when the line is older than the night
      e.off = e.off || r.arm === 'off' || (r.based === false && isBase(at));
    }
  }
  return [...seen.values()].filter((e) => e.off).map(({ line, at, runs }) => ({ line, at, runs }));
}

/** `res://features/x.gd:47` as {file: 'project/features/x.gd', line: 47}, or null. */
export function location(at) {
  const m = LOCATION.exec(at ?? '');
  return m ? { file: `project/${m[1].slice(6)}`, line: Number(m[2]) } : null;
}

/** The lane that owns a failing line: the commit that last wrote it when its subject names one
 *  (`n39(<lane>): ...` or `Merge n39-<lane>`), else the ownership patterns, else the base. `blame(file, line)`
 *  returns that commit's subject (or null). */
export function ownerOf(at, { owners = [], blame = () => null, night = 'n39' } = {}) {
  const loc = location(at);
  if (!loc) return { lane: null, how: 'no file named' };
  const subject = blame(loc.file, loc.line);
  const m = subject && new RegExp(`\\b${night}\\(([a-z0-9-]+)\\)|\\b${night}-([a-z0-9]+)\\b`).exec(subject);
  if (m) return { ...loc, lane: m[1] ?? m[2], by: 'commit', how: `the line's last commit: ${subject.slice(0, 80)}` };
  const row = owners.find(([re]) => new RegExp(re).test(loc.file));
  // `older`: git names a commit for the line and it is not the night's. With no commit found (a file git does
  // not know, a line not committed yet) nothing says the line is old.
  if (row) return { ...loc, lane: row[1], by: 'folder', older: Boolean(subject), how: subject ? `its folder; the line is older than the night (last commit: ${subject.slice(0, 60)})` : 'its folder; git names no commit for the line' };
  return { ...loc, lane: 'base', by: null, older: Boolean(subject), how: subject ? `not a ${night} line (${subject.slice(0, 60)})` : 'no lane pattern matches' };
}

/** A run that is green on its own but prints an error line its `off` arm does not: the line becomes its
 *  first error, with the script location under it. Returns the results it changed. */
export function adoptNewErrors(results, diff) {
  const changed = results.filter((r) => r.state === 'ok' && diff[r.key]?.newErrors.length);
  for (const r of changed) { r.first = diff[r.key].newErrors[0]; r.at = r.errorAt?.[r.first] ?? null; }
  return changed;
}

const ms = (h) => (h === null || h === undefined ? 'none logged'
  : `${h.worst ? `${h.settled} over 25 ms, worst ${h.worst.ms.toFixed(0)} ms (tick ${h.worst.tick}, ${h.worst.cause})` : '0 over 25 ms'}${h.foreign ? `; +${h.foreign} by the compositor or the machine` : ''}`);

/** The verdict of a whole smoke: {ok, failed: [results], line}. A failure the `off` arm shares is counted
 *  apart (the base's, not the night's). */
export function verdict(results, diff, shared = []) {
  // Only a line the night's own commit wrote is "not gated"; an old line in a lane's folder is the base's.
  const ungated = shared.filter((e) => e.owner?.by === 'commit');
  const bad = results.filter((r) => r.state !== 'ok' || diff[r.key]?.newErrors.length);
  const night = bad.filter((r) => r.arm !== 'off' && !diff[r.key]?.baseFails);
  const slow = results.filter((r) => diff[r.key]?.slow);
  const dearer = results.filter((r) => diff[r.key]?.dearer);
  const first = night[0] ?? bad[0];
  const line = `smoke: ${bad.length || ungated.length ? 'FAIL' : 'PASS'}: ${results.length} run(s), ${bad.length} failed (${night.length} only with the night on), `
    + `${slow.length} with a frame-time outlier against the base`
    + (dearer.length ? `, ${dearer.length} where a frame costs clearly more (${dearer.slice(0, 3).map((r) => `${r.key} CPU ${results.find((x) => x.id === r.id && x.arm === 'off')?.cost?.cpu_p50} -> ${r.cost.cpu_p50} ms`).join(', ')})` : '')
    + (ungated.length ? `, ${ungated.length} error line(s) of the night printed with the night OFF (${[...new Set(ungated.map((e) => e.owner.lane))].join(', ')})` : '')
    + (shared.length > ungated.length ? `, ${shared.length - ungated.length} error line(s) the base prints too` : '')
    + (first ? `; first: ${first.key} ${first.state === 'ok' ? 'NEW ERROR' : first.state}${first.at ? ` at ${first.at}` : ''}${first.owner?.lane ? ` (${first.owner.lane})` : ''}` : '');
  return { ok: !bad.length && !ungated.length, failed: bad, night, slow, ungated, line };
}

/** The report the director reads: the verdict, what failed with its first line and owner, then every run. */
export function report({ results, diff, head, covers = [], line, shared = [] }) {
  const v = verdict(results, diff, shared);
  const p = [`# Smoke ${head.when}`, '', `\`${line ?? v.line}\``, '', `Tree \`${head.tree}\`, branch \`${head.branch}\` at \`${head.sha}\`, ${head.display}, ${head.frames} frames a run at a fixed 60 fps, ${head.seconds} s in all.`, ''];
  for (const c of covers) p.push(`- ${c}`);
  p.push('', '## What failed', '');
  if (!v.failed.length) p.push('Nothing: no script error, no crash, no timeout, no refused flag, no error line the base does not also print.', '');
  for (const r of v.failed) {
    const d = diff[r.key] ?? {};
    p.push(`### ${r.key}: ${r.state === 'ok' ? 'NEW ERROR LINE' : r.state}${d.baseFails ? ' (the base fails the same way: not the night\'s)' : r.arm === 'off' ? ' (with the night OFF)' : ''}`, '',
      `- mode: ${r.title}`, `- line: \`${r.command}\``,
      `- first error: \`${(r.first ?? d.newErrors?.[0] ?? 'none printed').replace(/`/g, "'")}\``,
      `- where: ${r.at ? `\`${r.at}\`` : 'no script location in the log'}`,
      `- owner: ${r.owner?.lane ? `**${r.owner.lane}** (${r.owner.how})` : 'unknown'}`,
      `- log: \`${r.log}\``, '');
  }
  if (shared.length) {
    p.push('## Error lines printed with the night off too', '', 'Not new with the night, so no run fails on them. The owner is the lane of the commit that last wrote the line: a lane of this night means the line is NOT GATED.', '');
    for (const e of shared) {
      p.push(`- \`${e.line.replace(/`/g, "'").slice(0, 200)}\`${e.at ? ` at \`${e.at}\`` : ''}: ${e.owner?.by === 'commit' ? `**NOT GATED, ${e.owner.lane}** (${e.owner.how})` : `the base's${e.owner?.by === 'folder' ? `, in ${e.owner.lane}'s folder` : ''}${e.owner?.how ? ` (${e.owner.how.replace(/^its folder; /, '')})` : ''}`}; in ${e.runs.length} run(s): ${e.runs.slice(0, 6).join(', ')}${e.runs.length > 6 ? ', ...' : ''}`);
    }
    p.push('');
  }
  if (v.slow.length) {
    p.push('## Frame-time outliers against the base', '');
    for (const r of v.slow) p.push(`- ${r.key}: ${ms(r.hitches)}; the base: ${ms(results.find((x) => x.id === r.id && x.arm === 'off')?.hitches)}`);
    p.push('');
  }
  const priced = results.filter((r) => r.cost);
  if (priced.length) {
    p.push('## What a frame costs, the night off against on', '', 'From the fight frame log, after the warm-up, in ms: the CPU work of a frame (every `_process`, the flush with script `_draw`, the render server\'s CPU share) and the GPU time. Neither waits for vsync. ONE run an arm: on a machine other builders share the same pair has read +46 % and then -28 %, so only a median that doubles and gains 3 ms is called **dearer**; anything finer needs min-of-k on a quiet machine.', '',
      '| run | frames | CPU median | CPU p99 | GPU median | GPU p99 | |', '|---|---|---|---|---|---|---|');
    for (const r of priced) p.push(`| ${r.key} | ${r.cost.frames} | ${r.cost.cpu_p50} | ${r.cost.cpu_p99} | ${r.cost.gpu_p50} | ${r.cost.gpu_p99} | ${diff[r.key]?.dearer ? '**dearer**' : ''} |`);
    p.push('');
  }
  p.push('## Every run', '', '| run | state | exit | s | script errors | new error lines | new warnings | frames over 25 ms |', '|---|---|---|---|---|---|---|---|');
  for (const r of results) {
    const d = diff[r.key] ?? {};
    p.push(`| ${r.key} | ${r.state}${d.slow ? ' SLOW' : ''} | ${r.status} | ${r.seconds} | ${r.scriptErrors} | ${d.newErrors?.length ?? 0} | ${d.newWarnings?.length ?? 0} | ${ms(r.hitches)} |`);
  }
  const warn = results.filter((r) => diff[r.key]?.newWarnings.length);
  if (warn.length) {
    p.push('', '## Warnings only the night prints', '');
    for (const r of warn) p.push(`- ${r.key}: \`${diff[r.key].newWarnings[0].replace(/`/g, "'").slice(0, 200)}\`${diff[r.key].newWarnings.length > 1 ? ` (+${diff[r.key].newWarnings.length - 1})` : ''}`);
  }
  return `${p.join('\n')}\n`;
}
