import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import test from 'node:test';
import { ROOT } from '../lib/repo.mjs';
import { readTiers, split, toolTests } from './run_tools.mjs';

const tiers = readTiers();

test('every tools/**/*.test.mjs is in exactly one tier; every listed file exists and says why', () => {
  const files = toolTests();
  const s = split(files, tiers);
  assert.equal(s.fast.length + s.slow.length + s.quarantined.length, files.length);
  for (const [f, why] of Object.entries({ ...tiers.slow, ...tiers.quarantine })) {
    assert.ok(existsSync(join(ROOT, f)), `${f} is listed but gone`);
    assert.ok(typeof why === 'string' && why.length > 10, `${f} needs a reason`);
  }
  for (const f of Object.keys(tiers.slow)) assert.ok(!(f in tiers.quarantine), `${f} is in two tiers`);
});

test('quarantine is small and owned', () => {
  const q = Object.entries(tiers.quarantine);
  assert.ok(q.length <= 5, `${q.length} quarantined (the bar is 5)`);
  for (const [f, why] of q) assert.match(why, /^area (0[1-9]|10|tools)\b/, `${f}: name the owner area first`);
});

test('the fast tier launches no Godot (the commit hook runs it)', () => {
  const s = split(toolTests(), tiers);
  const godot = s.fast.filter((f) => !f.endsWith('tool_tiers.test.mjs') && /\brunGodot\(|GODOT_BIN\b.*spawn|spawn[^\n]*GODOT_BIN/.test(readFileSync(join(ROOT, f), 'utf8')));
  assert.deepEqual(godot, []);
});

test('a new tools dir is gated without an AGENTS.md edit: discovery is a walk, not a glob list', () => {
  assert.ok(toolTests().includes('tools/tests/tool_tiers.test.mjs'));
  assert.ok(toolTests().every((f) => f.startsWith('tools/') && f.endsWith('.test.mjs')));
});
