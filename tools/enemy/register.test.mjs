import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { ROOT } from '../lib/repo.mjs';
import { inputs, register } from './view_fixture.test.mjs';
import { evaluate } from './merge.mjs';
import { renderPage } from './page.mjs';
import { lintCheck, missingEvidence, sync } from './register.mjs';
import { loadTables } from './sources.mjs';
import { parseAliases, parseTypesGd, tableTypes } from './types.mjs';

test('the shipped register passes lint (table stages, spawn rules, the waiver ratchet)', () => {
  const c = lintCheck(ROOT);
  assert.equal(c.name, 'enemy-register');
  assert.deepEqual(c.issues.filter((i) => !i.startsWith('tighten:') && !/waiver no longer needed/.test(i)), []);
  assert.ok(c.ok);
});

test('one list of kinds: every enemies.json kind has a register row and the gauntlet spawns from the register', () => {
  const inp = loadTables(ROOT);
  assert.deepEqual(inp.register.kinds.map((k) => k.id).sort(), inp.enemies.map((r) => r.id).sort());
  const r = evaluate(inp, null, null);
  const gauntlet = r.sets.find((s) => s.id === 'gauntlet');
  assert.ok(gauntlet.kinds.includes('war_machine'), 'the gauntlet boss is a roster kind');
  assert.ok(!gauntlet.kinds.includes('sergeant_mulroney'), 'roster_exclude holds');
  assert.ok(r.sets.find((s) => s.id === 'prologue').kinds.includes('sergeant_mulroney'));
});

test('damage types: the GDScript contract parses (consts, ALL, MAP) and a table damage_type wins', () => {
  const src = 'const NONE: StringName = &""\nconst PIERCE: StringName = &"pierce"\nconst FIRE: StringName = &"fire"\n'
    + 'const ALL: Array[StringName] = [PIERCE, FIRE]\nconst MAP: Dictionary[StringName, StringName] = {\n\t&"pistol": PIERCE,\n\t&"assault-rifle": PIERCE,\n}\n';
  assert.deepEqual(parseTypesGd(src), { consts: { NONE: '', PIERCE: 'pierce', FIRE: 'fire' }, all: ['pierce', 'fire'], map: { pistol: 'pierce', 'assault-rifle': 'pierce' } });
  const docs = {
    combat: { weapons: { 'assault-rifle': { damage_type: 'pierce' }, pistol: { damage_type: 'slash' } } },
    melee_weapons: { weapons: { katana: { damage_type: 'slash' }, saw: {} } },
    rivet_melee: { claw: { damage_type: 'slash' }, shock: { damage_type: 'electric' } },
    weapons: { weapons: [{ damage_type: 'fire', id: 'pistol' }, { id: 'x' }] },
  };
  assert.deepEqual(tableTypes(docs), { 'assault-rifle': 'pierce', claw: 'slash', claw_shock: 'electric', katana: 'slash', pistol: 'fire' },
    'weapons.json wins for an id in two; rivet_melee shock is the claw shock');
  const gd = 'const FIRE: StringName = &"fire"\nconst ALIASES: Dictionary[StringName, StringName] = {&"burn": FIRE}\nconst SHOCK_ID: StringName = &"zap"\n';
  assert.deepEqual(parseAliases(gd, { FIRE: 'fire' }), { aliases: { burn: 'fire' }, shock: 'zap' });
  const live = loadTables(ROOT).types;
  assert.equal(live.typeOf('pistol'), 'pierce');
  assert.equal(live.typeOf('burn'), 'fire', 'a death route id resolves through route_types');
  assert.equal(live.typeOf('nobody'), '');
  assert.equal(live.all.length, 8);
});

test('sync records computed states but never turns a computed fail into a waiver', () => {
  const inp = inputs();
  delete inp.enemies[0].signature;
  inp.register.kinds[1].stages.behaviour = { reason: 'r', state: 'waived' };
  inp.register.kinds[1].stages.data = { state: 'fail' };
  const out = sync(inp.register, evaluate(inp, null, null));
  assert.deepEqual(out.kinds[0].stages.behaviour, { note: 'no movement signature (enemies.json `signature`)', state: 'fail' });
  assert.deepEqual(out.kinds[1].stages.behaviour, { state: 'pass' }, 'a stale waiver becomes pass');
  assert.deepEqual(out.kinds[1].stages.data, { state: 'pass' });
});

test('missingEvidence names repo paths not on disk and skips absolute paths', () => {
  const root = mkdtempSync(join(tmpdir(), 'gtai-enemy-'));
  mkdirSync(join(root, 'docs'));
  writeFileSync(join(root, 'docs', 'a.md'), 'x');
  const reg = register();
  reg.kinds[0].stages.facings = { evidence: 'docs/a.md:12', state: 'pass' };
  reg.kinds[0].stages.feet_scale = { evidence: 'docs/b.md', state: 'pass' };
  reg.kinds[1].stages.facings = { evidence: 'C:/Users/x/film.mp4', state: 'pass' };
  reg.kinds[1].stages.feet_scale = { evidence: 'docs/a.md', state: 'pass' };
  try {
    assert.deepEqual(missingEvidence(root, reg).filter((m) => !m.includes('x.md')), ['cop/feet_scale: evidence docs/b.md not found']);
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
});

test('the page shows the matrix and a waived row says why', () => {
  const inp = inputs();
  inp.register.kinds[0].stages.facings = { reason: 'n35 baseline: unassessed', state: 'waived' };
  const page = renderPage(inp.register, evaluate(inp, null, { waivers: ['cop/facings'] }));
  assert.match(page, /\| cop \| deployed \| pass \| pass \| pass \| waived \|/);
  assert.match(page, /\| facings \| waived \| n35 baseline: unassessed \|/);
  assert.match(page, /Waivers: 1\. Open issues: 0\./);
});
