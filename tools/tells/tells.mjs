#!/usr/bin/env node
// Which foes can one not read? Stills of one kind out of a real fight, twenty of them chosen by rule and mixed for a
// reader who is told nothing, and his answers against the truth.
//   node tools/tells/tells.mjs shoot <kind>... [--seed=1] [--out=build/tells] [--seconds=100] [--blows=12] [--timeout=<s>] [--with=<flags>]... [--dry-run]
//        --with=cop-low-n45=on,--b=off adds game flags to the fight's (an off/on pair: two --out folders). Every still is taken twice, the second without its marks.
//        a kind is an enemies.json id, or a boss and his phase: kronk:1. Needs a window. One engine after the other.
//   node tools/tells/tells.mjs sheet <kind>... [--seed=1] [--out=build/tells] [--blur=<px>] [--marks=off]
//        --marks=off: the same twenty without red gun tips and rings. Does the body say it?
//        the twenty: <out>/read/<set>/01.jpg ... for the reader, <out>/truth/<kind>.json for nobody but the score
//   node tools/tells/tells.mjs score [--out=build/tells]
//        reads <out>/read/<set>/answers.json ([{"n": 1, "says": "A" | "nobody", "sure": 0..100, "why": "..."}]), prints the table
// Exit: 0 done, 1 a run failed or a kind has too few stills, 2 usage.
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { join, resolve as resolvePath } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { describe, runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';
import { resolve as resolveEntry } from '../dev/entries.mjs';

const USAGE = 'usage: node tools/tells/tells.mjs shoot|sheet <kind>... | score [--seed=1] [--out=build/tells] [--seconds=100] [--blows=12] [--blur=<px>] [--timeout=<s>] [--marks=off] [--with=<flags>] [--dry-run]';
const HERE = fileURLToPath(new URL('.', import.meta.url));
const HOST = 'res://dev/tell_reader/tell_reader.tscn';
export const TELLS = ['early', 'mid', 'late'];
/** What twenty stills are made of: the parts of the wind-up in turn, and as many recoveries as walks. */
export const WANT = { tell: 10, recovery: 5, walk: 5, blows: 8 };
/** A still that says "nobody" is no still if somebody begins within so many ticks. */
export const CALM = 10;

export function parseArgv(argv) {
  const o = { seed: 1, out: join(ROOT, 'build', 'tells'), seconds: 100, blows: 12, blur: 1.6, timeout: 200, 'dry-run': false, marks: 'on', with: [] };
  const names = [];
  for (const a of argv) {
    const m = /^--([a-z-]+)(?:=(.+))?$/.exec(a);
    if (!m && !a.startsWith('-')) names.push(a);
    else if (m?.[1] === 'dry-run' && m[2] === undefined) o['dry-run'] = true;
    else if (m?.[1] === 'out' && m[2]) o.out = resolvePath(m[2]);
    else if (m?.[1] === 'marks' && ['on', 'off'].includes(m[2])) o.marks = m[2];
    else if (m?.[1] === 'with' && m[2]) o.with.push(...m[2].split(',').map((x) => (x.startsWith('--') ? x : `--${x}`)));
    else if (['seed', 'seconds', 'blows', 'blur', 'timeout'].includes(m?.[1]) && Number(m[2]) >= 0) o[m[1]] = Number(m[2]);
    else return { error: `tells: bad argument ${a}` };
  }
  return { verb: names[0], kinds: names.slice(1), o };
}

export const setName = (kind) => kind.replace(':', '_');

/** The scene, its flags and the host's environment for one kind. */
export function launch(kind, cases, o, dir) {
  const [id, phase] = kind.split(':');
  const boss = cases.bosses.includes(id);
  const c = boss ? cases.boss : cases.foe;
  const own = boss ? [`--boss=${id}`, `--phase=${phase ?? 1}`] : [`--beat-crowd=${Array(c.crowd).fill(id).join('+')}`];
  return {
    scene: c.scene,
    flags: [...c.flags, ...own, `--seed=${o.seed}`, ...cases.switches, ...(o.with ?? [])],
    env: { GTAI_TELLS_SCENE: c.scene, GTAI_TELLS_KIND: id, GTAI_TELLS_OUT: dir.replace(/\\/g, '/'), GTAI_TELLS_PHASE: boss ? phase ?? '1' : '0', GTAI_TELLS_TICKS: String(o.seconds * 60), GTAI_TELLS_BLOWS: String(o.blows) },
  };
}

/** mulberry32: the same seed gives the same choice and order. */
export function dice(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = Math.imul(a ^ (a >>> 15), a | 1);
    t = (t + Math.imul(t ^ (t >>> 7), t | 61)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}
export function shuffled(list, roll) {
  const out = [...list];
  for (let i = out.length - 1; i > 0; i--) { const j = Math.floor(roll() * (i + 1)); [out[i], out[j]] = [out[j], out[i]]; }
  return out;
}

/** The twenty of one kind, mixed: wind-ups whose blow came, each blow once before any twice, early, middle and late in
 *  turn; and stills in which nobody does anything nor begins to. {picked, short: what is missing}. */
export function choose(doc, seed) {
  const roll = dice(seed);
  const tells = shuffled(doc.stills.filter((s) => TELLS.includes(s.part) && s.came), roll);
  const picked = [];
  const used = new Map();
  for (let i = 0; picked.length < WANT.tell && i < WANT.tell * 3; i++) {
    const part = TELLS[i % TELLS.length];
    const free = tells.filter((s) => s.part === part && !picked.includes(s));
    if (free.length) {
      const next = free.reduce((a, b) => ((used.get(b.blow) ?? 0) < (used.get(a.blow) ?? 0) ? b : a));
      picked.push(next);
      used.set(next.blow, (used.get(next.blow) ?? 0) + 1);
    }
  }
  const calm = (s) => !doc.tell_starts.some((t) => t > s.tick && t - s.tick <= CALM);
  const quiet = {};
  for (const part of ['recovery', 'walk']) {
    quiet[part] = shuffled(doc.stills.filter((s) => s.part === part && calm(s)), roll).slice(0, WANT[part]);
    picked.push(...quiet[part]);
  }
  const short = [];
  if (picked.length < 20) short.push(`${picked.length} of 20 stills`);
  if (used.size < WANT.blows) short.push(`${used.size} of ${WANT.blows} blows`);
  return { picked: shuffled(picked, roll), short };
}

/** The letters of the foes in one still, from left to right, and who is right to name (none: "nobody"). */
export function lettered(still, box) {
  const foes = still.foes.filter((f) => f.x >= box.x && f.x < box.x + box.w && f.y >= box.y && f.y < box.y + box.h)
    .sort((a, b) => a.x - b.x || a.id - b.id).map((f, i) => ({ ...f, letter: String.fromCharCode(65 + i) }));
  return { foes, right: TELLS.includes(still.part) ? foes.filter((f) => f.tells > 0).map((f) => f.letter) : [] };
}

/** Who guesses wins this often: half "nobody", else any letter alike. */
export const chance = (rows) => rows.reduce((n, r) => n + (r.right.length ? 0.5 * r.right.length / r.foes.length : 0.5), 0);

export function score(truth, answers) {
  const says = new Map(answers.map((a) => [Number(a.n), a]));
  const rows = truth.rows.map((r) => {
    const a = says.get(r.n) ?? { says: '?', sure: 0, why: 'no answer' };
    const said = String(a.says).trim();
    const ok = r.right.length ? r.right.includes(said.toUpperCase()) : said.toLowerCase() === 'nobody';
    return { ...r, says: said, sure: Number(a.sure), why: a.why, ok };
  });
  const count = (f) => rows.filter(f).length;
  return { kind: truth.kind, rows, right: count((r) => r.ok), of: rows.length, chance: chance(truth.rows),
    seen: count((r) => r.right.length && r.ok), tells: count((r) => r.right.length),
    calm: count((r) => !r.right.length && r.ok), quiets: count((r) => !r.right.length) };
}

async function shoot(kinds, o, out, runner) {
  const cases = JSON.parse(readFileSync(join(HERE, 'cases.json'), 'utf8'));
  let bad = 0;
  for (const kind of kinds) {
    const dir = join(o.out, 'raw', `${setName(kind)}_s${o.seed}`);
    const l = launch(kind, cases, o, dir);
    const r = resolveEntry(l.scene, l.flags);
    if (!r.ok || r.problems.length) { out(`tells: ${kind}: ${r.error ?? r.problems.map((p) => p.arg).join(' ')}`); return 2; }
    const args = ['--position', '0,1440', '--resolution', '1280x800', '--fixed-fps', '60', '--disable-vsync', '--audio-driver', 'Dummy', HOST, '--', ...r.userArgs];
    if (o['dry-run']) { out(`${kind}: ${args.join(' ')}`); continue; }
    if (existsSync(join(dir, 'stills.json'))) rmSync(dir, { recursive: true });  // an earlier take of this very tool
    mkdirSync(dir, { recursive: true });
    const res = await runner(args, { headless: false, timeoutMs: o.timeout * 1000, name: 'tells', env: { ...process.env, ...l.env }, stopOn: SCRIPT_ERROR });
    writeFileSync(join(dir, 'run.log'), res.out);
    const file = join(dir, 'stills.json');
    const error = res.out.split(/\r?\n/).find((x) => SCRIPT_ERROR.test(x));
    if (error || !existsSync(file)) { out(`tells: ${kind} FAILED: ${error?.trim() ?? describe(res)}; ${join(dir, 'run.log')}`); bad += 1; continue; }
    const doc = JSON.parse(readFileSync(file, 'utf8'));
    const n = (p) => doc.stills.filter((s) => s.part === p).length;
    const c = choose(doc, o.seed);
    out(`${kind}: ${['early', 'mid', 'late', 'blow', 'recovery', 'walk'].map((p) => `${p} ${n(p)}`).join(', ')} in ${doc.ticks} ticks${c.short.length ? `; SHORT: ${c.short.join(', ')}` : ''}  (${describe(res)})`);
  }
  return bad ? 1 : 0;
}

/** Draws the reader's pictures and keeps the truth apart from them. */
function sheet(kinds, o, out) {
  let bad = 0;
  for (const kind of kinds) {
    const raw = join(o.out, 'raw', `${setName(kind)}_s${o.seed}`);
    const name = `${setName(kind)}${o.marks === 'off' ? '_bare' : ''}`;
    const doc = JSON.parse(readFileSync(join(raw, 'stills.json'), 'utf8'));
    const { picked, short } = choose(doc, o.seed);
    if (short.length) { out(`tells: ${kind} is SHORT: ${short.join(', ')}`); bad += 1; continue; }
    const code = `set_${Math.floor(dice([...name].reduce((h, c) => Math.imul(h ^ c.charCodeAt(0), 16777619), 2166136261))() * 9000 + 1000)}`;
    const truth = { schema: 'gtai.tell-truth/1', kind: o.marks === 'off' ? `${kind}, marks hidden` : kind, set: code, seed: o.seed, blur: o.blur, rows: picked.map((s, i) => {
      const box = frame(s, doc.size);
      const { foes, right } = lettered(s, box);
      return { n: i + 1, still: s.file, part: s.part, tick: s.tick, blow: s.blow, what: s.what, left: s.left, total: s.total, box, foes, right };
    }) };
    for (const d of ['truth', 'read']) mkdirSync(join(o.out, d), { recursive: true });
    const plan = join(o.out, 'truth', `${name}.json`);
    writeFileSync(plan, `${JSON.stringify(truth, null, 1)}\n`);
    const res = spawnSync('python', [join(HERE, 'draw.py'), plan, o.marks === 'off' ? join(raw, 'bare') : raw, join(o.out, 'read', code)], { encoding: 'utf8' });
    if (res.status !== 0) { out(`tells: ${kind}: ${res.stderr.trim()}`); bad += 1; continue; }
    out(`${kind}: ${join(o.out, 'read', code)}`);
  }
  return bad ? 1 : 0;
}

export const CUT = { w: 960, h: 600 };
/** The part of the picture the reader gets: round the middle of Rivet and the one the still is about. */
export function frame(s, [w, h]) {
  const it = s.foes.find((f) => f.id === s.who);
  const at = (mid, cut, full) => Math.round(Math.min(Math.max(mid - cut / 2, 0), full - cut));
  return { x: at((it.x + s.rivet[0]) / 2, CUT.w, w), y: at((it.y + s.rivet[1]) / 2, CUT.h, h), ...CUT };
}

function table(o, out) {
  const all = readdirSync(join(o.out, 'truth')).filter((f) => f.endsWith('.json')).map((f) => JSON.parse(readFileSync(join(o.out, 'truth', f), 'utf8')))
    .filter((t) => existsSync(join(o.out, 'read', t.set, 'answers.json')))
    .map((t) => score(t, JSON.parse(readFileSync(join(o.out, 'read', t.set, 'answers.json'), 'utf8')))).sort((a, b) => a.right - b.right);
  out('| kind | right | chance | wind-ups named | quiet called quiet | wind-up, ticks |\n|---|---|---|---|---|---|');
  for (const s of all) {
    const spans = [...new Set(s.rows.filter((r) => r.right.length).map((r) => r.total))].sort((a, b) => a - b);
    out(`| ${s.kind} | ${s.right} of ${s.of} | ${s.chance.toFixed(1)} | ${s.seen} of ${s.tells} | ${s.calm} of ${s.quiets} | ${spans[0]}${spans.length > 1 ? ` to ${spans.at(-1)}` : ''} |`);
  }
  writeFileSync(join(o.out, 'score.json'), `${JSON.stringify(all, null, 1)}\n`);
  return 0;
}

export async function main(argv, { runner = runGodot, out = console.log } = {}) {
  const p = parseArgv(argv);
  if (p.error || !['shoot', 'sheet', 'score'].includes(p.verb) || (p.verb !== 'score' && !p.kinds.length)) { out(`${p.error ?? 'tells: what?'}\n${USAGE}`); return 2; }
  if (p.verb === 'shoot') return shoot(p.kinds, p.o, out, runner);
  return p.verb === 'sheet' ? sheet(p.kinds, p.o, out) : table(p.o, out);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(await main(process.argv.slice(2)));
