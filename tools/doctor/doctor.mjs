#!/usr/bin/env node
// The scene doctor: plays a scene for a set time and seed, reads everything it draws, and lists what a player
// would call broken: a car in a car, a wall or a prop, somebody in a car or a wall, somebody painted over by a
// car he stands in front of, somebody who slides without moving his legs, somebody who is there or gone at once.
//   node tools/doctor/doctor.mjs <case|scene>... [--seed=1] [--seconds=30] [--out=build/doctor/<stamp>] [--walk=on|off|brawl]
//        [--timeout=<s>] [--dry-run] [-- <game flags>]
//   node tools/doctor/doctor.mjs all            every case of tools/doctor/cases.json, one after the other
//   node tools/doctor/doctor.mjs page <dir>     writes <dir>/index.html again from the reports in it
//   node tools/doctor/doctor.mjs compare <case>... --seed=1..3 -- <flags>   without against with (compare.mjs)
// A case names a scene, its flags and whether Rivet walks. Any other res:// scene or dev entry works too.
// Each scene leaves <out>/<case>/findings.json and its stills; <out>/index.html shows them, worst first.
// It needs a window (the views are not built headless). It only reads: the run is the one a player gets.
// Exit: 0 it ran (findings are not a failure), 1 a scene did not run, 2 usage.
import { existsSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join, resolve as resolvePath } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { resolve as resolveEntry } from '../dev/entries.mjs';

const USAGE = 'usage: node tools/doctor/doctor.mjs <case|scene>...|all [--seed=1] [--seconds=30] [--out=<dir>] [--walk=on|off|brawl] [--timeout=<s>] [--dry-run] [-- <game flags>] | page <dir> | compare <case>... -- <flags>';
const CASES = fileURLToPath(new URL('./cases.json', import.meta.url));
const HOST = 'res://dev/scene_doctor/scene_doctor.tscn';
const FPS = 60;

export function parseArgv(argv) {
  const dash = argv.indexOf('--');
  const o = { seed: 1, seconds: 30, out: null, walk: null, timeout: 180, 'dry-run': false };
  const names = [];
  for (const a of dash >= 0 ? argv.slice(0, dash) : argv) {
    const m = /^--([a-z-]+)(?:=(.+))?$/.exec(a);
    if (!m && !a.startsWith('-')) names.push(a);
    else if (m?.[1] === 'dry-run' && m[2] === undefined) o['dry-run'] = true;
    else if (['seed', 'seconds', 'timeout'].includes(m?.[1]) && Number(m[2]) >= 0) o[m[1]] = Number(m[2]);
    else if (m?.[1] === 'out' && m[2]) o.out = m[2];
    else if (m?.[1] === 'walk' && ['on', 'off', 'brawl'].includes(m[2])) o.walk = m[2];
    else return { error: `doctor: bad argument ${a}` };
  }
  return names.length ? { names, o, game: dash >= 0 ? argv.slice(dash + 1) : [] } : { error: 'doctor: which scene?' };
}

