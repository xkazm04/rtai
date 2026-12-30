import { test } from 'node:test';
import assert from 'node:assert/strict';
import { choose, chance, frame, launch, lettered, main, parseArgv, score, WANT } from './tells.mjs';

const CASES = { switches: ['--a=on'], foe: { flags: ['--bot=average'], scene: 'res://f.tscn', crowd: 3 }, boss: { flags: ['--rigs'], scene: 'res://b.tscn' }, bosses: ['king'] };
const still = (part, tick, blow, came = true) => ({ file: `${part}_${tick}.jpg`, part, tick, blow, came, who: 1, foes: [] });
const full = () => {
  const stills = [];
  for (let b = 1; b <= 10; b++) for (const [i, p] of ['early', 'mid', 'late'].entries()) stills.push(still(p, b * 200 + i * 10, b));
  for (let i = 0; i < 8; i++) stills.push(still('recovery', 5000 + i * 100, 1), still('walk', 9000 + i * 100, 1));
  return { stills, tell_starts: [5105] };
};

test('arguments', () => {
  const p = parseArgv(['shoot', 'riot_cop', 'king:2', '--seed=3']);
  assert.deepEqual([p.verb, p.kinds, p.o.seed], ['shoot', ['riot_cop', 'king:2'], 3]);
  assert.match(parseArgv(['shoot', '--sed=3']).error, /--sed=3/);
  const w = parseArgv(['shoot', 'king:1', '--with=--b=on,--c=off']).o;
  assert.deepEqual(launch('king:1', CASES, w, 'C:/x').flags.slice(-3), ['--a=on', '--b=on', '--c=off']);
  assert.equal(parseArgv(['sheet', 'x', '--marks=off']).o.marks, 'off');
  assert.ok(parseArgv(['sheet', 'x', '--marks=no']).error);
  const { o } = parseArgv(['shoot', 'x', '--with=cop-low-n45=on']);
  assert.ok(launch('x', CASES, o, 'C:/x').flags.includes('--cop-low-n45=on'));
});

test('a foe comes as a crowd of his kind, a boss in his phase', () => {
  const o = { seed: 4, seconds: 60, blows: 12 };
  assert.ok(launch('riot_cop', CASES, o, 'C:/x').flags.includes('--beat-crowd=riot_cop+riot_cop+riot_cop'));
  const b = launch('king:2', CASES, o, 'C:/x');
  assert.ok(b.flags.includes('--boss=king') && b.flags.includes('--phase=2') && b.flags.includes('--a=on'));
  assert.deepEqual([b.env.GTAI_TELLS_KIND, b.env.GTAI_TELLS_PHASE], ['king', '2']);
});

test('twenty stills: half wind-ups from different blows, and the same seed gives the same ones', () => {
  const { picked, short } = choose(full(), 1);
  assert.deepEqual(short, []);
  assert.equal(picked.length, 20);
  const tells = picked.filter((s) => ['early', 'mid', 'late'].includes(s.part));
  assert.equal(tells.length, WANT.tell);
  assert.equal(new Set(tells.map((s) => s.blow)).size, 10);
  assert.deepEqual(choose(full(), 1).picked, picked);
  assert.notDeepEqual(choose(full(), 2).picked, picked);
});

test('a blow that never came is no wind-up, and "nobody" is dropped when somebody begins at once', () => {
  const doc = full();
  for (const s of doc.stills) if (s.blow > 5) s.came = false;
  assert.match(choose(doc, 1).short.join(), /5 of 8 blows/);
  for (let seed = 1; seed < 30; seed++) assert.ok(!choose(full(), seed).picked.some((s) => s.tick === 5100));
});

test('letters go from left to right, and only those who wind up are right', () => {
  const s = { part: 'mid', who: 7, rivet: [600, 400], foes: [{ id: 7, x: 700, y: 400, tells: 12 }, { id: 3, x: 200, y: 400, tells: 0 }, { id: 9, x: 2000, y: 400, tells: 5 }] };
  const { foes, right } = lettered(s, { x: 0, y: 0, w: 960, h: 600 });
  assert.deepEqual([foes.map((f) => f.id), right], [[3, 7], ['B']]);
  assert.deepEqual(frame(s, [1280, 800]), { x: 170, y: 100, w: 960, h: 600 });
});

test('the score, and what a guess is worth', () => {
  const truth = { kind: 'x', rows: [{ n: 1, right: ['B'], foes: [1, 2], total: 30 }, { n: 2, right: [], foes: [1, 2] }, { n: 3, right: ['A'], foes: [1], total: 30 }] };
  const s = score(truth, [{ n: 1, says: 'b', sure: 60 }, { n: 2, says: 'A', sure: 90 }]);
  assert.deepEqual([s.right, s.of, s.seen, s.tells, s.calm, s.quiets], [1, 3, 1, 2, 0, 1]);
  assert.equal(chance(truth.rows), 0.25 + 0.5 + 0.5);
});

test('no verb, no kind: usage', async () => {
  const said = [];
  assert.equal(await main([], { out: (x) => said.push(x) }), 2);
  assert.equal(await main(['shoot'], { out: (x) => said.push(x) }), 2);
  assert.match(said[0], /usage/);
});
