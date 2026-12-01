import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { DRAFT_UNTIL, areaOf, audit, census, draft } from './dev_manifest.mjs';

function tree(t) {
  const root = mkdtempSync(join(tmpdir(), 'gtai-dev-manifest-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const put = (p, s) => {
    mkdirSync(dirname(join(root, p)), { recursive: true });
    writeFileSync(join(root, p), s, 'utf8');
  };
  put('project/dev/gauntlet/gauntlet.gd', 'extends Node\n## Headless and live gauntlet entry.\n');
  put('project/dev/foes_n40/probe.gd', 'class_name FoeProbe\nextends Node\n## Counts foe steps.\n');
  put('project/dev/lonely/a.gd', 'extends Node\n');
  put('project/tests/unit/test_x.gd', 'const G = preload("res://dev/gauntlet/gauntlet.gd")\n');
  put('tools/perf/x.mjs', "const p = 'res://dev/gauntlet/gauntlet.tscn';\n");
  put('project/dev/gauntlet/other.gd', 'func f() -> void:\n\tFoeProbe.new()\n');
  return { root, put };
}

test('census: purpose from the first ## line, users by res:// path or class_name, by kind', (t) => {
  const { root } = tree(t);
  const c = census(root);
  assert.deepEqual(Object.keys(c), ['foes_n40', 'gauntlet', 'lonely']);
  assert.equal(c.gauntlet.purpose, 'Headless and live gauntlet entry.');
  assert.deepEqual(c.gauntlet.users, ['test project/tests/unit/test_x.gd', 'tool tools/perf/x.mjs']);
  assert.deepEqual(c.foes_n40.users, ['dev project/dev/gauntlet/other.gd']);
  assert.deepEqual(c.lonely.users, []);
});

test('drafts: load-bearing dirs are permanent, lane dirs expire; owners by name', (t) => {
  const { root } = tree(t);
  const c = census(root);
  assert.equal(draft('gauntlet', c.gauntlet).keep, 'permanent');
  assert.equal(draft('foes_n40', c.foes_n40).keep, `until ${DRAFT_UNTIL}`);
  assert.deepEqual(draft('lonely', c.lonely).users, ['none found by the census']);
  assert.deepEqual(['gauntlet', 'foes_n33', 'melee_n31', 'range', 'bench', 'sim', 'prologue_yard', 'noir'].map(areaOf), ['02', '04', '03', '06', '08', '07', '01', '05']);
});

test('audit: unowned, invalid and expired dirs', (t) => {
  const { root, put } = tree(t);
  const ok = { keep: 'permanent', owner_area: '02', purpose: 'x', schema: 'gtai.dev-manifest/1', users: ['tool a'] };
  put('project/dev/gauntlet/dev.json', JSON.stringify(ok));
  put('project/dev/foes_n40/dev.json', JSON.stringify({ ...ok, keep: 'until 2026-12-01' }));
  put('project/dev/lonely/dev.json', JSON.stringify({ ...ok, owner_area: 'eleven' }));
  const a = audit(root, '2026-12-02');
  assert.deepEqual(a.unowned, []);
  assert.deepEqual(a.expired, ['foes_n40']);
  assert.equal(a.invalid.length, 1);
  assert.match(a.invalid[0], /^lonely: /);
  assert.deepEqual(audit(root, '2026-12-01').expired, [], 'the keep day itself is still kept');
});
