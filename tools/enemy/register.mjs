#!/usr/bin/env node
// The enemy register (n35): every enemy kind x the polish pipeline's stages.
//   node tools/enemy/register.mjs              compute every stage, write docs/enemies/register.md + build/enemy/register.json
//   node tools/enemy/register.mjs --check      exit 1 on any issue (a deployed kind with an unwaived fail, a computed
//                                              state that contradicts the recorded one, a spawn rule broken, a new
//                                              waiver, a stale page)
//   node tools/enemy/register.mjs --sync       record every computed pass/fail into enemy_register.json (never adds a waiver)
//   node tools/enemy/register.mjs --update     tighten the waiver baseline (tools/enemy/waivers.json) to the waivers recorded now
//   node tools/enemy/register.mjs --accept-waiver="why"   take today's waivers, new ones included, into the baseline
//   node tools/enemy/register.mjs --kind=<id>  one kind's stages, each open one with its command and bar
//   node tools/enemy/register.mjs --new=<id> [--art=<prefix>]   add an in_pipeline row (every stage fail)
// lintCheck() is lint's `enemy-register`: the same rules over the table stages only (see sources.mjs).
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { ROOT } from '../lib/repo.mjs';
import { evaluate, STAGE_IDS } from './merge.mjs';
import { renderPage } from './page.mjs';
import { addKind, kindLines } from './scaffold.mjs';
import { loadEvidence, loadTables, REGISTER } from './sources.mjs';

export const PAGE = 'docs/enemies/register.md';
export const OUT = 'build/enemy/register.json';
export const BASELINE = 'tools/enemy/waivers.json';
const BASE_SCHEMA = 'gtai.enemy-waivers/1';

export const loadBaseline = (root) => (existsSync(join(root, BASELINE)) ? JSON.parse(readFileSync(join(root, BASELINE), 'utf8')) : null);

/** Lint's check: table stages, spawn rules, the ratchet. */
export function lintCheck(root = ROOT) {
  try {
    const r = evaluate(loadTables(root), null, loadBaseline(root));
    return { name: 'enemy-register', ok: !r.issues.length, issues: [...r.issues, ...r.notes] };
  } catch (e) {
    return { name: 'enemy-register', ok: false, issues: [`enemy register unreadable: ${e.message}`] };
  }
}

/** Every stage computed (evidence included). */
export function full(root = ROOT) {
  const inp = loadTables(root);
  const result = evaluate(inp, loadEvidence(root, inp.register), loadBaseline(root));
  return { inp, result, page: renderPage(inp.register, result) };
}

/** Evidence paths a hand stage cites that are not on disk (repo-relative only; `:line` stripped). */
export function missingEvidence(root, register) {
  const out = [];
  for (const k of register.kinds) {
    for (const [id, rec] of Object.entries(k.stages)) {
      const path = rec.evidence?.replace(/:[\d,-]+$/, '');
      if (path && !/^[A-Za-z]:[\\/]/.test(path) && !existsSync(join(root, path))) out.push(`${k.id}/${id}: evidence ${rec.evidence} not found`);
    }
  }
  return out;
}

/** Writes computed pass/fail into the recorded states; a waived stage stays waived unless it passes. */
export function sync(register, result) {
  for (const k of register.kinds) {
    const row = result.rows.find((r) => r.kind === k.id);
    for (const id of STAGE_IDS) {
      const c = row.stages[id];
      if (!c.computed || c.recorded === c.computed || (['waived', 'decided'].includes(c.recorded) && c.computed === 'fail')) continue;
      k.stages[id] = { state: c.computed, ...(c.computed === 'pass' ? {} : { note: c.detail }) };
    }
  }
  return register;
}

function writeBaseline(root, waived, accepted) {
  const prior = loadBaseline(root);
  const doc = { schema: BASE_SCHEMA, waivers: [...waived].sort(), accepted: [...(prior?.accepted ?? []), ...accepted] };
  writeFileSync(join(root, BASELINE), canonicalJson(doc));
}

function main(argv) {
  const arg = (name) => argv.find((a) => a === name || a.startsWith(`${name}=`));
  const value = (name) => arg(name)?.split('=').slice(1).join('=');
  const { inp, result, page } = full();
  if (arg('--new')) {
    const order = inp.enemies.map((r) => r.id);
    writeFileSync(join(ROOT, REGISTER), canonicalJson(addKind(inp.register, value('--new'), value('--art') || value('--new'), order)));
    console.log(`register: ${value('--new')} added in_pipeline; hold it out of every wave table (gauntlet.json roster_exclude) until it deploys`);
    return 0;
  }
  if (arg('--kind')) {
    for (const line of kindLines(inp.register, result, value('--kind'))) console.log(line);
    return 0;
  }
  if (arg('--sync')) {
    writeFileSync(join(ROOT, REGISTER), canonicalJson(sync(inp.register, result)));
    console.log('register: computed states recorded; re-run to see the result');
    return 0;
  }
  if (arg('--update') || arg('--accept-waiver')) {
    const why = value('--accept-waiver');
    if (arg('--accept-waiver') && !why) return console.error('--accept-waiver needs ="<why>"'), 2;
    const base = loadBaseline(ROOT);
    const prior = new Set(base?.waivers ?? []);
    const added = base ? result.waived.filter((k) => !prior.has(k)) : []; // no baseline yet: the first one is today's set
    if (added.length && !why) return console.error(`new waivers ${added.join(', ')}: use --accept-waiver="<why>"`), 1;
    const date = new Date().toISOString().slice(0, 10);
    writeBaseline(ROOT, result.waived, added.map((key) => ({ date, key, reason: why })));
    console.log(`register: waiver baseline ${prior.size} -> ${result.waived.length}`);
    return 0;
  }
  const stale = existsSync(join(ROOT, PAGE)) && readFileSync(join(ROOT, PAGE), 'utf8') === page ? [] : [`${PAGE} is stale: run node tools/enemy/register.mjs`];
  const issues = [...result.issues, ...missingEvidence(ROOT, inp.register)];
  if (arg('--check')) {
    for (const i of [...issues, ...stale]) console.log(`FAIL ${i}`);
    for (const n of result.notes) console.log(`note ${n}`);
    console.log(`register: ${result.rows.length} kinds, ${result.waived.length} waivers, ${issues.length + stale.length} issue(s)`);
    return issues.length + stale.length ? 1 : 0;
  }
  mkdirSync(dirname(join(ROOT, PAGE)), { recursive: true });
  writeFileSync(join(ROOT, PAGE), page);
  mkdirSync(dirname(join(ROOT, OUT)), { recursive: true });
  writeFileSync(join(ROOT, OUT), `${JSON.stringify({ schema: 'gtai.enemy-register-out/1', ...result, issues }, null, 2)}\n`);
  for (const i of issues) console.log(`FAIL ${i}`);
  for (const n of result.notes) console.log(`note ${n}`);
  console.log(`register: wrote ${PAGE} and ${OUT}: ${result.rows.length} kinds, ${result.waived.length} waivers, ${issues.length} issue(s)`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(main(process.argv.slice(2)));
