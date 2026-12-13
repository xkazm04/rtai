import assert from 'node:assert/strict';
import test from 'node:test';
import { mergeScores, parseArgs, planCells, roster, sheetGroups } from './react_matrix.mjs';

const catalog = await roster();

test('wheel grants, claw, dropped rifle and eligible wave archetypes resolve', () => {
  assert.equal(catalog.weapons.length, 14);
  assert.equal(catalog.kinds.length, 10);
  assert.ok(catalog.weapons.includes('assault-rifle'));
  assert.ok(catalog.kinds.includes('war_machine'));
  assert.ok(!catalog.kinds.includes('appliance_warden'));
  assert.ok(!catalog.weapons.includes('shotgun'));
});

test('subsets and output defaults are repeatable at both zooms', () => {
  const def = parseArgs([], catalog);
  assert.equal(def.ppm, 64);
  assert.deepEqual(def.kinds, catalog.kinds);
  const small = parseArgs(['--ppm=32', '--label=play', '--weapons=pistol,claw', '--kinds=swat'], catalog);
  assert.equal(small.ppm, 32);
  assert.match(small.out, /03-matrix[/\\]play$/);
  assert.deepEqual(planCells(small.weapons, small.kinds),
    [{ weapon: 'pistol', kind: 'swat' }, { weapon: 'claw', kind: 'swat' }]);
});

test('--kinds may name any enemies.json kind; the default stays the gauntlet roster (n35 V4)', () => {
  const off = parseArgs(['--kinds=appliance_warden,sergeant_mulroney'], catalog);
  assert.deepEqual(off.kinds, ['appliance_warden', 'sergeant_mulroney']);
  assert.ok(!parseArgs([], catalog).kinds.includes('sergeant_mulroney'));
  assert.equal(catalog.groups.appliance_warden, 'human');
  assert.equal(catalog.groups.sergeant_mulroney, 'human');
  assert.equal(catalog.known.length, 16); // n39 foes: + pouncer, winch, lobber, snapper
  assert.throws(() => parseArgs(['--kinds=warden'], catalog));
  assert.throws(() => parseArgs(['--kinds=swat,swat'], catalog));
  assert.match(parseArgs(['--out=evidence/n35/coverage/matrix/m'], catalog).out, /evidence[/\\]n35/);
});

test('bad inputs fail before any engine runs', () => {
  for (const flag of ['--weapons=claw,claw', '--kinds=none', '--ppm=48', '--label=../x', '--out=project', '--fake=2']) {
    assert.throws(() => parseArgs([flag], catalog));
  }
});

test('full product contains each pair once and only once', () => {
  const cells = planCells(catalog.weapons, catalog.kinds);
  assert.equal(new Set(cells.map(r => r.weapon + '/' + r.kind)).size, 140);
  assert.equal(cells.length, 140);
});

test('score merging retains zero and other cells and fills blanks', () => {
  const plan = planCells(['claw', 'pistol'], ['swat']);
  const saved = { 'claw/swat': { reaction: 0, death: 3 }, 'other/foe': { hit: 2 } };
  const result = mergeScores(plan, saved);
  assert.deepEqual(result['claw/swat'], { hit: null, reaction: 0, death: 3 });
  assert.deepEqual(result['pistol/swat'], { hit: null, reaction: null, death: null });
  assert.deepEqual(result['other/foe'], saved['other/foe']);
  assert.throws(() => mergeScores(plan, { 'claw/swat': { hit: 4 } }));
});

test('native-size 64 sheets group by body, 32 fits on one page', () => {
  for (const ppm of [32, 64]) {
    const sheets = sheetGroups(catalog.kinds, catalog.groups, ppm);
    assert.equal(sheets.length, ppm === 32 ? 1 : 2);
    assert.deepEqual(sheets.flat().sort(), [...catalog.kinds].sort());
    for (const cols of sheets) assert.ok(152 + (7 * 3 * ppm + 8) * cols.length <= 8000);
  }
});

test('a wide melee pose splits a body group without resizing the frames', () => {
  const kinds = ['one', 'two', 'three', 'four'];
  const groups = Object.fromEntries(kinds.map(k => [k, 'machine']));
  const rows = kinds.map(kind => ({ kind, hit: {}, death: { tile_px: [450, 192] } }));
  assert.deepEqual(sheetGroups(kinds, groups, 64, rows), [['one', 'two'], ['three', 'four']]);
});

test('game flags pass through to the game and default to none', () => {
  assert.deepEqual(parseArgs([], catalog).gameFlags, []);
  assert.deepEqual(parseArgs(['--game-flags=--machine-jolt'], catalog).gameFlags, ['--machine-jolt']);
});
