#!/usr/bin/env node
// Everything a judge needs about ONE lane that has come back, from one command: a page of text under 120 lines
// and at most three pictures. It reads git objects and the masters folder and writes only into --out.
//   node tools/night/judge.mjs <lane> [--night=n45] [--base=int-n45] [--masters=<dir>] [--out=<dir>] [--owns=a,b] [--pairs=<name,...>] [--no-pictures]
//   node tools/night/judge.mjs <lane> --merge --message="<text>" [--busy=<file,...>] [--owns=a,b] [--far]
// The page: (1) commits, files by folder, files outside what the lane owns, a dirty tree, whether it merges (git
// merge-tree), its switches (row, kind, default, sim; default-on sim rows missing in state_guard.gd); (2) off left,
// on right: one sheet per pair of films, 12 pictures a side at the same times, and one picture with the pairs of
// stills (`_off`/`_on`, `_before`/`_after`, also inside a name; --pairs picks others); (3) smells with file and
// line; (4) the reached tests as ready commands, not run: the near unit files (changed, or naming what changed),
// and all that the test map reaches (one file further, often hundreds). Without --owns the brief's **Owns:** line is read
// (`gtai-<night>/briefs/<lane>.md` beside the main checkout), roughly. A lane the base holds already is judged
// against the first parent of the merge that brought it. The page is also <out>/judge.txt, the commands commands.txt.
// --merge: only when (1) is clean, no --busy file exists and the base's worktree is clean and on --base: `git merge
// --no-ff` there with --message, then lint, the near unit files (--far: all reached) and the reached scenarios side by side
// through the governor (two engines at most). Never a push, never main, never a reset: a red one stays, and is named.
// Exit: 0 nothing to look at (or merged and green), 1 something named in the last line, 2 usage or a refusal.
import { spawn, spawnSync } from 'node:child_process';
import { createWriteStream, existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { drawText } from '../film/font.mjs';
import { filmedRoot } from '../film/side.mjs';
import { gitIn } from '../merge/preview.mjs';
import { changedFlags } from '../flags/diff.mjs';
import { privateUsers, sideBySide, staggerMs } from '../tests/engines.mjs';
import { mastersOf } from './collect.mjs';
import { REGISTRY, byFolder, diffOf, meets, outside, ownsOf, questFiles, reached, show, sides, smells, switches } from './judge_lib.mjs';
import { git, intBranch, laneBranch, parseFlags, porcelainPath, worktrees } from './lib.mjs';
import { failing } from './rehearse.mjs';

const USAGE = 'usage: node tools/night/judge.mjs <lane> [--night=n45] [--base=int-<night>] [--masters=<dir>] [--out=<dir>] [--owns=<a,b>] [--pairs=<name,...>] [--no-pictures]\n'
  + '       node tools/night/judge.mjs <lane> --merge --message="<text>" [--busy=<file,...>] [--owns=<a,b>] [--far]';
const SPEC = { night: 'value', base: 'value', masters: 'value', out: 'value', owns: 'value', pairs: 'value', 'no-pictures': 'switch', merge: 'switch', message: 'value', busy: 'value', far: 'switch' };
export const PAGE_LINES = 118;
const MAX_PICTURES = 3;
const FRAMES = 12;
const list = (v) => (v ?? '').split(',').filter(Boolean);
/** At most `n` lines, the last one saying how many are left out. */
const capped = (lines, n) => (lines.length <= n ? lines : [...lines.slice(0, n - 1), `  ... ${lines.length - n + 1} more`]);

// --- the pictures -------------------------------------------------------------------------------------------

const SIDE = /(^|[_-])(off|before|on|after)(?=[_.-])/;
/** Files that are two sides of one thing, in the order `order` (frames.json) names them: {pairs: [{name, off, on, film}], single}. */
export function pairsOf(names, order = []) {
  const media = names.filter((n) => /\.(mp4|webm|jpe?g|png)$/i.test(n));
  const lead = media.filter((n) => !(/_page\./.test(n) && media.includes(n.replace('_page.', '.'))));
  const rank = (n) => (order.includes(n) ? order.indexOf(n) : order.length);
  const groups = new Map();
  for (const n of lead.sort((a, b) => rank(a) - rank(b) || a.localeCompare(b))) {
    const m = SIDE.exec(n);
    if (!m) continue;
    const words = ['off', 'on'].includes(m[2]) ? 'off/on' : 'before/after';
    const key = `${n.slice(0, m.index)}|${n.slice(m.index + m[0].length)}|${words}`;
    const g = groups.get(key) ?? { name: n.replace(SIDE, '').replace(/\.\w+$/, '').replace(/^[_-]/, '') || words, film: /\.(mp4|webm)$/i.test(n) };
    g[['off', 'before'].includes(m[2]) ? 'off' : 'on'] = n;
    groups.set(key, g);
  }
  const all = [...groups.values()];
  return { pairs: all.filter((g) => g.off && g.on), single: all.filter((g) => !g.off || !g.on).map((g) => g.off ?? g.on) };
}

const probe = (file) => {
  const r = spawnSync('ffprobe', ['-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=width,height,r_frame_rate:format=duration', '-of', 'json', file], { encoding: 'utf8', windowsHide: true });
  const j = JSON.parse(r.stdout || '{}');
  if (!j.streams?.[0]) throw new Error(`ffprobe reads no picture in ${file}${r.error ? ` (${r.error.message})` : ''}`);
  const [n, d] = String(j.streams[0].r_frame_rate).split('/').map(Number);
  const s = Number(j.format?.duration) || 0;
  return { w: j.streams[0].width, h: j.streams[0].height, s, last: Math.max(0, s - (n > 0 && d > 0 ? d / n : 0)) }; // `last`: its last picture begins there
};

/** One picture out of `file` (at `at` seconds, or a still) as raw rgb24, fitted into w x h. */
const frame = (file, at, w, h) => new Promise((ok, no) => {
  const seek = at === null ? [] : ['-ss', at.toFixed(3)];
  const p = spawn('ffmpeg', ['-v', 'error', '-nostdin', '-threads', '2', ...seek, '-i', file, '-frames:v', '1',
    '-vf', `scale=${w}:${h}:force_original_aspect_ratio=decrease,pad=${w}:${h}:-1:-1:color=0x181818`, '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], { windowsHide: true, stdio: ['ignore', 'pipe', 'ignore'] });
  const parts = [];
  p.stdout.on('data', (b) => parts.push(b));
  p.on('error', no);
  p.on('close', () => { const b = Buffer.concat(parts); if (b.length === w * h * 3) ok(b); else no(new Error(`no picture at ${at ?? 0} s of ${file}`)); });
});

/** `cells` ({file, at, x, y, w, h, text}) on one dark sheet, written as a jpg; three ffmpeg at a time. */
async function sheet(cells, out) {
  const width = Math.max(...cells.map((c) => c.x + c.w)) + 4;
  const height = Math.max(...cells.map((c) => c.y + c.h)) + 4;
  const px = Buffer.alloc(width * height * 3, 0x18);
  const todo = [...cells];
  const work = async () => {
    for (let c = todo.shift(); c; c = todo.shift()) {
      const img = await frame(c.file, c.at, c.w, c.h);
      for (let y = 0; y < c.h; y++) img.copy(px, ((c.y + y) * width + c.x) * 3, y * c.w * 3, (y + 1) * c.w * 3);
      drawText(px, width, c.x, c.y - 18, c.w, c.text);
    }
  };
  await Promise.all([work(), work(), work()]);
  const r = spawnSync('ffmpeg', ['-v', 'error', '-y', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-s', `${width}x${height}`, '-i', '-', '-frames:v', '1', '-q:v', '3', out], { input: px, windowsHide: true });
  if (r.status !== 0) throw new Error(`ffmpeg did not write ${out}: ${String(r.stderr).slice(0, 200)}`);
}

/** The times of the `n` pictures of a side: the middle of n equal parts of the shorter film. */
export const timesOf = (a, b, n = FRAMES) => Array.from({ length: n }, (_, i) => ((i + 0.5) * Math.min(a, b)) / n);

async function filmSheet(dir, pair, out) {
  const [a, b] = [probe(join(dir, pair.off)), probe(join(dir, pair.on))];
  const [w, cols] = [400, 3];
  const h = Math.round((w * a.h) / a.w);
  const cells = ['off', 'on'].flatMap((side, s) => timesOf(a.last, b.last).map((at, i) => ({ file: join(dir, pair[side]), at, w, h,
    x: 4 + s * (cols * (w + 4) + 16) + (i % cols) * (w + 4), y: 22 + Math.floor(i / cols) * (h + 22), text: `${side} ${at.toFixed(1)} S` })));
  await sheet(cells, out);
  return Math.abs(a.s - b.s) > 0.1 ? `; NOT the same length (${a.s.toFixed(1)} and ${b.s.toFixed(1)} s)` : '';
}

async function stillSheet(dir, pairs, out) {
  const cells = [];
  let y = 22;
  for (const p of pairs) {
    const [a, b] = [probe(join(dir, p.off)), probe(join(dir, p.on))];
    const w = 960;
    const h = Math.min(1200, Math.round((w * Math.max(a.h / a.w, b.h / b.w))));
    cells.push({ file: join(dir, p.off), at: null, x: 4, y, w, h, text: `off ${p.name}` }, { file: join(dir, p.on), at: null, x: w + 20, y, w, h, text: `on ${p.name}` });
    y += h + 26;
  }
  await sheet(cells, out);
}

/** The lane's pictures: {lines, files}. Films first, one picture kept for the stills when there are any. */
export async function pictures(dir, outDir, wanted = []) {
  const left = mastersOf(dir);
  if (!left.exists) return { lines: [`  no masters folder (${dir})`], files: [] };
  const found = pairsOf(readdirSync(dir), left.frames.map((f) => f.file));
  const chosen = wanted.length ? found.pairs.filter((p) => wanted.includes(p.name)) : found.pairs;
  const [films, stills] = [chosen.filter((p) => p.film), chosen.filter((p) => !p.film)];
  const shown = films.slice(0, MAX_PICTURES - (stills.length ? 1 : 0));
  const row = stills.slice(0, 3);
  const lines = left.problem ? [`  ${left.problem}`] : [];
  const files = [];
  const make = async (file, what, draw) => {
    try { const note = await draw(join(outDir, file)); files.push(join(outDir, file)); lines.push(`  ${join(outDir, file).replace(/\\/g, '/')}: ${what}${note ?? ''}`); } catch (e) { lines.push(`  FAILED ${file}: ${e.message}`); }
  };
  for (const p of shown) await make(`film_${p.name}.jpg`, `${p.off} | ${p.on}`, (o) => filmSheet(dir, p, o));
  if (row.length) await make('stills.jpg', `stills: ${row.map((p) => p.name).join(', ')}`, (o) => stillSheet(dir, row, o));
  const rest = found.pairs.filter((p) => !shown.includes(p) && !row.includes(p)).map((p) => p.name);
  if (rest.length) lines.push(`  not shown (--pairs=<name,...>): ${rest.join(', ')}`);
  if (found.single.length) lines.push(`  one side only: ${found.single.join(', ')}`);
  if (!found.pairs.length) lines.push(`  no off/on pair among ${left.frames.length} take(s) in ${dir}`);
  return { lines, files, failed: lines.some((l) => l.startsWith('  FAILED')) };
}

// --- the page -----------------------------------------------------------------------------------------------

/** Everything git says about the lane, as data. `stops` keep a merge away, `looks` want an eye. */
export function readLane({ here, night, branch, base, owns, brief }) {
  const g = gitIn(here);
  const s = sides(g, base, branch);
  if (s.error) return s;
  const fork = g(['merge-base', s.base, s.tip]).stdout.trim();
  const diff = diffOf(g, s.base, s.tip);
  const files = diff.map((f) => f.file);
  const meet = meets(g, s.base, s.tip);
  const tree = worktrees(here).find((w) => w.branch === branch)?.path ?? null;
  const dirty = tree ? git(tree, ['status', '--porcelain']).stdout.split('\n').filter(Boolean).map(porcelainPath) : [];
  const owned = owns.length ? owns : ownsOf(brief ?? '');
  const out = owned.length ? outside(diff, owned, branch) : [];
  const sw = switches(g, { fork, tip: s.tip, tree: meet.tree, branch, night, diff });
  const commits = g(['log', '--no-merges', '--format=%h %s', `${s.base}..${s.tip}`]).stdout.split('\n').filter(Boolean);
  const report = g(['ls-tree', '-r', '--name-only', s.tip, '--', 'docs/night']).stdout.split('\n').some((p) => p.endsWith(`/${branch}/REPORT.md`));
  const bad = smells(g, diff, fork, s.tip);
  const flags = changedFlags(show(g, fork, REGISTRY), show(g, s.tip, REGISTRY));
  const tests = reached(here, meet.tree, files, flags);
  const quest = questFiles(files);
  const guard = sw.problems.filter((p) => p.includes('comparison_flags'));
  const stops = [quest.length ? `${quest.length} quest file(s) touched` : '', dirty.length ? `${dirty.length} uncommitted file(s)` : '', meet.state === 'CONFLICT' ? `conflicts on ${meet.files.length} file(s)` : meet.state === 'rows' ? 'a plain git merge stops' : '',
    guard.length ? `${guard.length} row(s) missing in state_guard.gd` : '', owns.length && out.length ? `${out.length} file(s) outside --owns` : ''].filter(Boolean);
  const other = sw.problems.length - guard.length;
  const looks = [report ? '' : 'no REPORT.md', !owns.length && out.length ? `${out.length} file(s) outside the brief` : '', other ? `${other} thing(s) about switches` : '', bad.length ? `${bad.length} smell(s)` : ''].filter(Boolean);
  return { ...s, branch, night, baseName: base, diff, files, meet, tree, dirty, owned, given: owns.length > 0, out, sw, commits, report, bad, tests, stops, looks };
}

/** The commands that play what the lane reaches; `unit` is null when nothing is near. */
export function commandsOf(tests) {
  const { unit, scenarios } = tests;
  const select = (names) => (names.length ? `node tools/tests/run_unit.mjs --select=${names.join(',')}` : null);
  return { unit: select(unit.near), far: unit.full ? 'node tools/tests/run_unit.mjs --parts=3' : select(unit.names),
    scenarios: scenarios.full ? 'node tools/tests/run_scenarios.mjs --parts=3' : scenarios.names.length ? `node tools/tests/run_scenarios.mjs --only=${scenarios.names.join(',')}` : null };
}

const sum = (diff, k) => diff.reduce((a, f) => a + f[k], 0);
function pageGit(l) {
  const flag = (r) => `  ${r.flag}: ${r.kind}, default ${r.default}, sim ${r.sim}${r.was ? (r.changed ? `; CHANGED, was ${r.was.kind}, ${r.was.default}, sim ${r.was.sim === true}` : ' (row not changed here)') : ' (new row)'}`;
  const has = l.sw.rows.some((r) => r.flag === l.sw.expected);
  const meet = { clean: 'cleanly', rows: `not with plain git: ${l.meet.files.join(', ')}; night.mjs merge settles these by itself`, CONFLICT: `CONFLICT: ${l.meet.files.join(', ')}` }[l.meet.state];
  return [`1. ${l.commits.length} commit(s), ${l.diff.length} file(s), +${sum(l.diff, 'added')} -${sum(l.diff, 'removed')}`, ...capped(l.commits.map((c) => `  ${c.slice(0, 170)}`), 10),
    ...capped(byFolder(l.diff).map((d) => `  ${d.dir}/: ${d.files} file(s), +${d.added} -${d.removed}`), 12),
    `  merges into ${l.merged ? l.base.slice(0, 9) : l.baseName}: ${meet}`, `  worktree: ${l.tree ? `${l.tree.replace(/\\/g, '/')}, ${l.dirty.length ? `DIRTY: ${l.dirty.slice(0, 5).join(', ')}${l.dirty.length > 5 ? ', ...' : ''}` : 'clean'}` : 'none (only what is committed is judged)'}; REPORT.md: ${l.report ? 'committed' : 'MISSING'}`,
    ...(l.owned.length ? capped([`  outside what it owns${l.given ? '' : ' (read from the brief, roughly)'}: ${l.out.length || 'none'}`, ...l.out.map((f) => `    ${f}`)], 10) : ['  outside what it owns: not judged (no --owns, and no brief whose **Owns:** line names a path)']),
    `  switch ${l.sw.expected}: ${has ? 'row present' : 'no row'}`, ...capped(l.sw.rows.map(flag), 8), ...capped(l.sw.problems.map((p) => `  ! ${p}`), 8)];
}
function pageTests(l, file) {
  const c = commandsOf(l.tests);
  const said = (cmd) => `    ${!cmd ? '(none)' : cmd.length > 1500 ? `(long: the whole command is in ${file})` : cmd}`;
  const { unit, scenarios } = l.tests;
  return ['4. tests it reaches (not run)', `  unit files near it: ${unit.near.length}`, said(c.unit), `  all the map reaches: ${unit.full ? `FULL (${unit.full})` : `${unit.names.length}`}; the command is in ${file}`,
    `  scenarios: ${scenarios.full ? `FULL (${scenarios.full})` : scenarios.names.length}`, said(c.scenarios)];
}
export function pageOf(l, pics, file) {
  const smell = l.bad.map((s) => `  ${s.file}:${s.line} ${s.what}`);
  const from = l.merged ? `already in ${l.baseName} by ${l.merged.slice(0, 9)}: judged against its first parent ${l.base.slice(0, 9)}` : `against ${l.baseName} (${l.base.slice(0, 9)})`;
  return [`${l.branch} (${l.tip.slice(0, 9)}), ${from}`, ...pageGit(l), '2. off left, on right', ...capped(pics.lines, 12), `3. smells: ${smell.length || 'none'}`, ...capped(smell, 24), ...pageTests(l, file)].slice(0, PAGE_LINES - 1);
}

// --- the merge ----------------------------------------------------------------------------------------------

/** Why nothing may be merged now, asked before the lane is read; or null. */
export function closed({ busy, message, base, env }) {
  if (!message) return '--merge needs --message="<text>"';
  if (base === 'main') return 'never into main';
  if (!env.GTAI_CAP_STATUS) return 'GTAI_CAP_STATUS is not set: source the governor\'s env.sh first';
  const running = busy.find((f) => existsSync(f));
  return running ? `a gate runs there (${running} exists)` : null;
}
/** Why this lane may not be merged, or null. */
export function refusal(l, int) {
  if (l.merged) return `${l.baseName} holds it already (${l.merged.slice(0, 9)})`;
  if (l.stops.length) return l.stops.join('; ');
  if (!int) return `no worktree is on ${l.baseName}`;
  const dirty = git(int, ['status', '--porcelain']).stdout;
  return dirty ? `${int} is not clean (${porcelainPath(dirty.split('\n')[0])}, ...)` : null;
}

/** Runs one node tool in `cwd` with its log in a file: {status, out}. */
const nodeTool = ({ cwd, args, env, log, started }) => new Promise((ok) => {
  const file = createWriteStream(log);
  let out = '';
  const p = spawn(process.execPath, args, { cwd, env, windowsHide: true, stdio: ['ignore', 'pipe', 'pipe'] });
  for (const s of [p.stdout, p.stderr]) s.on('data', (b) => { out += b; file.write(b); started(); });
  p.on('error', (e) => ok({ status: -1, out: String(e.message) }));
  p.on('close', (status) => { file.end(); ok({ status: status ?? -1, out }); });
});

/** Lint, the reached unit files and the reached scenarios on the merged tree: [{name, state, line}]. */
async function gates(l, { int, outDir, env, tool, far, gapMs }) {
  const users = privateUsers();
  const c = commandsOf(l.tests);
  const words = (cmd) => cmd.split(' ').slice(1);
  // Hundreds of files, or a full suite, are the round's gate, not one lane's: the verdict says what is still due.
  const { unit, scenarios } = l.tests;
  const wide = far && !unit.full;
  const jobs = [['lint', ['tools/lint/lint.mjs', ...(l.files.some((f) => f.startsWith('tools/')) ? [] : ['--no-tool-tests'])]],
    ...(c.unit ? [['unit', words(wide ? c.far : c.unit)]] : []), ...(c.scenarios && !scenarios.full ? [['scenarios', words(c.scenarios)]] : [])];
  const run = ([name, args], i) => async (started) => {
    const r = await tool({ cwd: int, args, env: name === 'lint' ? env : users.env(i, env), log: join(outDir, `merge-${name}.log`), started });
    const reds = failing(r.out);
    const debt = name === 'lint' && r.status !== 0 && reds.length > 0 && reds.every((x) => x.split(':')[0] === 'debt-ratchet');
    const said = r.out.split(/\r?\n/).filter((x) => /^(unit-tests|scenario-tests|lint):/.test(x)).at(-1);
    return { name, state: r.status === 0 ? 'green' : debt ? 'debt' : 'RED', line: name === 'lint' && reds.length ? reds.join('; ') : said ?? `exit ${r.status}` };
  };
  try {
    // lint starts no engine: nobody waits for it, only the two engines start one after the other
    const [lint, ...engines] = jobs.map(run);
    const [first, others] = await Promise.all([lint(() => {}), sideBySide(engines, { gapMs })]);
    const done = [first, ...others];
    const rest = unit.names.length - unit.near.length;
    return { done, due: [unit.full ? 'the full unit suite' : !wide && rest ? `${rest} unit files further off` : '', scenarios.full ? 'the full scenario suite' : ''].filter(Boolean) };
  } finally { users.remove(); }
}

async function mergeLane(l, { flags, int, outDir, env, out, tool, gapMs }) {
  // asked again: a gate may have begun while the lane was read
  const no = refusal(l, int) ?? closed({ busy: list(flags.busy), message: flags.message, base: l.baseName, env });
  if (no) { out(`judge: REFUSED to merge ${l.branch}: ${no}; nothing was changed`); return 2; }
  const on = git(int, ['rev-parse', 'HEAD']).stdout;
  if (on !== l.base) { out(`judge: REFUSED to merge ${l.branch}: ${l.baseName} moved while it was read; run again`); return 2; }
  const m = git(int, ['merge', '--no-ff', '-m', flags.message, l.tip]);
  if (!m.ok) {
    git(int, ['merge', '--abort']);
    out(`judge: REFUSED to merge ${l.branch}: git merge failed and was taken back: ${m.out.trim().split('\n').at(-1).slice(0, 200)}`);
    return 2;
  }
  const head = git(int, ['rev-parse', '--short', 'HEAD']).stdout;
  out(`judge: merged ${l.branch} into ${l.baseName} as ${head}; lint, unit files and scenarios run now`);
  const { done, due } = await gates(l, { int, outDir, env, tool, far: flags.far, gapMs });
  for (const d of done) out(`  ${d.name}: ${d.state}: ${d.line.slice(0, 300)}`);
  const red = done.filter((d) => d.state === 'RED').map((d) => d.name);
  const more = `${done.some((d) => d.state === 'debt') ? '; the debt ratchet waits for the round\'s fold' : ''}${due.length ? `; STILL DUE: ${due.join(' and ')}` : ''}; nothing was pushed`;
  out(red.length ? `judge: RED after merging ${l.branch} as ${head}: ${red.join(', ')} (logs in ${outDir.replace(/\\/g, '/')}); the merge stands in ${l.baseName}${more}` : `judge: MERGED ${l.branch} as ${head}, ${done.map((d) => d.name).join(', ')} green${more}`);
  return red.length ? 1 : 0;
}

export async function main(argv, { out = console.log, err = console.error, here = filmedRoot(), env = process.env, tool = nodeTool, gapMs = staggerMs(env) } = {}) {
  const lanes = argv.filter((a) => !a.startsWith('--'));
  const p = parseFlags(argv.filter((a) => a.startsWith('--')), SPEC, 'judge');
  const f = p.flags ?? {};
  if (p.error || lanes.length !== 1) { err(`${p.error ?? 'judge: name one lane'}\n${USAGE}`); return 2; }
  const night = f.night ?? /^(n\d+)-/.exec(lanes[0])?.[1] ?? 'n45';
  const branch = laneBranch(night, lanes[0]);
  const name = branch.slice(night.length + 1);
  const base = f.base ?? intBranch(night);
  const no = f.merge ? closed({ busy: list(f.busy), message: f.message, base, env }) : null;
  if (no) { out(`judge: REFUSED to merge ${branch}: ${no}; nothing was changed`); return 2; }
  const root = dirname(worktrees(here)[0].path);
  const briefFile = join(root, `gtai-${night}`, 'briefs', `${name}.md`);
  const l = readLane({ here, night, branch, base, owns: list(f.owns), brief: existsSync(briefFile) ? readFileSync(briefFile, 'utf8') : null });
  if (l.error) { err(`judge: ${l.error}\n${USAGE}`); return 2; }
  const outDir = resolve(f.out ?? join(here, 'build', 'judge', branch));
  mkdirSync(outDir, { recursive: true });
  if (f.merge) return mergeLane(l, { flags: f, int: worktrees(here).find((w) => w.branch === l.baseName)?.path, outDir, env, out, tool, gapMs });
  const pics = f['no-pictures'] ? { lines: ['  not made (--no-pictures)'], files: [] } : await pictures(resolve(f.masters ?? join(root, 'gtai-masters', night, name)), outDir, list(f.pairs));
  const c = commandsOf(l.tests);
  const commands = join(outDir, 'commands.txt');
  writeFileSync(commands, `${[c.unit, c.far, c.scenarios].filter(Boolean).join('\n')}\n`);
  const looks = [...l.looks, ...(pics.failed ? ['a picture failed'] : [])];
  const verdict = `judge: ${branch}: ${l.stops.length ? `STOP: ${[...l.stops, ...looks].join('; ')}` : looks.length ? `LOOK: ${looks.join('; ')}` : 'CLEAN'}; ${pics.files.length} picture(s); page ${join(outDir, 'judge.txt').replace(/\\/g, '/')}`;
  const page = [...pageOf(l, pics, commands.replace(/\\/g, '/')), verdict];
  writeFileSync(join(outDir, 'judge.txt'), `${page.join('\n')}\n`);
  for (const line of page) out(line);
  return l.stops.length || looks.length ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exitCode = await main(process.argv.slice(2));
}
