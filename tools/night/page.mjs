#!/usr/bin/env node
// The owner's morning page as a command (the director built it by hand from ten reports and ten masters
// folders): one self-contained page with a card per lane (media, a one-line verdict, what the player gets, what
// is still weak, the calls with a recommendation to tick) and a copy-verdict button.
//   node tools/night/page.mjs --night=n39 --out=<dir> [--masters=<dir>] [--max=3] [--cap-mb=40] [--title="..."] [--no-media] [--fresh]
//     [--section="Round 4"] [--since=<HH:MM|ISO>] [--base=<ref>]
//   node tools/night/page.mjs --from=<dir>/lanes.json --out=<dir> [--cap-mb=40] [--no-media]
// First run: reads every lane's REPORT.md in its worktree (docs/night/<date>/<branch>/REPORT.md: "Calls for the
// owner", how it plays now, what is still weak; verbatim but trimmed) and its masters folder
// (gtai-masters/<night>/<lane>/frames.json, best first), and writes
//   <out>/lanes.json   the page as data: EDIT THIS (wording, order of lanes and media, the lede, shared calls),
//   <out>/index.html   the page,
//   <out>/v/           at most --max media a lane: clips inside 1280x720, H.264, 30 fps, no audio, 30 s at most,
//                      with a poster jpg; stills as jpg; a .txt take as a table in the page.
// A later round's page: --section="Round 4" reads only that section of each REPORT (its sub-sections included; a
// report without one is read whole and its card says so), --since=<time> leaves out takes whose file is older (a
// lane that filmed nothing new shows none rather than last round's), --base=<ref> counts the lane's commits from it.
// Second run: --from=<dir>/lanes.json builds the page from the edited file; a medium that is already encoded
// from the same source is not encoded again, so a pass on the wording takes seconds.
// A first run never writes over a lanes.json somebody edited: it stops and says so (--fresh drafts again and
// keeps the edited file beside it as lanes.edited-<time>.json).
// The page fetches nothing from anywhere else (checked: every src / href / poster is a relative path) and the
// folder stays under --cap-mb (default 40): over it, every clip is encoded again at one higher CRF computed from the miss.
// Nothing is published or uploaded. ffmpeg waits while the governor's status shows cpu or ram at 70 or more.
// Exit: 0 written, 1 the page is over the cap, names an outside URL or a medium failed (each named), 2 usage.
import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, renameSync, rmSync, statSync, writeFileSync } from 'node:fs';
import { dirname, isAbsolute, join, relative, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { filmedRoot } from '../film/side.mjs';
import { resolveGodot } from '../lib/godot.mjs';
import { readStatus } from '../lib/mem_budget.mjs';
import { eachValues, launchLine, playExe, registry, tonight } from '../play/play.mjs';
import { laneLeft } from './collect.mjs';
import { git, nightTrees, parseFlags } from './lib.mjs';
import { externalRequests, html, nextCrf, pickMedia, posterArgs, readReport, sectionText, startCrf, stillArgs, videoArgs } from './page_lib.mjs';
import { sinceMs } from './status.mjs';

const USAGE = 'usage: node tools/night/page.mjs (--night=<name> | --from=<lanes.json>) --out=<dir> [--masters=<dir>] [--max=3] [--cap-mb=40] [--title="..."] [--section="Round 4"] [--since=<HH:MM|ISO>] [--base=<ref>] [--no-media] [--fresh]';
const SPEC = { night: 'value', out: 'value', from: 'value', masters: 'value', max: 'value', 'cap-mb': 'value', title: 'value', section: 'value', since: 'value', base: 'value', 'no-media': 'switch', fresh: 'switch' };
const sha = (text) => createHash('sha1').update(text).digest('hex');
const NOTE = 'The morning page as data (tools/night/page.mjs). Edit anything here, then: node tools/night/page.mjs --from=<this file> --out=<its folder>. '
  + 'lanes[] is the order of the cards; media[] the order of the tabs (src: a file in the lane\'s masters folder, type video|img|text). '
  + 'Text in backticks is shown as code. sources says where each field was read from in the REPORT; it is not shown.';
const TEXT_LINES = 60;

/** Waits while the governor's status file shows cpu or ram at 70 or more (gtai-cap/gov/RULES.md rule 2). */
async function calm({ env = process.env, sleep = (ms) => new Promise((r) => setTimeout(r, ms)), err = console.error, maxS = 900 } = {}) {
  let said = false;
  for (let waited = 0; waited < maxS; waited += 5) {
    const s = readStatus(env);
    if (!s || ((s.cpu ?? 0) < 70 && (s.ram ?? 0) < 70)) return;
    if (!said) { err(`page: the machine is at cpu ${s.cpu} % / ram ${s.ram} %: ffmpeg waits for under 70`); said = true; }
    await sleep(5000);
  }
}

const ffmpeg = (args) => execFileSync('ffmpeg', args, { stdio: ['ignore', 'ignore', 'pipe'], windowsHide: true, timeout: 10 * 60 * 1000 });
function duration(file) {
  try { return Number(execFileSync('ffprobe', ['-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', file], { encoding: 'utf8', windowsHide: true, timeout: 60000 }).trim()) || 0; } catch { return 0; }
}

/** "How to play": the play page's lines (tools/play) for the modes a morning starts with, the night switched on. */
export function playLines(tree, { godot = resolveGodot, ids = ['gauntlet', 'arena', 'quest1', 'city_drive'] } = {}) {
  const { modes } = JSON.parse(readFileSync(new URL('../play/modes.json', import.meta.url), 'utf8'));
  let exe = 'godot';
  try { const g = godot(); if (g?.ok && g.bin) exe = playExe(g.bin); } catch { /* the lines then say `godot` */ }
  const on = tonight(registry(tree)).on;
  const lines = [];
  for (const mode of modes.filter((m) => ids.includes(m.id))) {
    lines.push(`# ${mode.title}`);
    const values = eachValues(tree, mode.each);
    for (const v of values.length ? values : [null]) lines.push(launchLine({ exe, project: join(tree, 'project'), scene: mode.scene, shell: 'powershell', flags: [...(v ? [`${mode.each.flag}=${v}`] : []), ...(mode.flags ?? []), ...on] }));
  }
  return lines;
}

/** The lane's own commits since `base`: the ones its messages claim (`n39(<lane>): ...`); a lane that stands on
 *  the night's merge would otherwise count every other lane's. No such message: its non-merge first-parent commits. */
export function ownCommits(tree, base, w, night, run = git) {
  const count = (args) => run(tree, ['rev-list', '--count', ...args, `${base}..${w.branch}`]).stdout.trim();
  const named = Number(count(['--extended-regexp', `--grep=^${night}\\(${w.lane}\\)`]));
  return named || Number(count(['--first-parent', '--no-merges'])) || 0;
}

/** The page data from the lanes' reports and masters. */
export function gather({ night, here, mastersRoot, max, title, section = null, since = null, base = null, run = git }) {
  const trees = nightTrees(here, night, run);
  if (!trees.lanes.length) return { error: `no worktree is on a ${night}-* branch (git worktree list)` };
  const fork = trees.lanes.length > 1 ? run(here, ['merge-base', '--octopus', ...trees.lanes.map((w) => w.branch)]).stdout : '';
  // Where the night began: where its integration branch left main (the lanes may stand on the merge by now).
  const start = base ?? (run(here, ['merge-base', 'main', `int-${night}`]).stdout.trim() || fork || 'main');
  const escaped = section ? new RegExp(`^${section.replace(/[.*+?^${}()|[\]\\]/g, (c) => `\\${c}`)}\\b`, 'i') : null;
  const root = resolve(mastersRoot ?? join(dirname(trees.all[0].path), 'gtai-masters', night));
  const order = [...trees.lanes].sort((a, b) => (a.lane === 'tooling') - (b.lane === 'tooling') || a.lane.localeCompare(b.lane));
  const lanes = order.map((w) => {
    const left = laneLeft(w, fork || 'main', root, run);
    const md = left.report ? readFileSync(left.report, 'utf8') : null;
    const part = md && escaped ? sectionText(md, escaped) : null;
    const text = md ? readReport(part ?? md) : { title: '', verdict: '', got: [], weak: [], calls: [], sources: { report: 'NO REPORT.md in this lane\'s worktree' } };
    if (md && escaped) text.sources.section = part ? `"${section}" only` : `NO "${section}" section: the whole report`;
    const fresh = (f) => since === null || f.missing || (existsSync(join(left.masters.dir, f.file)) && statSync(join(left.masters.dir, f.file)).mtimeMs >= since);
    const frames = left.masters.frames.filter(fresh);
    if (frames.length < left.masters.frames.length) text.sources.media = `${left.masters.frames.length - frames.length} take(s) older than --since left out`;
    const commits = ownCommits(w.path, start, w, night, run);
    const media = pickMedia(w.lane, frames, max).map((m) => ({ ...m, src: join(left.masters.dir, m.src).replace(/\\/g, '/') }));
    return { id: w.lane, short: w.lane, name: w.lane[0].toUpperCase() + w.lane.slice(1), commits, who: [`\`${w.branch}\``, `${commits} commit(s)`, left.flags.length ? left.flags.map((f) => `\`${f.split(' ')[0]}\``).join(' ') : 'no flag'].join(' · '),
      verdict: text.verdict, got: text.got, weak: text.weak, calls: text.calls,
      report: left.report ? relative(w.path, left.report).replace(/\\/g, '/') : null, media, sources: text.sources, problems: left.problems };
  });
  const commits = lanes.reduce((a, l) => a + l.commits, 0);
  return { page: { schema: 'gtai.night-page/1', note: NOTE, night, title: title ?? `Night ${night}: ${lanes.length} lanes`,
    lede: `${lanes.length} lanes, ${commits} commits past the night's base. Every card below is drafted from the lane's own REPORT.md and its best takes; nobody has played any of it by hand.`,
    small: `Everything new is off by default: \`--${night}=on\` turns the night on. All takes are in \`gtai-masters/${night}/<lane>/\`.`,
    lanes_note: `At most ${max} media a lane, best first as the lane ranked them; clips are re-encoded at 720p, 30 s at most.`,
    how_to_play: [], shared_calls: [], lanes }, int: trees.int?.path ?? null };
}

/** A `.txt` take is shown as a table in the page: its first lines go into the page data (once; then they are the editor's). */
export function loadText(page) {
  for (const m of page.lanes.flatMap((l) => l.media ?? [])) {
    if (m.type === 'text' && m.text === undefined) m.text = existsSync(m.src) ? readFileSync(m.src, 'utf8').replace(/\r\n/g, '\n').split('\n').slice(0, TEXT_LINES).join('\n').trimEnd() : `(no file ${m.src})`;
  }
}

/** Encodes what the page shows into <out>/v. Returns {files: [{id, type, bytes, crf}], failed: [..]}. */
export async function encode(page, outDir, { capBytes, err = console.error, run = ffmpeg, probe = duration, wait = calm } = {}) {
  const vDir = join(outDir, 'v');
  mkdirSync(vDir, { recursive: true });
  const manifestFile = join(vDir, 'media.json');
  let manifest = {};
  try { manifest = JSON.parse(readFileSync(manifestFile, 'utf8')); } catch { /* first run */ }
  const failed = [];
  const all = page.lanes.flatMap((l) => l.media ?? []);
  const one = async (m, crf) => {
    const stamp = existsSync(m.src) ? `${statSync(m.src).size}:${Math.round(statSync(m.src).mtimeMs)}` : null;
    const dst = join(vDir, `${m.id}.${m.type === 'video' ? 'mp4' : 'jpg'}`);
    const had = manifest[m.id];
    if (had && had.src === m.src && had.stamp === stamp && had.crf === crf && existsSync(dst)) return;
    if (!stamp) { failed.push(`${m.id}: no file ${m.src}`); return; }
    await wait({ err });
    try {
      if (m.type === 'video') {
        run(videoArgs(m.src, dst, { crf }));
        run(posterArgs(dst, join(vDir, `${m.id}.jpg`), Math.max(0, Math.min(2, probe(dst) * 0.35))));
      } else run(stillArgs(m.src, dst));
      manifest[m.id] = { src: m.src, stamp, crf, type: m.type };
    } catch (e) { failed.push(`${m.id}: ffmpeg failed on ${m.src} (${String(e.stderr ?? e.message).trim().split('\n').pop().slice(0, 160)})`); delete manifest[m.id]; }
  };
  // The first pass starts at the CRF the cap allows for this much film (a still is given 0.4 MB of it).
  const clips = all.filter((m) => m.type === 'video');
  const fresh = clips.some((m) => manifest[m.id]?.src !== m.src);
  const seconds = fresh ? clips.reduce((a, m) => a + Math.min(30, existsSync(m.src) ? probe(m.src) : 0), 0) : 0;
  const first = startCrf(seconds, capBytes - all.filter((m) => m.type === 'img').length * 400000);
  if (fresh && first > 27) err(`page: ${Math.round(seconds)} s of film for ${(capBytes / 1048576).toFixed(0)} MB: the clips start at CRF ${first}`);
  for (const m of all) if (m.type !== 'text') await one(m, manifest[m.id]?.src === m.src ? manifest[m.id].crf : first);
  const sizes = () => all.filter((m) => m.type !== 'text' && manifest[m.id]).map((m) => {
    const names = m.type === 'video' ? [`${m.id}.mp4`, `${m.id}.jpg`] : [`${m.id}.jpg`];
    return { id: m.id, type: m.type, crf: manifest[m.id].crf, bytes: names.reduce((a, n) => a + (existsSync(join(vDir, n)) ? statSync(join(vDir, n)).size : 0), 0) };
  });
  for (let round = 0; round < 3; round++) {
    const crf = nextCrf(sizes(), capBytes);
    if (crf === null) break;
    err(`page: ${(sizes().reduce((a, f) => a + f.bytes, 0) / 1048576).toFixed(1)} MB is over the cap: every clip again at CRF ${crf}`);
    for (const m of all) if (m.type === 'video' && manifest[m.id]) await one(m, crf);
  }
  // Files of an earlier run that no card shows any more (only ones this tool wrote: they are in its manifest).
  for (const id of Object.keys(manifest)) {
    if (all.some((m) => m.id === id)) continue;
    for (const ext of ['mp4', 'jpg']) rmSync(join(vDir, `${id}.${ext}`), { force: true });
    delete manifest[id];
  }
  writeFileSync(manifestFile, `${JSON.stringify(manifest, null, 1)}\n`);
  return { files: sizes(), failed };
}

export async function main(argv, { out = console.log, err = console.error, here = filmedRoot(), run = git, tools = {}, howToPlay = null } = {}) {
  const p = parseFlags(argv, SPEC, 'page');
  const f = p.flags ?? {};
  const max = Number(f.max ?? 3);
  const capMb = Number(f['cap-mb'] ?? 40);
  if (p.error || !f.out || (!f.night && !f.from) || (f.night && f.from) || !(max >= 0) || !(capMb > 0)) { err(`${p.error ?? 'page: --out=<dir> and one of --night=<name> / --from=<lanes.json> are required'}\n${USAGE}`); return 2; }
  const outDir = resolve(f.out);
  let page;
  if (f.from) {
    try { page = JSON.parse(readFileSync(resolve(f.from), 'utf8')); } catch (e) { err(`page: cannot read ${f.from}: ${e.message}`); return 2; }
    if (page.schema !== 'gtai.night-page/1' || !Array.isArray(page.lanes)) { err(`page: ${f.from} is not a gtai.night-page/1 file (written by a first run with --night)`); return 2; }
    for (const m of page.lanes.flatMap((l) => l.media ?? [])) if (m.type !== 'text' && !isAbsolute(m.src ?? '')) { err(`page: ${f.from}: media ${m.id} needs an absolute src (a file in the lane's masters folder)`); return 2; }
  } else {
    const since = f.since ? sinceMs(f.since) : null;
    if (Number.isNaN(since)) { err(`page: --since takes HH:MM or an ISO time, not ${f.since}\n${USAGE}`); return 2; }
    const g = gather({ night: f.night, here, mastersRoot: f.masters, max, title: f.title, section: f.section ?? null, since, base: f.base ?? null, run });
    if (g.error) { err(`page: ${g.error}\n${USAGE}`); return 2; }
    page = g.page;
    try { page.how_to_play = (howToPlay ?? playLines)(g.int ?? here); } catch (e) { err(`page: note: no "how to play" lines (${e.message.split('\n')[0]})`); }
  }
  mkdirSync(outDir, { recursive: true });
  // The draft is the tool's until a person edits it: then it is theirs, and a first run may not replace it.
  const lanesFile = join(outDir, 'lanes.json');
  const stampFile = join(outDir, 'lanes.sha1');
  if (!f.from && existsSync(lanesFile)) {
    const mine = existsSync(stampFile) && readFileSync(stampFile, 'utf8').trim() === sha(readFileSync(lanesFile, 'utf8'));
    if (!mine && !f.fresh) { err(`page: ${lanesFile} was edited since this tool wrote it: build from it with --from=${lanesFile} --out=${outDir}, or add --fresh to draft again (the edited file is then kept beside it)`); return 2; }
    if (!mine) { const kept = join(outDir, `lanes.edited-${new Date().toISOString().slice(0, 19).replace(/[-:T]/g, '')}.json`); renameSync(lanesFile, kept); err(`page: the edited lanes.json is kept as ${kept}`); }
  }
  loadText(page);
  const enc = f['no-media'] ? { files: [], failed: [] } : await encode(page, outDir, { capBytes: capMb * 1048576 - 262144, err, ...tools });
  // --no-media: the page shows only the tables; lanes.json keeps every medium for the full run.
  const text = html(f['no-media'] ? { ...page, lanes: page.lanes.map((l) => ({ ...l, media: (l.media ?? []).filter((m) => m.type === 'text') })) } : page);
  const outside = externalRequests(text);
  writeFileSync(join(outDir, 'index.html'), text);
  if (!f.from) {
    const json = `${JSON.stringify(page, null, 1)}\n`;
    writeFileSync(lanesFile, json);
    writeFileSync(stampFile, `${sha(json)}\n`);
  }
  const bytes = enc.files.reduce((a, x) => a + x.bytes, 0) + Buffer.byteLength(text);
  const count = (t) => enc.files.filter((x) => x.type === t).length;
  const empty = page.lanes.filter((l) => !l.verdict || !l.got?.length).map((l) => l.id);
  const problems = [...enc.failed, ...outside.map((u) => `the page would fetch ${u}`), ...(bytes > capMb * 1048576 ? [`${(bytes / 1048576).toFixed(1)} MB is over the ${capMb} MB cap`] : [])];
  for (const pr of problems) err(`page: ${pr}`);
  for (const l of page.lanes) if (!f.from && l.problems?.length) err(`page: note: ${l.id}: ${l.problems.join('; ')}`);
  // Where a person's pass is needed most: one line a lane with what each part was drafted from.
  if (!f.from) for (const l of page.lanes) err(`page: draft ${l.id.padEnd(9)} ${l.sources?.section ? `[${l.sources.section}] ` : ''}verdict <- ${l.sources?.verdict ?? 'NOTHING'}; gets (${l.got?.length ?? 0}) <- ${l.sources?.got ?? 'NOTHING'}; weak (${l.weak?.length ?? 0}) <- ${l.sources?.weak ?? 'NOTHING'}; ${l.calls?.length ?? 0} call(s); ${l.media?.length ?? 0} media${l.sources?.media ? ` (${l.sources.media})` : ''}`);
  out(`page: ${problems.length ? 'FAIL' : 'OK'}: ${page.night}: ${page.lanes.length} lane card(s), ${page.lanes.reduce((a, l) => a + (l.calls?.length ?? 0), 0)} call(s), `
    + `${f['no-media'] ? 'no media (--no-media)' : `${count('video')} clip(s) and ${count('img')} still(s)`}, ${(bytes / 1048576).toFixed(1)} MB of ${capMb}, ${outside.length} outside request(s)`
    + `${empty.length ? `; no text drafted for: ${empty.join(', ')}` : ''}; ${join(outDir, 'index.html')}`
    + `${f.from ? '' : `; edit ${join(outDir, 'lanes.json')} and run again with --from=`}`);
  return problems.length ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
