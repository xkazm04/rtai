#!/usr/bin/env node
// The flag census (09 CH-02).
//   node tools/flags/census.mjs [--copies] [--json]
// --copies: every live registry row still copied into a GDScript entry's `const KNOWN_FLAGS`/`KNOWN`
//   list (FP-1: an entry declares only its own flags). The entry-valued flags --seed/--bot/--result stay
//   (migrate.mjs ENTRY_VALUE_FLAGS) and are not counted.
// default: per live row, its readers by layer (boot/core/features, dev, tests) and whether any reader
//   names a before value (`"--x=off"`, `"--x=before"`, ...); written to build/flags/census.json.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, ownGdFiles, rel } from '../lib/repo.mjs';
import { readSpec } from '../dev/entries.mjs';
import { ENTRY_VALUE_FLAGS } from './migrate.mjs';
import { readRegistry } from './registry.mjs';

const BEFORE = /^(off|before|legacy|grid|old)$/;

/** [{file, flag}] for copies of live rows in entry lists. files: [{path, src}]. */
export function copies(files, reg) {
  const out = [];
  for (const { path, src } of files) {
    const spec = readSpec(src);
    for (const flag of spec?.flags ?? []) if (reg.live.has(flag) && !ENTRY_VALUE_FLAGS.has(flag)) out.push({ file: path, flag });
  }
  return out;
}

const layerOf = (p) => (/^project\/(boot|core|features|quests)\//.test(p) ? 'shipped' : p.startsWith('project/dev/') ? 'dev' : p.startsWith('project/tests/') ? 'tests' : 'other');

/** {flag: {readers: {shipped, dev, tests}, befores: [value]}} for every live row. */
export function readers(files, reg) {
  const out = Object.fromEntries([...reg.live].sort().map((f) => [f, { readers: { shipped: 0, dev: 0, tests: 0, other: 0 }, befores: [] }]));
  for (const { path, src } of files) {
    const code = src.split('\n').map((l) => l.replace(/#.*$/, '')).join('\n');
    for (const m of code.matchAll(/"(--[a-z0-9][a-z0-9-]*)(?:=([^"\\]*))?"/g)) {
      const row = out[m[1]];
      if (!row) continue;
      row.readers[layerOf(path)]++;
      if (m[2] !== undefined && BEFORE.test(m[2]) && !row.befores.includes(m[2])) row.befores.push(m[2]);
    }
  }
  return out;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const argv = process.argv.slice(2);
  const reg = readRegistry();
  const files = ownGdFiles().map((f) => ({ path: rel(f), src: readFileSync(f, 'utf8') }));
  if (argv.includes('--copies')) {
    const c = copies(files, reg);
    if (argv.includes('--json')) console.log(JSON.stringify(c, null, 2));
    else for (const x of c) console.log(`${x.file}: ${x.flag}`);
    const by = c.reduce((a, x) => ({ ...a, [x.file]: (a[x.file] ?? 0) + 1 }), {});
    console.log(`census: ${c.length} copied game flag(s) in ${Object.keys(by).length} entry list(s)`);
    process.exit(0);
  }
  const r = readers(files, reg);
  const dir = join(ROOT, 'build', 'flags');
  mkdirSync(dir, { recursive: true });
  writeFileSync(join(dir, 'census.json'), `${JSON.stringify({ schema: 'gtai.flag-census/1', flags: r }, null, 2)}\n`);
  const withBefore = Object.values(r).filter((x) => x.befores.length).length;
  const shippedNoRead = Object.entries(r).filter(([, x]) => !x.readers.shipped).length;
  console.log(`census: ${Object.keys(r).length} live rows, ${withBefore} with a named before value, ${shippedNoRead} read by no shipped file; build/flags/census.json`);
}
