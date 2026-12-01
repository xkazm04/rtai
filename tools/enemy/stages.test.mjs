import assert from 'node:assert/strict';
import test from 'node:test';
import { inputs, register } from './fixture.mjs';
import { compute, judgesNaming, routeTypes, sheetRoles, TELL_MIN_PX } from './stages.mjs';
import { hostileCueWeapons } from './sources.mjs';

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

test('sheets: a mobile kind needs walk and run; a fixed one only attack, hit (p70) and fall', () => {
  assert.deepEqual(sheetRoles('x', true).map((r) => r[0]), ['walk', 'run', 'attack', 'hit', 'fall']);
  assert.deepEqual(sheetRoles('x', false).map((r) => r[0]), ['attack', 'hit', 'fall']);
  assert.equal(run('sheets', 'cop').state, 'pass');
  assert.equal(run('sheets', 'bot').state, 'pass');
  const inp = inputs();
  inp.art.p55.delete('cop_run.png');
  inp.art.p70.delete('cop_attack.png');
  assert.equal(run('sheets', 'cop', inp).detail, 'missing run p55, attack p70');
  const other = inputs();
  other.art.p55.delete('bot_fall.png');
  other.art.p55.add('cop_fall.png');
  assert.equal(run('sheets', 'bot', other).detail, 'missing fall p55', "another kind's fall sheet does not count");
  assert.equal(compute('sheets', 'cop', { id: 'cop' }, inputs()).detail, 'no `art` sheet prefix in the register row');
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

test('hand stages are never computed', () => {
  assert.equal(run('facings', 'cop', inputs(), ev()), null);
  assert.equal(run('feet_scale', 'cop', inputs(), ev()), null);
});
