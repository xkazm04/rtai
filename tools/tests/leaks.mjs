#!/usr/bin/env node
// The GUT state guard's LEAK lines (09 CH-04): tests/support/gut_pre_run.gd prints one
// `LEAK: <res:// script> <what>` per piece of shared state a test script left changed.
//   node tools/tests/leaks.mjs [build/test-results/unit-tests.log]   per-script leak list + count
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';

const LINE = /^LEAK: (res:\/\/\S+) (.+)$/;

/** [{script, what}] in log order, each distinct pair once (a re-run prints them again). */
export function parseLeaks(log) {
  const seen = new Set();
  const out = [];
  for (const raw of String(log).split(/\r?\n/)) {
    const m = LINE.exec(raw.trim());
    if (!m || seen.has(`${m[1]} ${m[2]}`)) continue;
    seen.add(`${m[1]} ${m[2]}`);
    out.push({ script: m[1], what: m[2] });
  }
  return out;
}

export const ALLOW = join(ROOT, 'tools', 'tests', 'leak_allow.json');

/** The leaking scripts not in the allowlist (phase 2 fails the run on them), sorted. */
export function newLeakers(leaks, allow = JSON.parse(readFileSync(ALLOW, 'utf8'))) {
  return [...new Set(leaks.map((l) => l.script))].filter((s) => !(s in (allow.scripts ?? {}))).sort();
}

/** {script: [what]} */
export const byScript = (leaks) => leaks.reduce((acc, l) => ({ ...acc, [l.script]: [...(acc[l.script] ?? []), l.what] }), {});

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const path = process.argv[2] ?? join(ROOT, 'build', 'test-results', 'unit-tests.log');
  if (!existsSync(path)) {
    console.error(`leaks: no log at ${path}`);
    process.exit(2);
  }
  const groups = byScript(parseLeaks(readFileSync(path, 'utf8')));
  for (const [script, whats] of Object.entries(groups)) {
    console.log(script);
    for (const w of whats) console.log(`  ${w}`);
  }
  console.log(`leaks: ${Object.keys(groups).length} script(s) leaked shared state`);
}
