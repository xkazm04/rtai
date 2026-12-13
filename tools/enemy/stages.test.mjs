import assert from 'node:assert/strict';
import test from 'node:test';
import { copyFileSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { inputs, register } from './fixture.mjs';
import { compute, judgesNaming, robotDeathTypes, routeTypes, TELL_MIN_PX } from './stages.mjs';
import { ROOT } from '../lib/repo.mjs';
import { hostileCueWeapons, loadTables, ownCueWeapons } from './sources.mjs';

const reg = (id) => register().kinds.find((k) => k.id === id);
const run = (stage, kind, inp = inputs(), ev = null) => compute(stage, kind, reg(kind), inp, ev);

test('data: a full row passes; a weapon missing from the weapons table fails and says which', () => {
  assert.equal(run('data', 'cop').state, 'pass');
  assert.equal(run('data', 'cop').detail, 'human, tier 1, hp 1, pistol');
  const inp = inputs({ enemyWeapons: { claw: {} } });
  assert.deepEqual([run('data', 'cop', inp).state, run('data', 'cop', inp).detail], ['fail', 'missing weapon row pistol']);
  assert.equal(run('data', 'ghost').detail, 'no enemies.json row');
});

test('behaviour: the row needs a movement signature', () => {
  assert.equal(run('behaviour', 'cop').detail, 'signature peek');
  const inp = inputs();
  delete inp.enemies[0].signature;
  assert.equal(run('behaviour', 'cop', inp).state, 'fail');
});

test('behaviour: a signature that is off by default does not count', () => {
  const inp = inputs();
  const real = inp.table;
  inp.table = (name) => (name === 'enemies' ? { squad: { signature: 'bot' } } : real(name));
  assert.equal(run('behaviour', 'cop', inp).detail, 'signature peek is off by default (not in squad.signature)');
  inp.table = (name) => (name === 'enemies' ? { squad: { signature: 'bot+cop' } } : real(name));
  assert.equal(run('behaviour', 'cop', inp).state, 'pass');
});

const liveSheets = (kind, inp) => compute('sheets', kind, {}, inp);
const state = (kind, inp) => {
  const { state, detail } = liveSheets(kind, inp);
  return [state, detail];
};

test('sheets: exact roles on the twelve equipped views', () => {
  const inp = loadTables(ROOT);
  const expected = {
    patrol_cop: 'walk, run, hit, fall', riot_cop: 'walk, hit, fall', swat: 'walk, run, hit, fall',
    contractor: 'walk, run, attack, hit, fall', robot_gunner: 'walk, run, attack, hit, fall',
    robot_thug: 'walk, attack, hit, fall', shield_robot: 'walk, attack, hit, fall',
    appliance_warden: 'walk, attack, hit, fall', sergeant_mulroney: 'walk, attack, hit, fall',
    rocket_trooper: 'walk, attack, hit, fall', war_machine: 'walk, attack, stomp, hit, fall',
    sentry_turret: 'attack, hit, fall',
  };
  // n39 foes: the in_pipeline kinds draw from their own card (NewFoeCard), not an equipped view yet.
  const pipeline = ['pouncer', 'winch', 'lobber', 'snapper'];
  for (const id of pipeline) assert.equal(state(id, inp)[0], 'fail');
  assert.deepEqual(Object.fromEntries(inp.enemies.filter(({ id }) => !pipeline.includes(id)).map(({ id }) => [id, state(id, inp)])),
    Object.fromEntries(Object.entries(expected).map(([id, roles]) => [id, ['pass', roles]])));
});

test('sheets: unused files cannot cover a selected grid at the wrong pitch', () => {
  const inp = loadTables(ROOT);
  const cases = [
    ['contractor', 'p55', 'contractor_planted8_run.png', 'contractor_other_run.png', 'run'],
    ['contractor', 'p55', 'contractor_planted8_armed_walk.png', 'contractor_armed_walk.png', 'walk'],
    ['robot_gunner', 'p70', 'robot_gunner_planted8_run.png', 'robot_gunner_run.png', 'run'],
    ['patrol_cop', 'p70', 'cop_patrol_planted8_armed_run.png', 'cop_patrol_run.png', 'run'],
    ['swat', 'p55', 'swat_armed_walk.png', 'swat_planted8_armed_walk.png', 'walk'],
    ['riot_cop', 'p70', 'cop_riot_armed_walk.png', 'cop_riot_planted8_armed_walk.png', 'walk'],
    ['swat', 'p55', 'swat_planted8_run.png', 'swat_run.png', 'run'],
    ['sentry_turret', 'p55', 'sentry_turret_attack.png', 'sentry_turret_old_attack.png', 'attack'],
    ['contractor', 'p55', 'contractor_cast_hit.png', 'contractor_hit.png', 'hit'],
    ['contractor', 'p70', 'contractor_cast_fall.png', 'contractor_fall.png', 'fall'],
    ['riot_cop', 'p70', 'cop_riot_between_fall.png', 'cop_riot_long_fall.png', 'fall'],
    ['patrol_cop', 'p55', 'cop_patrol_long_fall.png', 'cop_patrol_fall.png', 'fall'],
    ['shield_robot', 'p70', 'shield_robot_armed_walk.png', 'shield_robot_planted8_armed_walk.png', 'walk'],
    ['war_machine', 'p55', 'war_machine_stomp.png', 'war_machine_attack.png', 'stomp'],
  ];
  for (const [kind, pitch, selected, decoy, role] of cases) {
    inp.art[pitch].delete(selected);
    inp.art[pitch].add(decoy);
    assert.deepEqual(state(kind, inp), ['fail', `missing ${role} ${pitch} (${pitch}/${selected})`]);
    inp.art[pitch].add(selected);
  }
  inp.art.p70.delete('swat_hit.png');
  assert.deepEqual(state('swat', inp), ['fail', 'missing hit p70 (p70/swat_hit.png), hit p55 (p70/swat_hit.png)']);
});

test('sheets: the configured pitch and its walk substitution govern the equipped card', () => {
  const inp = loadTables(ROOT);
  const table = inp.table;
  const cards = table('cast_cards');
  inp.table = (name) => name === 'cast_cards' ? cards : table(name);
  const c = cards.archetypes.contractor;
  c.p55.attack = 'borrowed_grid.png';
  assert.deepEqual(state('contractor', inp), ['fail', 'missing attack p55 (p55/borrowed_grid.png)']);
  inp.art.p55.add(c.p55.attack);
  assert.equal(liveSheets('contractor', inp).state, 'pass');
  c.p55.armed_walk = 'contractor_planted8_armed_walk.png';
  assert.deepEqual(state('contractor', inp), ['fail', 'missing run p55 (unselected)']);
  c.enabled = false;
  assert.deepEqual(state('contractor', inp), ['fail', 'no equipped sheet view']);
  delete cards.archetypes.contractor;
  assert.deepEqual(state('contractor', inp), ['fail', 'no equipped sheet view']);
});

test('sheets: deployed controller, weapon and squad gait decide travel even before a run is wired', () => {
  const inp = loadTables(ROOT);
  const table = inp.table;
  const rules = structuredClone(table('gauntlet'));
  const squad = structuredClone(table('enemies'));
  inp.table = (name) => ({ gauntlet: rules, enemies: squad }[name] ?? table(name));
  rules.roster_exclude = rules.roster_exclude.filter((id) => id !== 'sergeant_mulroney');
  assert.deepEqual(state('sergeant_mulroney', inp), ['fail', 'missing run p70 (unselected), run p55 (unselected)']);
  squad.squad.gait = 'legacy';
  assert.deepEqual(state('contractor', inp), ['pass', 'walk, attack, hit, fall']);
  assert.deepEqual(state('swat', inp), ['pass', 'walk, run, hit, fall']);
  squad.squad.gait = 'split';
  inp.enemyWeapons.rifle.melee = true;
  assert.deepEqual(state('contractor', inp), ['pass', 'walk, attack, hit, fall']);
});

test('sheets: a native rig walk override or a switched anchor changes the required resource', () => {
  const inp = loadTables(ROOT);
  const local = join(ROOT, 'build');
  mkdirSync(local, { recursive: true });
  const scratch = mkdtempSync(join(local, 'enemy-view-'));
  const scripts = 'project/features/characters';
  try {
    mkdirSync(join(scratch, scripts), { recursive: true });
    const files = ['street_cop_walk', 'cast_card_kinds', 'street_mulroney_anchors', 'street_walker_fall', 'street_walker_hit',
      'street_fall_between', ...['contractor', 'gunner', 'thug', 'warden', 'lancer', 'war', 'door', 'riot', 'swat'].map((id) => `cast_${id}_anchors`)];
    for (const file of files) copyFileSync(join(ROOT, scripts, file + '.gd'), join(scratch, scripts, file + '.gd'));
    const path = join(scratch, scripts, 'street_cop_walk.gd');
    const original = readFileSync(path, 'utf8');
    writeFileSync(path, original.replace('"p55": ARMED_ROWS', '"p55": {"cop/head_swat": "swat_other_walk.png"}'));
    const changed = { ...inp, root: scratch };
    assert.deepEqual(state('swat', changed), ['fail', 'missing walk p55 (p55/swat_other_walk.png), run p55 (unselected)']);
    writeFileSync(path, original);
    const anchor = join(scratch, scripts, 'cast_door_anchors.gd');
    writeFileSync(anchor, readFileSync(anchor, 'utf8').replace('const WALK: String = FOUR', 'const WALK: String = EIGHT'));
    inp.art.p55.delete('shield_robot_planted8_armed_walk.png');
    assert.deepEqual(state('shield_robot', { ...inp, root: scratch }), ['fail', 'missing walk p55 (p55/shield_robot_planted8_armed_walk.png)']);
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
});

test('fatality: only a kill that names the kind in its variants counts', () => {
  assert.equal(run('fatality', 'cop').detail, 'pistol_snap');
  assert.equal(run('fatality', 'bot').detail, 'electric_shutdown');
  const inp = inputs({ kills: [{ id: 'burn_char', style: 'burn', weapon: 'burn' }] });
  assert.equal(run('fatality', 'cop', inp).state, 'fail');
});

test('audio: hostile cues parse from StageAudio.shot_cue and gate the kind weapon', () => {
  const src = 'if not s.from_rivet and s.weapon == &"pistol":\n\tif s.from_rivet and s.weapon == &"gloria":\n\tif not s.from_rivet and s.weapon == &"cannon":';
  assert.deepEqual([...hostileCueWeapons(src)], ['pistol', 'cannon']);
  assert.equal(run('audio', 'cop').state, 'pass');
  assert.equal(run('audio', 'bot', inputs({ audioWeapons: new Set(['pistol']) })).detail, 'claw: no attack sound of its own (StageAudio.shot_cue)');
});

test('audio: an n39 kind passes on a strike cue of its own in NewFoeSound.WEAPON_CUES', () => {
  const src = 'const WEAPON_CUES: Dictionary[StringName, StringName] = {\n\t&"pounce": LEAP,\n\t&"hook": THROW,\n}\nvar x = {&"other": 1}';
  assert.deepEqual([...ownCueWeapons(src)], ['pounce', 'hook']);
  const inp = inputs({ audioWeapons: new Set(['pistol']), ownCueWeapons: new Set(['claw']) });
  assert.equal(run('audio', 'bot', inp).state, 'pass');
  assert.match(run('audio', 'bot', inp).detail, /claw has its own strike cue \(NewFoeSound\)/);
  const shipped = loadTables(ROOT).ownCueWeapons;
  for (const w of ['pounce', 'hook', 'lob', 'snap']) assert.ok(shipped.has(w), `${w} is in the shipped map`);
});

const matrix = {
  'pistol/cop': { death: 3, hit: 2, reaction: 1 },
  'katana/cop': { death: 1, hit: 3, reaction: 2 },
  'pistol/bot': { death: 1, hit: 2, reaction: 2 },
  'katana/bot': { death: null, hit: 2, reaction: 2 },
};
const ev = (over = {}) => ({ matrix, matrixPath: 'm.json', ...over });

test('hit_react counts cells under 2 by hit and by reaction; react_matrix needs every weapon scored', () => {
  assert.equal(run('hit_react', 'cop', inputs(), ev()).detail, 'under 2 of 2: hit 0, reaction 1');
  assert.equal(run('hit_react', 'bot', inputs(), ev()).state, 'pass');
  assert.equal(run('hit_react', 'nobody', inputs(), ev()).detail, 'not in the react matrix');
  assert.equal(run('hit_react', 'cop'), null, 'no evidence loaded: not judged');
  assert.equal(run('hit_react', 'bot', inputs(), ev()).detail, '2 weapons: hit and reaction >= 2');
  assert.deepEqual(run('react_matrix', 'cop', inputs(), ev()), { state: 'pass', detail: '2 of 2 weapons scored', evidence: 'm.json' });
  assert.deepEqual(run('react_matrix', 'bot', inputs(), ev()), { state: 'fail', detail: '1 of 2 weapons scored', evidence: 'm.json' });
});

test('routeTypes: a human takes every row but the shutdowns, a robot only rows naming it, plus death_routes', () => {
  const inp = inputs();
  assert.deepEqual([...routeTypes('cop', reg('cop'), inp)].sort(), ['fire', 'pierce']);
  assert.deepEqual([...routeTypes('bot', reg('bot'), inp)], ['electric']);
  assert.deepEqual([...routeTypes('bot', { ...reg('bot'), death_routes: { slash: 'e.md' } }, inp)].sort(), ['electric', 'slash']);
});

test('deaths_by_type: each measured type needs a route and a death that reads; a dealt type no matrix weapon measures fails', () => {
  const cop = run('deaths_by_type', 'cop', inputs(), ev());
  assert.equal(cop.detail, '1 of 4 types; missing slash (no route), electric (no matrix weapon), fire (no matrix weapon)');
  const one = { 'pistol/cop': { death: 3, hit: 2, reaction: 2 } };
  const inp = inputs({ types: { ...inputs().types, dealt: new Set(['pierce']) } });
  assert.deepEqual(run('deaths_by_type', 'cop', inp, ev({ matrix: one })), { state: 'pass', detail: '1 types: pierce', evidence: 'm.json' });
  const low = { 'pistol/cop': { death: 1, hit: 2, reaction: 2 } };
  assert.equal(run('deaths_by_type', 'cop', inp, ev({ matrix: low })).detail, '0 of 1 types; missing pierce (death reads 1)');
});

test('deaths_by_type: a robot takes every type death robot_deaths.json declares as its route (n36 routes R1)', () => {
  const deaths = { pierce: { death: 'robot_riddled', draw: 'fall' }, slash: { death: 'robot_cut', draw: 'cut' }, acid: { death: 'x', draw: 'fall' } };
  const matrix = { 'pistol/bot': { death: 3, hit: 2, reaction: 2 }, 'katana/bot': { death: 2, hit: 2, reaction: 2 } };
  const dealt = new Set(['pierce', 'slash']);
  const without = inputs({ types: { ...inputs().types, dealt } });
  const routed = inputs({ types: { ...inputs().types, dealt }, tables: { robot_deaths: { deaths } } });
  assert.deepEqual([...routeTypes('bot', reg('bot'), routed)].sort(), ['electric', 'pierce', 'slash'], 'an unknown type is no route');
  assert.deepEqual([...routeTypes('cop', reg('cop'), routed)].sort(), ['fire', 'pierce'], 'a human never takes the robot table');
  assert.deepEqual(run('deaths_by_type', 'bot', routed, ev({ matrix })), { state: 'pass', detail: '2 types: pierce, slash', evidence: 'm.json' });
  assert.equal(run('deaths_by_type', 'bot', without, ev({ matrix })).detail, '0 of 2 types; missing pierce (no route), slash (no route)');
  const low = { ...matrix, 'katana/bot': { death: 1, hit: 2, reaction: 2 } };
  assert.equal(run('deaths_by_type', 'bot', routed, ev({ matrix: low })).detail, '1 of 2 types; missing slash (death reads 1)', 'a route still needs a death that reads');
  const blank = inputs({ types: { ...inputs().types, dealt }, tables: { robot_deaths: { deaths: { pierce: {} } } } });
  assert.deepEqual([...routeTypes('bot', reg('bot'), blank)], ['electric'], 'a row without a death is no route');
});

test('deaths_by_type: the shipped robot_deaths.json routes seven types, electric left to the shutdowns', () => {
  const inp = loadTables(ROOT);
  const routes = [...routeTypes('robot_thug', inp.register.kinds.find((k) => k.id === 'robot_thug'), inp)].sort();
  assert.deepEqual(routes, ['blast', 'blunt', 'electric', 'fire', 'pierce', 'plasma', 'rend', 'slash']);
  const war = [...routeTypes('war_machine', { stages: {} }, inp)];
  for (const t of ['pierce', 'slash', 'rend', 'blunt', 'plasma', 'fire', 'blast']) assert.ok(war.includes(t), t);
});

test('deaths_by_type: a boss takes its own robot_deaths.json rows as routes (n36 routes2 W2)', () => {
  const deaths = { pierce: { death: 'robot_riddled', draw: 'fall' } };
  const bosses = { bot: { deaths: { electric: { death: 'robot_overloaded', draw: 'overload' } } } };
  const inp = inputs({ tables: { robot_deaths: { deaths, bosses } } });
  assert.deepEqual(robotDeathTypes(inp, 'bot').sort(), ['electric', 'pierce']);
  assert.deepEqual(robotDeathTypes(inp, 'other'), ['pierce'], 'another kind does not take the boss row');
  assert.deepEqual(robotDeathTypes(inp), ['pierce']);
  const shipped = loadTables(ROOT);
  assert.ok(robotDeathTypes(shipped, 'war_machine').includes('electric'), 'the war machine overload');
  assert.ok(!robotDeathTypes(shipped, 'robot_thug').includes('electric'), 'small robots: the shutdowns');
});

test('judges: silhouette answers are {img: kind}, dot answers [{clip, kind}]; 2 of 3 pass', () => {
  const sil = { dir: 's', judges: [{ answers: { s1: 'cop' } }, { answers: { s1: 'cop' } }, { answers: { s1: 'bot' } }], key: [{ img: 's1', kind: 'cop' }] };
  assert.equal(judgesNaming('cop', sil), 2);
  assert.equal(judgesNaming('bot', sil), null);
  const dots = { dir: 'd', judges: [{ answers: [{ clip: 'c1', kind: 'bot' }, { clip: 'c2', kind: 'cop' }] }], key: [{ clip: 'c1', kind: 'cop' }, { clip: 'c2', kind: 'cop' }] };
  assert.equal(judgesNaming('cop', dots), 1, 'one of its two clips is enough');
  assert.deepEqual(run('silhouette', 'cop', inputs(), { silhouette: sil }), { state: 'pass', detail: '2 of 3 judges named it', evidence: 's' });
  assert.equal(run('dots', 'cop', inputs(), { dots }).state, 'fail');
  assert.equal(run('dots', 'bot', inputs(), { dots }).detail, 'not in the dots pack');
});

test('judges: the bar is two thirds of however many judges, and needs at least three', () => {
  const pack = (named, of) => ({
    dir: 'p', key: [{ img: 'a', kind: 'cop' }],
    judges: Array.from({ length: of }, (_, i) => ({ answers: { a: i < named ? 'cop' : 'bot' } })),
  });
  assert.equal(run('silhouette', 'cop', inputs(), { silhouette: pack(2, 6) }).state, 'fail', '2 of 6 is a third');
  assert.equal(run('silhouette', 'cop', inputs(), { silhouette: pack(4, 6) }).state, 'pass');
  assert.equal(run('silhouette', 'cop', inputs(), { silhouette: pack(19, 30) }).state, 'fail', '19 of 30 is under two thirds');
  assert.equal(run('silhouette', 'cop', inputs(), { silhouette: pack(20, 30) }).state, 'pass');
  assert.equal(run('silhouette', 'cop', inputs(), { silhouette: pack(2, 2) }).state, 'fail', 'two judges are too few');
});

test('tells: the mid still must draw another cell and change at least TELL_MIN_PX', () => {
  const shot = (px, mid) => ({ archetype: 'bot', cells: { idle: 'a', mid }, diff: { idle_32_mid: { changed_px: px } } });
  const tells = (kinds) => ({ tells: { kinds }, tellsPath: 't.json' });
  assert.equal(run('tells', 'bot', inputs(), tells({ swing: shot(TELL_MIN_PX, 'b') })).state, 'pass');
  assert.equal(run('tells', 'bot', inputs(), tells({ swing: shot(TELL_MIN_PX - 1, 'b') })).state, 'fail');
  assert.equal(run('tells', 'bot', inputs(), tells({ swing: shot(900, 'b'), shell: shot(900, 'a') })).detail,
    'no drawn tell: shell (swing 900 px, shell 900 px)');
  assert.equal(run('tells', 'cop', inputs(), tells({ swing: shot(900, 'b') })).detail, 'not in tell_stills');
});

test('ttk_band: a robot needs best <= worst / 2.5 on front rows; a human needs rows; no file fails', () => {
  const rows = (a, b) => ({ ttk: { rows: [
    { face: 'front', kind: 'bot', median_s: a, n: 5, type: 'pierce', weapon: 'pistol' },
    { face: 'front', kind: 'bot', median_s: b, n: 5, type: 'rend', weapon: 'chainsaw' },
    { face: 'rear', kind: 'bot', median_s: 0.01, n: 5, type: 'slash', weapon: 'katana' },
    { face: 'front', kind: 'cop', median_s: 0.2, n: 5, type: 'pierce', weapon: 'pistol' },
  ] }, ttkPath: 'ttk.json' });
  assert.equal(run('ttk_band', 'bot', inputs(), rows(10, 4)).state, 'pass');
  assert.equal(run('ttk_band', 'bot', inputs(), rows(10, 4.01)).detail, 'best 4.01 s vs worst 10.00 s over 2 types (bar /2.5)');
  assert.equal(run('ttk_band', 'bot', inputs(), rows(10, 4.01)).state, 'fail');
  assert.equal(run('ttk_band', 'cop', inputs(), rows(1, 1)).detail, '1 types measured');
  assert.equal(run('ttk_band', 'cop', inputs(), { ttk: null, ttkPath: 'ttk.json' }).detail, 'no ttk.json');
});

test('ttk_band: a timed-out row (no median) is the worst result, never 0 s', () => {
  const rows = (a, b) => ({ ttk: { rows: [
    { face: 'front', kind: 'bot', median_s: a, n: 5, type: 'pierce', weapon: 'pistol' },
    { face: 'front', kind: 'bot', median_s: b, n: 5, type: 'rend', weapon: 'chainsaw' },
  ] }, ttkPath: 'ttk.json' });
  assert.equal(run('ttk_band', 'bot', inputs(), rows(null, 3.6)).detail, 'best 3.60 s vs worst timeout over 2 types (bar /2.5)');
  assert.equal(run('ttk_band', 'bot', inputs(), rows(null, 3.6)).state, 'pass');
  assert.equal(run('ttk_band', 'bot', inputs(), rows(null, null)).state, 'fail', 'nothing kills it');
});

test('hand stages are never computed', () => {
  assert.equal(run('facings', 'cop', inputs(), ev()), null);
  assert.equal(run('feet_scale', 'cop', inputs(), ev()), null);
});
