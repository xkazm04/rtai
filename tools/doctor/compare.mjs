#!/usr/bin/env node
// Off against on: the same scenes and seeds without and with the flags after `--`, and what changed.
//   node tools/doctor/doctor.mjs compare <case>... [--seed=1..3] [--seconds=30] [--out=<dir>] [--reuse] -- <flags>
// A finding is NEW, GONE or STILL there. While both runs take the same course (the sim's own hash, second by
// second), two findings are one when they are of one kind and at one place. Once the courses part (a sim switch),
// places mean nothing: they are matched by kind and count, the nearest first, and the report says so.
// --reuse keeps the runs already in --out, so a long comparison can be made one capture slot at a time.
// Output: <out>/compare.html (stills side by side) and compare.json. Exit: 0 it ran, 1 a run failed, 2 usage.
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join, resolve as resolvePath } from 'node:path';
import { ROOT } from '../lib/repo.mjs';
import { runGodot } from '../lib/godot.mjs';
import { RULES, cases, parseArgv, play, prepare } from './doctor.mjs';

const USAGE = 'usage: node tools/doctor/doctor.mjs compare <case|scene>... [--seed=1..3] [--seconds=30] [--out=<dir>] [--reuse] [--walk=on|off] -- <flags>';
/** Two findings of one kind this near (m) are the same fault, while the two runs take the same course. */
export const SAME_M = 4;

/** "3", "1..3" or "1,4,7". */
export function seeds(text) {
  const range = /^(\d+)\.\.(\d+)$/.exec(text);
  if (range) return Number(range[2]) >= Number(range[1]) ? Array.from({ length: range[2] - range[1] + 1 }, (_, i) => Number(range[1]) + i) : null;
  return /^\d+(,\d+)*$/.test(text) ? text.split(',').map(Number) : null;
}

/** True when the sim went the same way in both runs; a report without a course counts as parted. */
export function sameCourse(a, b) {
  return !!a.course?.length && a.course.length === b.course?.length && a.course.every((h, i) => h === b.course[i]);
}

const apart = (a, b) => Math.hypot(a.place[0] - b.place[0], a.place[1] - b.place[1]);

/** The findings of one scene and seed, paired: {gone: [off], fresh: [on], still: [[off, on]]}. */
export function pair(off, on, same) {
  const wanted = [];
  off.forEach((a, i) => on.forEach((b, k) => {
    if (a.rule !== b.rule) return;
    const d = same && a.key === b.key ? 0 : apart(a, b);
    if (!same || d <= SAME_M) wanted.push({ i, k, d });
  }));
  const used = [new Set(), new Set()];
  const still = [];
  for (const { i, k } of wanted.sort((x, y) => x.d - y.d)) {
    if (used[0].has(i) || used[1].has(k)) continue;
    used[0].add(i);
    used[1].add(k);
    still.push([off[i], on[k]]);
  }
  return { gone: off.filter((_, i) => !used[0].has(i)), fresh: on.filter((_, k) => !used[1].has(k)), still };
}

/** [{id, seed, off: report, on: report}] -> each scene judged, and the counts by kind over all. */
export function judge(runs) {
  const scenes = runs.map((r) => {
    const same = sameCourse(r.off, r.on);
    return { id: r.id, seed: r.seed, same, ...pair(r.off.findings, r.on.findings, same) };
  });
  const kinds = {};
  const count = (rule, key) => {
    kinds[rule] ??= { off: 0, on: 0, gone: 0, fresh: 0, still: 0 };
    kinds[rule][key] += 1;
  };
  for (const s of scenes) {
    for (const f of s.gone) { count(f.rule, 'off'); count(f.rule, 'gone'); }
    for (const f of s.fresh) { count(f.rule, 'on'); count(f.rule, 'fresh'); }
    for (const [a] of s.still) { count(a.rule, 'off'); count(a.rule, 'on'); count(a.rule, 'still'); }
  }
  const unread = [...new Set(runs.flatMap((r) => [...Object.keys(r.off.unread ?? {}), ...Object.keys(r.on.unread ?? {})]))].sort();
  const blind = RULES.filter((rule) => !runs.some((r) => r.off.looks?.[rule] || r.on.looks?.[rule]));
  return { scenes, kinds, unread, blind };
}

