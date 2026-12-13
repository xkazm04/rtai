#!/usr/bin/env node
// One command for a game film: a named shot, always with its scene, loadout, fixed seed and fixed
// step; ids and flags checked against the tree before anything launches; tick-exact stills and
// per-tick numbers from dev/frames/film_probe.gd; one verdict: pass, fail or unverifiable.
//   node tools/film/film.mjs <shot> --out=<dir> [--ticks=<n>] [--stills=<t,t-t>] [--on=fire:3+4,kill:1+6] [--view=combo]
//     [--ppm=48] [--lock=auto|spawn|trigger|at:<tick>|<x,y>|off] [--seed=<n>] [--res=1280x800] [--movie] [--no-movie] [--tree=<dir>|--rev=<commit> [--native=donor]] [--victim=<kind>] [--feel=auto|on|off]
//     [--timeout=<s>] [--keep-going] [--dry-run] [-- <extra game flags>]
// Exit: 0 pass, 1 fail (the run broke), 2 usage (nothing launched), 3 unverifiable (it ran, but the
// numbers or stills it was asked for do not exist).
// --rev films a commit in compare's snapshot (probe injected, same native guard): a queue of films then
// runs one commit while the tree is edited (n15 combat: an edit mid-queue killed 4 films with SCRIPT ERROR).
import { existsSync, mkdirSync, readFileSync, readdirSync, renameSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { spawnSync, execFileSync } from 'node:child_process';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { importErrors, staleAssets, touchStale } from '../lib/asset_cache.mjs';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { verdict } from '../lib/dev_verdict.mjs';
import { autoLock, checkFlags, checkId, checkVictim, godotArgs, parseOn, parseShot, parseStills, shotLabel, triggeredTicks, victimDrawn, victimSaid } from './shots.mjs';
import { filmedRoot, resolveSide as sideOf } from './side.mjs';
import { subjectRow } from './subject.mjs';

/** A file this run wrote may carry an mtime up to a clock tick before `startedAt`: Linux stamps files from
 *  the kernel's coarse clock (CI failed 2026-11-10 with 2 ms). A stale file is minutes old, never 1 s. */
export const FRESH_SLACK_MS = 1000;

export const EXIT = { pass: 0, fail: 1, usage: 2, unverifiable: 3 };
const USAGE = 'usage: node tools/film/film.mjs <shot> --out=<dir> [--ticks=<n>] [--stills=<t,t-t>] [--on=fire:3+4,kill:1+6] [--view=combo] '
  + '[--ppm=48] [--lock=auto|spawn|trigger|at:<tick>|<x,y>|off] [--seed=<n>] [--res=1280x800] [--movie] [--no-movie] [--tree=<dir>|--rev=<commit> [--native=donor]] [--victim=<kind>] [--feel=auto|on|off] [--timeout=<s>] [--keep-going] [--dry-run] [-- flags]';
const VALUE = new Set(['out', 'ticks', 'stills', 'on', 'view', 'ppm', 'lock', 'seed', 'res', 'tree', 'timeout', 'subject', 'victim', 'feel', 'rev', 'native']);
const SWITCH = new Set(['movie', 'no-movie', 'dry-run', 'keep-going']);
const DEFAULTS = { subject: 'rivet', view: 'combo', ppm: '48', lock: 'auto', seed: '20261109', res: '1280x800', timeout: '900', feel: 'auto' };

/** {shotText, flags, extra} or {error}. */
export function parseArgv(argv) {
  const flags = { ...DEFAULTS };
  let shotText = null;
  const dash = argv.indexOf('--');
  const extra = dash >= 0 ? argv.slice(dash + 1) : [];
  for (const a of dash >= 0 ? argv.slice(0, dash) : argv) {
    const m = /^--([a-z-]+)(?:=(.*))?$/.exec(a);
    if (m && SWITCH.has(m[1]) && m[2] === undefined) flags[m[1]] = true;
    else if (m && VALUE.has(m[1]) && m[2]) flags[m[1]] = m[2];
    else if (!a.startsWith('-') && shotText === null) shotText = a;
    else return { error: `film: bad argument ${a}` };
  }
  return { shotText, flags, extra };
}

/** Everything checkable before a launch: {shot, opts} or {error}. */
export function plan(flags, shotText, extra) {
  if (!flags.out) return { error: 'film: --out=<dir> is required' };
  const shot = parseShot(shotText);
  if (shot.error) return { error: `film: ${shot.error}` };
  const tree = resolve(flags.tree ?? filmedRoot());
  if (!existsSync(join(tree, 'project', 'project.godot'))) return { error: `film: ${tree} has no project/project.godot` };
  const stills = parseStills(flags.stills);
  if (stills.error) return { error: `film: ${stills.error}` };
  const on = parseOn(flags.on);
  if (on.error) return { error: `film: ${on.error}` };
  if (shot.shot.script && on.length) return { error: 'film: quest1 has no probe, so --on cannot see its shots' };
  if (flags.lock === 'trigger' && !on.length) return { error: 'film: --lock=trigger needs --on=<what to wait for>' };
  if (shot.shot.script && (!stills.length || stills.some((t) => t % 2 !== 0))) {
    return { error: 'film: quest1 needs --stills=<even ticks> (its recorder saves on even ticks only)' };
  }
  const ticks = shot.shot.script ? Math.max(...stills) + 1
    : Number(flags.ticks ?? Math.max(shot.shot.ticks, Math.max(0, ...stills) + 120));
  if (!Number.isInteger(ticks) || ticks <= 0) return { error: `film: --ticks must be a positive integer, got ${flags.ticks}` };
  if (stills.some((t) => !Number.isInteger(t) || t < 0 || t >= ticks)) return { error: `film: --stills must be ticks below ${ticks}` };
  if (!/^\d+x\d+$/.test(flags.res)) return { error: `film: --res must be WxH, got ${flags.res}` };
  if (!/^(auto|spawn|trigger|off|at:\d+|-?\d+(\.\d+)?,-?\d+(\.\d+)?)$/.test(flags.lock)) return { error: `film: --lock must be auto, spawn, trigger, off, at:<tick> or x,y, got ${flags.lock}` };
  const lock = flags.lock === 'auto' ? autoLock(shot.shot, stills.length ? Math.min(...stills) : null, on.length > 0) : flags.lock;
  if (extra.some((a) => a.split('=')[0] === '--victim')) return { error: 'film: give --victim=<kind> before the --, so the film checks the kind and the run' };
  const feel = flags.feel ?? 'auto'; // compare.mjs plans each side with its own flags, not film's DEFAULTS
  if (!/^(auto|on|off)$/.test(feel)) return { error: `film: --feel must be auto, on or off, got ${feel}` };
  if (extra.some((a) => a.split('=')[0] === '--feel')) return { error: 'film: give --feel=on|off before the --: the game reads the FIRST --feel=, and a locked film already passed --feel=off' };
  const victim = flags.victim ?? null;
  const game = victim === null ? extra : [...extra, `--victim=${victim}`];
  const bad = [...(shot.shot.needs ? [checkId(shot.shot.needs, shot.arg, tree)] : []), checkId('view', flags.view, tree),
    ...(victim === null ? [] : [checkVictim(victim, shot, tree)]), ...checkFlags(extra, tree)].filter(Boolean);
  if (bad.length) return { error: bad.map((b) => `film: ${b}`).join('\n') };
  if (!shot.shot.script && !existsSync(join(tree, 'project/dev/frames/film_probe.gd'))) {
    return { error: `film: ${tree} has no dev/frames/film_probe.gd (older than the kit): film a commit with tools/film/compare.mjs, which injects it` };
  }
  if (flags.subject !== undefined && !/^(rivet|hostile|dead|kill|id:\d+)$/.test(flags.subject)) return { error: `film: --subject must be rivet, hostile, dead, kill or id:<n>, got ${flags.subject}` };
  for (const key of ['timeout', 'ppm']) {
    if (flags[key] !== undefined && !(Number(flags[key]) > 0)) return { error: `film: --${key} must be a positive number, got ${flags[key]}` };
  }
  const dir = resolve(flags.out);
  // A movie costs real time (combat measured about 1.5 fps with Godots running beside it), so stills skip it unless asked.
  const wantMovie = flags.movie === true || (!stills.length && !on.length && !flags['no-movie']);
  const movie = wantMovie && !shot.shot.script ? join(dir, `${shotLabel(shot)}.avi`) : null;
  return { shot, opts: { tree, dir, ticks, stills, on, onText: flags.on ?? '', movie, extra: game, victim, view: flags.view, ppm: flags.ppm, lock, feel,
    subject: flags.subject ?? 'rivet', seed: flags.seed, res: flags.res, timeoutMs: Number(flags.timeout) * 1000, label: shotLabel(shot),
    noProbe: Boolean(shot.shot.script), keepGoing: flags['keep-going'] === true } };
}

const gitHead = (tree) => {
  try {
    const head = execFileSync('git', ['-C', tree, 'rev-parse', 'HEAD'], { encoding: 'utf8', windowsHide: true }).trim();
    const dirty = execFileSync('git', ['-C', tree, 'status', '--porcelain', '--', 'project'], { encoding: 'utf8', windowsHide: true }).trim();
    return { head, dirty: dirty.length > 0 };
  } catch { return { head: null, dirty: null }; }
};

/** ffmpeg AVI -> mp4 beside it; the AVI goes after a good encode. Returns the mp4, or null. */
function encode(avi) {
  if (!existsSync(avi)) return null;
  const mp4 = avi.replace(/\.avi$/, '.mp4');
  const r = spawnSync('ffmpeg', ['-y', '-loglevel', 'error', '-i', avi, '-c:v', 'libx264', '-pix_fmt', 'yuv420p', '-crf', '18', mp4], { windowsHide: true });
  if (r.status !== 0) return null;
  rmSync(avi, { force: true });
  return mp4;
}

/** A shot without the probe (quest 1): pass means every still exists and is from this run. */
function judgeStills(opts, startedAt) {
  const reasons = [];
  for (const t of opts.stills) {
    const from = join(opts.dir, `still_${t}_${opts.ppm}.png`);
    if (!existsSync(from) || statSync(from).mtimeMs + FRESH_SLACK_MS < startedAt) { reasons.push(`no still at tick ${t}`); continue; }
    renameSync(from, join(opts.dir, `t${t}.png`));
  }
  return { outcome: reasons.length ? 'unverifiable' : 'pass', reasons, probe: null };
}

/** Reads what the run wrote: what is missing is a reason, never a default. */
export function judge(res, opts, startedAt) {
  const v = verdict(res, {});
  if (!v.ok) return { outcome: 'fail', reasons: [v.line], probe: null };
  if (opts.noProbe) return judgeStills(opts, startedAt);
  const file = join(opts.dir, 'probe.json');
  if (!existsSync(file) || statSync(file).mtimeMs + FRESH_SLACK_MS < startedAt) {
    return { outcome: 'unverifiable', reasons: ['the probe wrote no probe.json in this run'], probe: null };
  }
  let probe = null;
  try { probe = JSON.parse(readFileSync(file, 'utf8')); } catch { /* a run killed mid-write leaves half a file */ }
  if (!probe || !Array.isArray(probe.rows)) return { outcome: 'unverifiable', reasons: ['probe.json is damaged or empty'], probe: null };
  const reasons = [];
  if (!probe.rows.length) reasons.push('probe.json has no ticks');
  const [w, h] = opts.res.split('x').map(Number);
  if (probe.view?.[0] !== w || probe.view?.[1] !== h) reasons.push(`the run drew ${probe.view?.join('x')}, not the asked ${opts.res}`);
  const fired = triggeredTicks(opts.on ?? [], probe.events, opts.ticks);
  reasons.push(...fired.reasons);
  const seen = new Set(probe.stills ?? []);
  const wanted = [...new Set([...opts.stills, ...fired.ticks])].sort((a, b) => a - b);
  for (const t of wanted) {
    const png = join(opts.dir, `t${t}.png`);
    if (!seen.has(t) || !existsSync(png) || statSync(png).mtimeMs + FRESH_SLACK_MS < startedAt) { reasons.push(`no still at tick ${t}`); continue; }
    const who = subjectRow(probe.rows.find((r) => r.tick === t), opts.subject, { probe, ppm: Number(opts.ppm), view: probe.view });
    if (!who) reasons.push(`no ${opts.subject} in the numbers at tick ${t}`);
    else if (!who.on_screen) reasons.push(`${opts.subject} is off screen at tick ${t} (${(who.screen ?? []).map((n) => Math.round(n)).join(', ')})`);
  }
  if (opts.victim) {
    const said = victimSaid(res.out);
    if (said === null) reasons.push(`the run never said its victim (no "gunplay: lone victim <kind>" line), so ${opts.victim} is not seen`);
    else if (said !== opts.victim) reasons.push(`the run's victim was ${said}, not the asked ${opts.victim}`);
    else if (probe.events?.kill?.length) { const drawn = victimDrawn(probe, opts.victim); if (drawn) reasons.push(drawn); }
  }
  return { outcome: reasons.length ? 'unverifiable' : 'pass', reasons, probe, stills: wanted };
}

/** Films one shot. Tests can supply the runner and the asset state it should see. */
export async function filmOne({ shot, opts }, { runner = runGodot, checkAssets = staleAssets } = {}) {
  mkdirSync(opts.dir, { recursive: true });
  for (const name of readdirSync(opts.dir)) if (/^t\d+\.png$/.test(name)) rmSync(join(opts.dir, name), { force: true });
  rmSync(join(opts.dir, 'probe.json'), { force: true });
  const project = join(opts.tree, 'project');
  const stale = checkAssets(project, { onFirstScan: () => console.error('film: first asset check in this tree, hashing every source once (up to a minute beside other lanes)') });
  if (stale.pointers?.length) return { outcome: 'fail', reasons: [`${stale.pointers.length} asset(s) are Git LFS pointers, not images (${stale.pointers.slice(0, 5).join(', ')}): restore with \`git checkout -- <png> <png>.import\`; nothing imported or filmed`], probe: null, mp4: null, manifest: null };
  if (stale.count) {
    console.error(`film: ${stale.count} asset(s) changed since the last import (${stale.sample.join(', ')}): running --import, or the film draws the old pixels`);
    touchStale(project);
    const imported = await runner(['--import'], { timeoutMs: opts.timeoutMs, name: 'import', cwd: opts.tree, ensure: false });
    if (imported.status !== 0 || imported.timedOut) return { outcome: 'fail', reasons: [`--import failed: ${describe(imported)}`], probe: null, mp4: null, manifest: null };
    const bad = importErrors(imported.out);
    if (bad.length) return { outcome: 'fail', reasons: [`--import exited 0 but an asset did not import: ${bad.slice(0, 3).map((l) => l.trim()).join(' | ')}`], probe: null, mp4: null, manifest: null };
    const still = checkAssets(project);
    if (still.count) return { outcome: 'unverifiable', reasons: [`${still.count} asset(s) still do not match their import after --import (${still.sample.join(', ')}): this film would draw the old pixels`], probe: null, mp4: null, manifest: null };
  }
  const args = godotArgs(shot, opts);
  const startedAt = Date.now();
  const res = await runner(args, { headless: false, timeoutMs: opts.timeoutMs, name: `film-${opts.label}`, cwd: opts.tree,
    stopOn: opts.keepGoing ? null : SCRIPT_ERROR });
  writeFileSync(join(opts.dir, 'film.log'), `# ${args.join(' ')}\n# ${describe(res)}\n${res.out}`);
  const judged = judge(res, opts, startedAt);
  const mp4 = opts.movie && judged.outcome !== 'fail' ? encode(opts.movie) : null;
  if (opts.movie && !mp4 && judged.outcome === 'pass') {
    judged.outcome = 'unverifiable';
    judged.reasons.push('the movie did not encode');
  }
  const manifest = { schema: 'gtai.film/1', shot: opts.label, outcome: judged.outcome, reasons: judged.reasons, ...gitHead(opts.tree),
    tree: opts.tree, ticks: opts.ticks, stills: judged.stills ?? opts.stills, on: opts.onText, victim: opts.victim ?? null, events: judged.probe?.events ?? null, view: opts.view, ppm: opts.ppm, lock: opts.lock, seed: opts.seed,
    res: opts.res, mp4, ran: describe(res), timeout_s: opts.timeoutMs / 1000, args };
  writeFileSync(join(opts.dir, 'film.json'), `${JSON.stringify(manifest, null, 1)}\n`);
  return { ...judged, mp4, manifest };
}

/** "fire at 214 230 ... (31); kill at 402": what a builder otherwise guesses one launch at a time. */
export function eventLine(events) {
  if (!events) return '';
  const list = (name, ts) => `${name} at ${ts.length ? ts.slice(0, 12).join(' ') : 'no tick'}${ts.length > 12 ? ` ... (${ts.length})` : ''}`;
  return [list('fire', events.fire ?? []), list('kill', events.kill ?? [])].join('; ');
}

/** `--rev=<commit>`: sets flags.tree to that commit's film snapshot. {} / {line} or {error}. */
export function pinRev(flags, resolveSide = null) {
  if (flags.native !== undefined && flags.native !== 'donor') return { error: `film: --native takes only donor, got ${flags.native}` };
  if (flags.rev === undefined) return flags.native === undefined ? {} : { error: 'film: --native=donor goes with --rev=<commit>' };
  if (flags.tree !== undefined) return { error: 'film: give --rev=<commit> or --tree=<dir>, not both' };
  const side = (resolveSide ?? sideOf)(flags.rev, { native: flags.native });
  if (side.error) return { error: side.error.replace(/^compare:/, 'film:') };
  flags.tree = side.tree;
  const where = side.snapshot ? `snapshot ${side.label} at ${side.tree} (removed when the last run using it ends; GTAI_SNAPSHOT_KEEP_MIN=<n> keeps it n minutes for a queue of films)` : `the worktree ${side.tree}`;
  return { line: `film: --rev=${flags.rev} films ${where}` };
}

/** Uncommitted project/ paths of a tree (git status), [] when clean or not a git tree. */
export function dirtyPaths(tree) {
  try {
    return execFileSync('git', ['-C', tree, 'status', '--porcelain', '--', 'project'], { encoding: 'utf8', windowsHide: true })
      .split('\n').filter(Boolean).map((l) => l.slice(3));
  } catch { return []; }
}

/** The warning a live-tree film prints when its project/ has uncommitted edits, or null. */
export function dirtyLine(paths) {
  if (!paths.length) return null;
  return `film: ${paths.length} uncommitted project/ path(s) (${paths.slice(0, 3).join(', ')}${paths.length > 3 ? ', ...' : ''}): `
    + 'the run reads them as they stand when Godot loads them; to queue films while you edit, commit and film --rev=HEAD';
}

export async function main(argv, { out = console.log, err = console.error, runner, resolveSide = null, dirty = dirtyPaths } = {}) {
  const parsed = parseArgv(argv);
  if (parsed.error) { err(`${parsed.error}\n${USAGE}`); return EXIT.usage; }
  const pinned = pinRev(parsed.flags, resolveSide);
  if (pinned.error) { err(`${pinned.error}\n${USAGE}`); return EXIT.usage; }
  if (pinned.line) out(pinned.line);
  const planned = plan(parsed.flags, parsed.shotText, parsed.extra);
  if (planned.error) { err(`${planned.error}\n${USAGE}`); return EXIT.usage; }
  out(`film: godot --path project ${godotArgs(planned.shot, planned.opts).join(' ')}`);
  const warn = parsed.flags.rev === undefined ? dirtyLine(dirty(planned.opts.tree)) : null;
  if (warn) out(warn);
  if (parsed.flags['dry-run']) { out('film: dry run, nothing launched'); return EXIT.pass; }
  const r = await filmOne(planned, { runner });
  const happened = eventLine(r.probe?.events);
  if (happened) out(`film: ${happened}`);
  out(`film: ${r.outcome.toUpperCase()}${r.reasons.length ? `: ${r.reasons.join('; ')}` : ''}; ${join(planned.opts.dir, 'film.json')}`);
  if (warn && r.outcome === 'fail') out('film: this tree had uncommitted project/ edits (above): if one broke a script, commit it and film --rev=HEAD');
  return EXIT[r.outcome];
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
