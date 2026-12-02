import { test } from 'node:test';
import assert from 'node:assert/strict';
import { census, constTable, kindOf, matchKind, ownsFile, scriptRefs, tableRefs } from './kind_sheets_lib.mjs';

const V = 'features/characters/art/view';
const PNGS = [
  `${V}/p70/contractor_attack.png`, `${V}/p55/contractor_attack.png`, `${V}/p70/contractor_card.png`,
  `${V}/plan/dead_contractor.png`, `${V}/p70/contractor_old.png`, `${V}/p70/cop_patrol_hit.png`,
  `${V}/p70/cop_patrol_flail_burn_hit.png`, `${V}/p55/cop_riot_rifle_burst.png`,
  `${V}/p70/rivet_walk_eq_plasma_sword.png`, `${V}/p70/rivet_eq_plasma_sword.png`,
];
const SCRIPTS = {
  'features/characters/quest.gd': 'class_name QuestCards\nconst P70: String = "res://' + V + '/p70/"\n'
    + 'const CARD: String = P70 + "contractor_card.png"\n',
  'features/characters/walk.gd': 'class_name RivetWalk\nconst ARMED: String = "rivet_walk_eq_"\n',
  'features/characters/warm.gd': 'const F: Array = [\n\tRivetWalk.ARMED + "%s.png",\n\t"rivet_eq_%s.png",\n]\n',
  'features/characters/dead.gd': 'const DIR: String = "res://' + V + '/plan/dead_"\n'
    + 'func p(c: String) -> String:\n\treturn DIR + c + ".png"\n',
  'features/characters/hit.gd': 'func f(p: String) -> String:\n\treturn p.replace("_burn_hit.png", "_flail_burn_hit.png")\n',
};
const TABLE = { archetypes: { contractor: { p70: { attack: 'contractor_attack.png' },
  p55: { attack: 'contractor_attack.png' } } },
  kills: [{ id: 'rifle_burst', variants: { riot_cop: { grids: { p55: { '*': 'cop_riot_rifle_burst.png' } } } } }],
  hits: { patrol: 'cop_patrol_hit.png' } };

function refs() {
  const consts = constTable(SCRIPTS);
  return [...Object.entries(SCRIPTS).flatMap(([f, t]) => scriptRefs(f, t, consts)),
    ...tableRefs('data/tables/cast.json', TABLE)];
}

test('kind aliases resolve and unknown kinds do not', () => {
  assert.equal(kindOf('riot'), 'riot_cop');
  assert.equal(kindOf('contractor'), 'contractor');
  assert.equal(kindOf('ped'), null);
});

test('a kind owns its stem, its plan corpse, and nothing that only shares a prefix', () => {
  assert.ok(ownsFile('contractor', `${V}/plan/dead_contractor.png`));
  assert.ok(ownsFile('patrol_cop', `${V}/p70/cop_patrol_hit.png`));
  assert.ok(!ownsFile('patrol_cop', `${V}/p70/cop_riot_hit.png`));
  assert.ok(!ownsFile('swat', `${V}/p70/swatter_hit.png`));
});

test('constants resolve into references, including a middle expression as %s', () => {
  const texts = refs().map((r) => r.text);
  assert.ok(texts.includes(`res://${V}/p70/contractor_card.png`));
  assert.ok(texts.includes('rivet_walk_eq_%s.png'));
  assert.ok(texts.includes(`res://${V}/plan/dead_%s.png`));
  assert.ok(texts.includes('%s_flail_burn_hit.png'));
});

test('match kinds: exact by name or path, templates need a real stem', () => {
  assert.equal(matchKind('contractor_attack.png', `${V}/p70/contractor_attack.png`), 'exact');
  assert.equal(matchKind(`res://${V}/p55/x.png`, `${V}/p70/x.png`), null);
  assert.equal(matchKind('rivet_eq_%s.png', `${V}/p70/rivet_eq_plasma_sword.png`), 'template');
  assert.equal(matchKind('%s.png', `${V}/p70/rivet_eq_plasma_sword.png`), null);
});

test('contractor census: pitch keys stay with their pitch, dead art is unreached', () => {
  const rows = census('contractor', PNGS, refs());
  const by = Object.fromEntries(rows.map((r) => [r.file.split('/').slice(-2).join('/'), r]));
  assert.equal(rows.length, 5);
  assert.deepEqual(by['p70/contractor_attack.png'].by.map((b) => b.src),
    ['data/tables/cast.json:archetypes.contractor.p70.attack']);
  assert.equal(by['p70/contractor_attack.png'].by[0].role, 'cast:archetypes.contractor.attack');
  assert.ok(by['p70/contractor_card.png'].reached);
  assert.equal(by['plan/dead_contractor.png'].by[0].how, 'template');
  assert.equal(by['p70/contractor_old.png'].reached, false);
});

test('riot p55 rifle burst and the flail frame are reached; --pitch filters', () => {
  assert.ok(census('riot_cop', PNGS, refs(), '55')[0].reached);
  assert.equal(census('riot_cop', PNGS, refs(), '70').length, 0);
  const flail = census('patrol_cop', PNGS, refs()).find((r) => r.file.includes('flail'));
  assert.equal(flail.by[0].how, 'template');
});

test('rivet plasma sheets are reached through the resolved constant', () => {
  const rows = census('rivet', PNGS, refs());
  assert.equal(rows.length, 2);
  assert.ok(rows.every((r) => r.reached));
  assert.equal(rows.find((r) => r.file.includes('walk_eq')).by[0].src, 'features/characters/warm.gd:2');
});