const where = (f) => `at ${f.place.join(', ')} tick ${f.tick}`;

/** The list a director reads: by kind, then every new and gone one with its place. */
export function text(result, flags) {
  const parted = result.scenes.filter((s) => !s.same);
  const lines = [`doctor compare: ${flags.join(' ')} against without, ${result.scenes.length} run pair(s)`];
  if (parted.length) lines.push(`  THE RUNS TAKE ANOTHER COURSE with it on in ${parted.map((s) => `${s.id} seed ${s.seed}`).join(', ')}: matched by kind and count there, not by place`);
  lines.push('  kind              off   on  new gone still');
  for (const rule of RULES.filter((r) => result.kinds[r])) {
    const k = result.kinds[rule];
    lines.push(`  ${rule.padEnd(15)} ${[k.off, k.on, k.fresh, k.gone, k.still].map((n) => String(n).padStart(4)).join(' ')}`);
  }
  if (!Object.keys(result.kinds).length) lines.push('  nothing found either way');
  for (const s of result.scenes) {
    for (const f of s.fresh) lines.push(`  NEW   ${s.id} seed ${s.seed}  ${f.rule}: ${f.what}, ${where(f)}`);
    for (const f of s.gone) lines.push(`  GONE  ${s.id} seed ${s.seed}  ${f.rule}: ${f.what}, ${where(f)}`);
    for (const [, b] of s.still) lines.push(`  STILL ${s.id} seed ${s.seed}  ${b.rule}: ${b.what}, ${where(b)}`);
  }
  if (result.blind.length) lines.push(`  NOT COVERED in any run: ${result.blind.join(', ')}`);
  if (result.unread.length) lines.push(`  NOT READ: ${result.unread.join(', ')}`);
  return lines.join('\n');
}

const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c]);

/** One page: new first, then gone, then still there; each row is off on the left, on on the right. */
export function comparePage(result, flags) {
  const cell = (s, arm, f) => f ? `<figure>${f.still ? `<img loading="lazy" src="${arm}/s${s.seed}/${esc(s.id)}/${esc(f.still)}" alt="${esc(f.what)}">` : ''}<figcaption><b>${arm}</b> ${esc(f.what)}<br><small>${where(f)}</small></figcaption></figure>` : `<figure class="none">${arm}: not found</figure>`;
  const rows = result.scenes.flatMap((s) => [
    ...s.fresh.map((f) => ({ s, tag: 'new', off: null, on: f })),
    ...s.gone.map((f) => ({ s, tag: 'gone', off: f, on: null })),
    ...s.still.map(([a, b]) => ({ s, tag: 'still', off: a, on: b })),
  ]);
  const order = ['new', 'gone', 'still'];
  rows.sort((a, b) => order.indexOf(a.tag) - order.indexOf(b.tag) || (b.on ?? b.off).bad - (a.on ?? a.off).bad);
  const body = rows.map(({ s, tag, off, on }) => `<section class="${tag}"><h2>${tag.toUpperCase()} ${esc((on ?? off).rule.replace(/_/g, ' '))} <small>${esc(s.id)}, seed ${s.seed}${s.same ? '' : ', runs parted: matched by kind'}</small></h2><div>${cell(s, 'off', off)}${cell(s, 'on', on)}</div></section>`);
  const head = Object.entries(result.kinds).map(([rule, k]) => `<tr><td>${esc(rule)}</td><td>${k.off}</td><td>${k.on}</td><td>${k.fresh}</td><td>${k.gone}</td><td>${k.still}</td></tr>`);
  return `<!doctype html><meta charset="utf-8"><title>Scene doctor: off against on</title><style>body{font:15px/1.4 system-ui;margin:24px;background:#f3ead7;color:#17131b}section div{display:grid;grid-template-columns:1fr 1fr;gap:14px;max-width:1950px}figure{margin:0}img{max-width:100%;display:block}.none{border:2px dashed #999;min-height:120px;display:grid;place-items:center}h2{font-size:17px}.new h2{color:#c0341d}td,th{padding:2px 14px;text-align:right}</style><h1>${esc(flags.join(' '))} against without</h1><table><tr><th>kind</th><th>off</th><th>on</th><th>new</th><th>gone</th><th>still</th></tr>${head.join('')}</table>\n${body.join('\n')}\n`;
}

