#!/usr/bin/env node
// Lint check `textures` (PF-10): every `*.png.import` follows tools/lint/texture_policy.json.
//   bc7        BC7 (`compress/mode=2`, `high_quality=true`) under the folders the owner put under BC7
//              (docs/decisions.md 2026-11-08 world/combo-bikes-bc7)
//   lossless   lossless (`compress/mode=0`) for HUD, UI and soft-alpha FX (STANDARDS AST format table)
//   no-mips    no mipmaps for HUD and UI
//   ast05-side at most `max_side` px per side (AST-05)
//   ast05-mb   at most `max_gpu_mb` on the GPU (AST-05)
//   compress-to `detect_3d/compress_to=0` (AST-04)
// A file in `exceptions` (naming its decision line) is exempt from the rules it lists. Today's
// violations sit in tools/lint/texture_baseline.json, which only shrinks: a violation outside it fails,
// a baseline entry that no longer violates prints `tighten:` (run with --prune to drop it).
// AST-03 (mipmaps only with a *_WITH_MIPMAPS filter) cannot be known from the import, so it is a count.
//   node tools/lint/textures.mjs [--prune] [--json]
import { readFileSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { inventory, MB, ROOT } from '../perf/textures.mjs';

export const POLICY_FILE = join(ROOT, 'tools/lint/texture_policy.json');
export const BASELINE_FILE = join(ROOT, 'tools/lint/texture_baseline.json');

const under = (path, dirs) => dirs.some((d) => path === d || path.startsWith(`${d}/`));

/** The rule ids one inventory record breaks under `policy` (before exceptions and baseline). */
export function violations(rec, policy) {
  const out = [];
  if (under(rec.path, policy.bc7_dirs) && rec.format !== 'bc7') out.push('bc7');
  if (under(rec.path, policy.lossless_dirs) && rec.mode !== 0) out.push('lossless');
  if (under(rec.path, policy.no_mips_dirs) && rec.mips) out.push('no-mips');
  if (rec.size) {
    const limit = rec.sizeLimit > 0 ? Math.min(rec.sizeLimit, Math.max(rec.size.w, rec.size.h)) : Math.max(rec.size.w, rec.size.h);
    if (limit > policy.max_side) out.push('ast05-side');
  }
  if (rec.gpu > policy.max_gpu_mb * MB) out.push('ast05-mb');
  if (rec.compressTo !== 0) out.push('compress-to');
  return out;
}

/** {issues, warnings, found}: found = path -> rules still broken after exceptions (the would-be baseline). */
export function judge(records, policy, baseline) {
  const exempt = new Map((policy.exceptions ?? []).map((e) => [e.path, new Set(e.rules)]));
  const base = baseline.files ?? {};
  const issues = [];
  const found = {};
  let mipCount = 0;
  for (const r of records) {
    if (r.mips) mipCount += 1;
    const rules = violations(r, policy).filter((v) => !exempt.get(r.path)?.has(v));
    if (!rules.length) continue;
    found[r.path] = rules;
    const fresh = rules.filter((v) => !(base[r.path] ?? []).includes(v));
    for (const v of fresh) issues.push(`${r.path}: ${v} (${describe(v, r, policy)})`);
  }
  const warnings = [];
  for (const [path, rules] of Object.entries(base)) {
    const gone = rules.filter((v) => !(found[path] ?? []).includes(v));
    if (gone.length) warnings.push(`tighten: ${path} no longer breaks ${gone.join(', ')}; run node tools/lint/textures.mjs --prune`);
  }
  warnings.push(`AST-03 advisory: ${mipCount} imports generate mipmaps; each needs a *_WITH_MIPMAPS filter where drawn`);
  return { issues, warnings, found };
}

function describe(rule, r, policy) {
  const dims = r.size ? `${r.size.w}x${r.size.h}` : '?';
  return {
    bc7: `is ${r.format}; folders ${policy.bc7_dirs.join(', ')} import as BC7: compress/mode=2, compress/high_quality=true`,
    lossless: `is ${r.format}; HUD, UI and soft FX stay lossless: compress/mode=0`,
    'no-mips': 'HUD and UI import without mipmaps: mipmaps/generate=false',
    'ast05-side': `${dims} is over ${policy.max_side} px a side (AST-05): split it or add an exception naming a decision line`,
    'ast05-mb': `${(r.gpu / MB).toFixed(1)} MB on the GPU is over ${policy.max_gpu_mb} MB (AST-05): BC7, split, or an exception`,
    'compress-to': 'detect_3d/compress_to must be 0 (AST-04)',
  }[rule];
}

export const readJson = (f) => JSON.parse(readFileSync(f, 'utf8'));

/** The lint plug-in contract (09 CH-05): {name, ok, issues, warnings}. */
export function check(records = inventory(), policy = readJson(POLICY_FILE), baseline = readJson(BASELINE_FILE)) {
  const { issues, warnings } = judge(records, policy, baseline);
  return { name: 'textures', ok: !issues.length, issues, warnings };
}

/** The baseline with every entry cut to what still breaks (never adds a file or a rule). */
export function pruned(baseline, found) {
  const files = {};
  for (const [path, rules] of Object.entries(baseline.files ?? {})) {
    const keep = rules.filter((v) => (found[path] ?? []).includes(v));
    if (keep.length) files[path] = keep;
  }
  return { ...baseline, files };
}

function main(argv) {
  if (argv.includes('--prune')) {
    const base = readJson(BASELINE_FILE);
    const { found } = judge(inventory(), readJson(POLICY_FILE), base);
    const next = pruned(base, found);
    writeFileSync(BASELINE_FILE, `${JSON.stringify(next, null, 2)}\n`);
    console.log(`textures: baseline ${Object.keys(base.files).length} -> ${Object.keys(next.files).length} files`);
    return 0;
  }
  const c = check();
  if (argv.includes('--json')) console.log(JSON.stringify(c, null, 2));
  else {
    console.log(`${c.ok ? 'ok  ' : 'FAIL'} textures`);
    for (const i of [...c.issues, ...c.warnings]) console.log(`     ${i}`);
  }
  return c.ok ? 0 : 1;
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) process.exit(main(process.argv.slice(2)));