/** What to run for each name: the cases of the table, all of them, or a scene of its own. */
export function plan(names, table) {
  const all = names.includes('all') ? table : [];
  return [...all, ...names.filter((n) => n !== 'all').map((n) => table.find((c) => c.id === n)
    ?? { id: n.replace(/^res:\/\//, '').replace(/\.tscn$/, '').replace(/[^a-z0-9]+/gi, '_'), scene: n, flags: [], walk: true })];
}

/** The Godot arguments and the environment of one case. */
export function launch(c, scene, flags, o, dir) {
  return {
    args: ['--position', '0,1440', '--resolution', '1280x720', '--fixed-fps', String(FPS), '--disable-vsync', '--audio-driver', 'Dummy', HOST, '--', ...flags],
    env: { GTAI_DOCTOR_SCENE: scene, GTAI_DOCTOR_OUT: dir.replace(/\\/g, '/'), GTAI_DOCTOR_TICKS: String(Math.round(o.seconds * FPS)), GTAI_DOCTOR_SEED: String(o.seed), GTAI_DOCTOR_WALK: o.walk ?? (c.walk === true ? 'on' : c.walk || 'off') },
  };
}

/** One line a finding, worst first. */
export function table(id, doc) {
  const lines = [`${id}: ${doc.findings.length} finding(s) in ${(doc.ticks / FPS).toFixed(0)} s of play, seed ${doc.seed}`];
  for (const f of doc.findings) lines.push(`  ${String(f.bad).padStart(3)}  ${f.rule.padEnd(15)} tick ${String(f.tick).padStart(5)} at ${f.place.join(', ')}  ${f.what}${f.times > 1 ? `  (${f.times}x)` : ''}  ${f.still}`);
  const blind = RULES.filter((r) => !doc.looks?.[r]);
  if (blind.length) lines.push(`  NOT COVERED (the rule had nothing to look at): ${blind.join(', ')}`);
  const unread = Object.keys(doc.unread ?? {}).sort();
  if (unread.length) lines.push(`  NOT READ (no glide can be found on them): ${unread.join(', ')}`);
  return lines.join('\n');
}
export const RULES = ['car_in_car', 'car_in_wall', 'car_in_prop', 'person_in_car', 'person_in_wall', 'painted_over', 'glides', 'pops', 'torn'];

const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

/** The page of every report under one folder: [{id, doc}] -> html, all scenes' findings worst first. */
export function page(reports) {
  const rows = reports.flatMap(({ id, doc }) => doc.findings.map((f) => ({ id, seed: doc.seed, ...f }))).sort((a, b) => b.bad - a.bad);
  const card = (f) => `<figure>${f.still ? `<img loading="lazy" src="${esc(f.id)}/${esc(f.still)}" alt="${esc(f.what)}">` : ''}<figcaption><b>${f.bad}</b> ${esc(f.rule.replace(/_/g, ' '))}: ${esc(f.what)}<br><small>${esc(f.id)}, seed ${f.seed}, tick ${f.tick} to ${f.last_tick}, at ${f.place.join(', ')}</small></figcaption></figure>`;
  return `<!doctype html><meta charset="utf-8"><title>Scene doctor</title><style>body{font:15px/1.4 system-ui;margin:24px;background:#f3ead7;color:#17131b}main{display:flex;flex-wrap:wrap;gap:18px}figure{margin:0;max-width:966px}img{max-width:100%;display:block}figcaption{max-width:60ch}</style><h1>${rows.length} findings in ${reports.length} scene(s), worst first</h1><main>${rows.map(card).join('\n')}</main>\n`;
}

function writePage(dir) {
  const reports = readdirSync(dir, { withFileTypes: true }).filter((d) => d.isDirectory() && existsSync(join(dir, d.name, 'findings.json')))
    .map((d) => ({ id: d.name, doc: JSON.parse(readFileSync(join(dir, d.name, 'findings.json'), 'utf8')) }));
  writeFileSync(join(dir, 'index.html'), page(reports));
  return reports.length;
}

export const cases = (names) => plan(names, JSON.parse(readFileSync(CASES, 'utf8')).cases);

/** The launch of case `c` with the flags `game` more, or why it cannot run. */
export function prepare(c, o, game, dir) {
  const r = resolveEntry(c.scene, [...c.flags, `--seed=${o.seed}`, ...game]);
  if (!r.ok || r.kind !== 'scene' || r.problems.length) return { error: `${c.id}: ${r.error ?? r.problems.map((x) => `${r.path} does not take ${x.arg}`).join('; ') ?? 'not a scene'}` };
  return { launch: launch(c, r.path, r.userArgs, o, dir) };
}

/** Plays one launch into `dir`: {doc, res}, or {error} with the script error or how it died. */
export async function play(l, o, dir, runner) {
  mkdirSync(dir, { recursive: true });
  const res = await runner(l.args, { headless: false, timeoutMs: o.timeout * 1000, name: 'doctor', env: { ...process.env, ...l.env }, stopOn: SCRIPT_ERROR });
  writeFileSync(join(dir, 'run.log'), res.out);
  const file = join(dir, 'findings.json');
  const error = res.out.split(/\r?\n/).find((x) => SCRIPT_ERROR.test(x));
  if (error || !existsSync(file)) return { error: `${error?.trim() ?? describe(res)}; ${join(dir, 'run.log')}` };
  return { doc: JSON.parse(readFileSync(file, 'utf8')), res };
}

export async function main(argv, { runner = runGodot, out = console.log } = {}) {
  if (argv[0] === 'compare') return (await import('./compare.mjs')).compareMain(argv.slice(1), { runner, out });
  if (argv[0] === 'page') {
    if (!argv[1] || !existsSync(argv[1])) { out(USAGE); return 2; }
    out(`doctor: ${writePage(argv[1])} report(s) in ${join(argv[1], 'index.html')}`);
    return 0;
  }
  const p = parseArgv(argv);
  if (p.error) { out(`${p.error}\n${USAGE}`); return 2; }
  const base = resolvePath(p.o.out ?? join(ROOT, 'build', 'doctor', new Date().toISOString().slice(0, 16).replace(/[:T]/g, '-')));
  const runs = [];
  for (const c of cases(p.names)) {
    const run = prepare(c, p.o, p.game, join(base, c.id));
    if (run.error) { out(`doctor: ${run.error}`); return 2; }
    runs.push({ c, l: run.launch });
  }
  let bad = 0;
  for (const { c, l } of runs) {
    const dir = join(base, c.id);
    if (p.o['dry-run']) { out(`${c.id}: godot --path project ${l.args.join(' ')}  (${l.env.GTAI_DOCTOR_SCENE}, walk ${l.env.GTAI_DOCTOR_WALK})`); continue; }
    const got = await play(l, p.o, dir, runner);
    if (got.error) { out(`doctor: ${c.id} FAILED: ${got.error}`); bad += 1; continue; }
    out(`${table(c.id, got.doc)}\n  ${describe(got.res)}`);
  }
  if (!p.o['dry-run'] && bad < runs.length) { writePage(base); out(`doctor: ${join(base, 'index.html')}`); }
  return bad ? 1 : 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  // Not a top-level await: compare.mjs imports this module back, and it has to have finished loading.
  main(process.argv.slice(2)).then((code) => process.exit(code));
}