export function parseCompare(argv) {
  const dash = argv.indexOf('--');
  const flags = dash >= 0 ? argv.slice(dash + 1) : [];
  let list = [1];
  let reuse = false;
  const rest = [];
  for (const a of dash >= 0 ? argv.slice(0, dash) : argv) {
    if (a.startsWith('--seed=')) list = seeds(a.slice(7));
    else if (a === '--reuse') reuse = true;
    else rest.push(a);
  }
  if (!list) return { error: 'doctor compare: --seed takes 3, 1..3 or 1,4' };
  if (!flags.length) return { error: 'doctor compare: which flags? put them after --' };
  const p = parseArgv(rest);
  return p.error ? p : { ...p, seeds: list, reuse, flags };
}

/** Runs one arm unless --reuse finds it done; the report, or the reason there is none. */
async function arm(p, c, seed, game, dir, runner) {
  const file = join(dir, 'findings.json');
  if (p.reuse && existsSync(file)) return { doc: JSON.parse(readFileSync(file, 'utf8')) };
  const run = prepare(c, { ...p.o, seed }, game, dir);
  return run.error ? { error: run.error } : play(run.launch, p.o, dir, runner);
}

export async function compareMain(argv, { runner = runGodot, out = console.log } = {}) {
  const p = parseCompare(argv);
  if (p.error) { out(`${p.error}\n${USAGE}`); return 2; }
  const base = resolvePath(p.o.out ?? join(ROOT, 'build', 'doctor', `compare-${new Date().toISOString().slice(0, 16).replace(/[:T]/g, '-')}`));
  const list = cases(p.names);
  const bad = list.flatMap((c) => [[], p.flags].map((game) => prepare(c, { ...p.o, seed: p.seeds[0] }, game, base).error)).find(Boolean);
  if (bad) { out(`doctor: ${bad}`); return 2; }
  if (p.o['dry-run']) { out(`doctor compare: ${list.map((c) => c.id).join(', ')} x seeds ${p.seeds.join(', ')}, without and with ${p.flags.join(' ')}: ${list.length * p.seeds.length * 2} runs`); return 0; }
  mkdirSync(base, { recursive: true });
  const made = JSON.stringify({ flags: p.flags, seconds: p.o.seconds, walk: p.o.walk });
  const meta = join(base, 'compare.meta.json');
  if (p.reuse && existsSync(meta) && readFileSync(meta, 'utf8') !== made) { out(`doctor: ${base} holds runs made with other flags or times; --reuse would mix them`); return 2; }
  writeFileSync(meta, made);
  const runs = [];
  let failed = 0;
  for (const seed of p.seeds) {
    for (const c of list) {
      const off = await arm(p, c, seed, [], join(base, 'off', `s${seed}`, c.id), runner);
      const on = await arm(p, c, seed, p.flags, join(base, 'on', `s${seed}`, c.id), runner);
      if (off.error || on.error) { out(`doctor: ${c.id} seed ${seed} FAILED: ${off.error ?? on.error}`); failed += 1; continue; }
      runs.push({ id: c.id, seed, off: off.doc, on: on.doc });
    }
  }
  const result = judge(runs);
  writeFileSync(join(base, 'compare.json'), JSON.stringify({ schema: 'gtai.doctor-compare/1', flags: p.flags, ...result }, null, 1));
  writeFileSync(join(base, 'compare.html'), comparePage(result, p.flags));
  out(text(result, p.flags));
  if (failed) out(`doctor: ${failed} pair(s) did not run and are not in the list`);
  out(`doctor: ${join(base, 'compare.html')}`);
  return failed ? 1 : 0;
}
