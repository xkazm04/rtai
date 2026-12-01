#!/usr/bin/env node
// dev/ ownership (09 CH-07): every project/dev/<dir> carries a dev.json
//   {schema: "gtai.dev-manifest/1", owner_area, purpose, users, keep}
// keep is "permanent" or "until YYYY-MM-DD" (the owner renews it by editing that one line).
//   node tools/debt/dev_manifest.mjs            the census: each dir with lines, owner, keep, users; unowned / expired
//   node tools/debt/dev_manifest.mjs --draft    writes a draft dev.json into every dir that has none
//   node tools/debt/dev_manifest.mjs --check    exit 1 when a dir has no (valid) dev.json
// Drafts: owner from the dir's name (AREA_OF), purpose from its first `##` doc line, users from every file
// outside the dir that names `res://dev/<dir>/` or a class_name declared inside it; load-bearing dirs
// (PERMANENT) are permanent, every other dir is kept until DRAFT_UNTIL.
import { existsSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { canonicalJson } from '../lib/canonical_json.mjs';
import { validate } from '../lib/mini_schema.mjs';
import { ROOT } from '../lib/repo.mjs';
import { scan } from './metrics.mjs';

export const SCHEMA_ID = 'gtai.dev-manifest/1';
export const SCHEMA = JSON.parse(readFileSync(new URL('./dev_manifest.schema.json', import.meta.url), 'utf8'));
export const DRAFT_UNTIL = '2026-12-15';
export const PERMANENT = ['arena', 'showcase', 'bench', 'bots', 'gauntlet', 'survival', 'range', 'test_menu', 'selftest',
  'frames', 'sim', 'cast', 'test_player', 'rivet_arsenal', 'view', 'controls'];
/** Owner area by dir-name pattern, first match wins (the lane history behind each, PLAN 09 2.8). */
const AREA_OF = [
  [/^(gauntlet|survival|bots|test_player)$/, '02'], [/^(foes_n3\d|enemy_ai|guard)$/, '04'],
  [/^(fight_n33|melee.*|deaths_n35|routes_n36|arena|bosses|gunplay|human_react|ghost.*)$/, '03'],
  [/^(range|test_menu|controls|overlays)$/, '06'], [/^(bench|perf|handheld)$/, '08'], [/^sim$/, '07'],
  [/^audio$/, '10'], [/^prologue.*$/, '01'], [/^(selftest|cheats)$/, '09'],
];
export const areaOf = (dir) => AREA_OF.find(([re]) => re.test(dir))?.[1] ?? '05';

const classNameOf = (text) => /^class_name\s+(\w+)/m.exec(text)?.[1] ?? null;
const USER_KIND = [[/^tools\//, 'tool'], [/^project\/tests\/scenarios\//, 'scenario'], [/^project\/tests\//, 'test'],
  [/^project\/dev\//, 'dev'], [/^project\//, 'shipped'], [/./, 'other']];

/** {dir: {lines, files, purpose, users: ['tool tools/x.mjs', ...]}} for every project/dev/<dir>. */
export function census(root = ROOT, s = scan(root)) {
  const dirs = [...new Set(s.devFiles.filter((f) => f.includes('/')).map((f) => f.split('/')[0]))].sort();
  const out = {};
  for (const d of dirs) {
    const prefix = `project/dev/${d}/`;
    const inside = s.gd.filter((p) => p.startsWith(prefix));
    const classes = inside.map((p) => classNameOf(s.texts.get(p))).filter(Boolean);
    const re = classes.length ? new RegExp(`\\b(${classes.join('|')})\\b`) : null;
    const users = [];
    for (const [p, t] of s.texts) {
      if (p.startsWith(prefix) || p.endsWith('.md')) continue;
      if (t.includes(`res://dev/${d}/`) || (re && re.test(t))) users.push(`${USER_KIND.find(([k]) => k.test(p))[1]} ${p}`);
    }
    const doc = inside.map((p) => /^##\s*(.+)$/m.exec(s.texts.get(p))?.[1]).find(Boolean) ?? '';
    const lines = inside.reduce((a, p) => a + s.texts.get(p).split('\n').length - 1, 0);
    out[d] = { lines, files: inside.length, purpose: doc, users: users.sort() };
  }
  return out;
}

/** A draft manifest for `dir` from its census row. */
export function draft(dir, row) {
  return {
    keep: PERMANENT.includes(dir) ? 'permanent' : `until ${DRAFT_UNTIL}`,
    owner_area: areaOf(dir),
    purpose: row.purpose || `${dir}: (empty dir; nothing to keep)`,
    schema: SCHEMA_ID,
    users: row.users.length ? row.users : ['none found by the census'],
  };
}

/** {unowned: [dir], invalid: [dir: why], expired: [dir]} as of `today`. */
export function audit(root = ROOT, today = new Date().toISOString().slice(0, 10)) {
  const devDir = join(root, 'project', 'dev');
  const dirs = existsSync(devDir) ? readdirSync(devDir, { withFileTypes: true }).filter((e) => e.isDirectory()).map((e) => e.name).sort() : [];
  const res = { unowned: [], invalid: [], expired: [] };
  for (const d of dirs) {
    const path = join(devDir, d, 'dev.json');
    if (!existsSync(path)) {
      res.unowned.push(d);
      continue;
    }
    let m;
    try {
      m = JSON.parse(readFileSync(path, 'utf8'));
    } catch (e) {
      res.invalid.push(`${d}: ${e.message}`);
      continue;
    }
    const errs = validate(SCHEMA, m);
    if (errs.length) res.invalid.push(`${d}: ${errs[0]}`);
    else if (m.keep !== 'permanent' && m.keep.slice(6) < today) res.expired.push(d);
  }
  return res;
}

function main(argv) {
  if (argv.includes('--check')) {
    const a = audit();
    for (const d of a.unowned) console.log(`project/dev/${d}: no dev.json (node tools/debt/dev_manifest.mjs --draft)`);
    for (const d of a.invalid) console.log(`project/dev/${d}`);
    for (const d of a.expired) console.log(`project/dev/${d}: keep date passed (renew it, or archive the dir)`);
    console.log(`dev-manifest: ${a.unowned.length} unowned, ${a.invalid.length} invalid, ${a.expired.length} expired`);
    return a.unowned.length || a.invalid.length ? 1 : 0;
  }
  const rows = census();
  let written = 0;
  for (const [d, row] of Object.entries(rows)) {
    const path = join(ROOT, 'project', 'dev', d, 'dev.json');
    const have = existsSync(path);
    if (argv.includes('--draft') && !have) {
      writeFileSync(path, canonicalJson(draft(d, row)), 'utf8');
      written++;
    }
    console.log(`${d}\t${row.lines} lines\t${have ? 'dev.json' : 'UNOWNED'}\tarea ${areaOf(d)}\t${row.users.length} users`);
  }
  if (argv.includes('--draft')) console.log(`dev-manifest: ${written} draft(s) written`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) process.exit(main(process.argv.slice(2)));
