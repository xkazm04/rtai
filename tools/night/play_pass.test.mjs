// The play-pass (n40): the anomalies of a run on planted logs and watch files, the lane each goes to, the report,
// and the CLI end to end with an injected runner (no Godot).
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { ROOT } from '../lib/repo.mjs';
import { main } from './play_pass.mjs';
import { anomalies, laneOf, line, markBase, offCase, report, spansTop } from './play_pass_lib.mjs';

const CFG = JSON.parse(readFileSync(join(ROOT, 'tools/night/play_pass.json'), 'utf8'));
const LANES = { foeLanes: CFG.foe_lanes, modeLanes: CFG.mode_lanes };
// The night the smoke's arms name and the flag of the line before it, read, so that a new night breaks no test here.
const SMOKE = JSON.parse(readFileSync(join(ROOT, 'tools/night/smoke.json'), 'utf8'));
const ON = `--${SMOKE.night}=on`;
const OFF = `--${SMOKE.night}=off`;
const BEFORE = SMOKE.arms.off[0];
const ok = (more = {}) => ({ id: 'gauntlet', key: 'gauntlet@on', state: 'ok', seconds: 90, errors: [], errorAt: {}, hitches: { settled: 0, foreign: 0, count: 0, worst: null }, ...more });
const ep = (kind, more = {}) => ({ kind, tick: 600, ticks: 240, ...more });

test('laneOf: a foe kind or a case goes to the lane that owns it, first match wins', () => {
  assert.equal(laneOf(CFG.foe_lanes, 'boss:king'), 'duel');
  assert.equal(laneOf(CFG.foe_lanes, 'pouncer'), 'foes');
  assert.equal(laneOf(CFG.foe_lanes, 'patrol_cop'), 'squad');
  assert.equal(laneOf(CFG.foe_lanes, 'contractor'), 'squad');
  assert.equal(laneOf(CFG.mode_lanes, 'arena:kronk'), 'duel');
  assert.equal(laneOf(CFG.mode_lanes, 'souls-take'), 'souls');
  assert.equal(laneOf(CFG.mode_lanes, 'nothing'), null);
});

test('anomalies: watch episodes grouped by kind and foe, with the lane and the longest stretch', () => {
  const watch = { ticks: 5400, dropped: 0, episodes: [ep('idle_in_reach', { foe: 'pouncer', ticks: 300 }), ep('idle_in_reach', { foe: 'pouncer', tick: 2000, ticks: 200 }),
    ep('still_out_of_reach', { foe: 'patrol_cop', at_wall: true }), ep('quiet', { ticks: 720 }), ep('idle_in_reach', { foe: 'boss:kronk' })] };
  const a = anomalies(ok(), watch, LANES);
  assert.equal(a.length, 4);
  assert.deepEqual(a.map((x) => x.lane), ['foes', 'squad', 'squad', 'duel']);
  assert.match(a[0].text, /^a pouncer stood idle in reach of Rivet .*: 2 time\(s\), the longest 5 s, first at 10 s$/);
  assert.match(a[1].text, /\(1 at a wall\)/);
  assert.match(a[2].text, /^nothing happened \(.*\) with no foe alive \(between waves\?\): .*the longest 12 s/);
  assert.match(anomalies(ok(), { episodes: [ep('quiet', { foes: 2 })] }, LANES)[0].text, /with foes alive/);
});

test('anomalies: a failed run, error lines by blame (older lines are the base\'s), exit noise left out, spikes', () => {
  const r = ok({ state: 'SCRIPT ERROR', first: 'SCRIPT ERROR: Invalid call', at: 'res://features/foes/x.gd:9',
    errors: ['ERROR: a', 'ERROR: b', 'ERROR: 121 resources still in use at exit'], errorAt: { 'ERROR: a': 'res://core/y.gd:3', 'ERROR: b': null },
    hitches: { settled: 3, foreign: 0, count: 3, worst: { ms: 61.4, tick: 500, cause: 'script' } } });
  const owner = (at) => (at === 'res://features/foes/x.gd:9' ? { lane: 'foes' } : at === 'res://core/y.gd:3' ? { lane: 'gfx', older: true } : null);
  const a = anomalies(r, null, { ...LANES, owner });
  assert.deepEqual(a.map((x) => [x.kind, x.lane]), [['run', 'foes'], ['error', 'base'], ['error', 'squad']]);
  assert.match(a[1].text, /older than the night/);
  assert.equal(a[0].text, 'SCRIPT ERROR: Invalid call at res://features/foes/x.gd:9', 'the state is said once');
  assert.equal(a.length, 3, 'three frames of 61 ms are no stutter a lane is told about');
  const hitch = (settled, ms) => anomalies(ok({ hitches: { settled, foreign: 0, count: settled, worst: { ms, tick: 500, cause: 'script' } } }), null, LANES).filter((x) => x.kind === 'spike').length;
  assert.deepEqual([hitch(19, 99), hitch(20, 40), hitch(1, 100)], [0, 1, 1]);
  assert.match(anomalies(ok({ hitches: { settled: 25, foreign: 0, count: 25, worst: { ms: 61.4, tick: 500, cause: 'script' } } }), null, LANES)[0].text, /25 frame\(s\) over 25 ms after the warm-up, worst 61 ms \(script, tick 500\)/);
});

test('report: one line a lane, a table row a run, and the verdict line', () => {
  const rows = [{ ...ok(), watch: { ticks: 5400, episodes: [ep('quiet')] }, anomalies: anomalies(ok(), { episodes: [ep('quiet')] }, LANES) },
    { ...ok({ id: 'quest1', key: 'quest1@on' }), watch: null, anomalies: [] }];
  const text = report({ rows, head: { when: '03:30, 2026-12-14', tree: 'T', sha: 'abc', flags: '`--n40=on`', frames: 5400, seconds: 200 } });
  assert.match(text, /^# Play-pass 03:30/);
  assert.match(text, /- \*\*squad\*\*: gauntlet@on: nothing happened/);
  assert.match(text, /\| gauntlet@on \| ok \| 90 \| 90 \| 0 \| 0 \(0\) \| 1 \| - \| 0 \| 0 \|/);
  const longest = report({ rows: [{ ...ok(), watch: { ticks: 600, episodes: [], longest: { idle_in_reach: 84, still_out_of_reach: 150, quiet: 300 } }, anomalies: [] }], head: { when: 'w', tree: 'T', sha: 's', flags: 'f', frames: 60, seconds: 1 } });
  assert.match(longest, /\| 0 \| 0 \(0\) \| 0 \| 1\.4, 2\.5, 5 \| 0 \|/, 'how near the fight came to each episode');
  assert.match(text, /\| quest1@on \| ok \| 90 \| no watch \|/);
  assert.equal(line(rows), 'play-pass: DONE: 2 run(s), 0 failed; idle-in-reach 0, still-far 0, quiet 1, error lines 0, runs with spikes 0');
});

test('the CLI: plays each case windowed with a watch file, reads it, writes the report; --list launches nothing', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-playpass-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const calls = [];
  const runner = async (args, opts) => {
    calls.push({ args, opts });
    const w = args.find((a) => a.startsWith('--play-watch='));
    if (args.some((a) => a.includes('gauntlet.tscn'))) writeFileSync(w.slice(13), JSON.stringify({ schema: 'gtai.play-watch/1', ticks: 300, dropped: 0, episodes: [ep('idle_in_reach', { foe: 'lobber' })] }));
    return { status: 0, out: 'Godot Engine\n', timedOut: false, stopped: null, durationMs: 5000 };
  };
  const lines = [];
  const say = { out: (l) => lines.push(l), err: (l) => lines.push(l), runner, screen: () => ({ line: 'the screens: off for idle since x (stub)' }) };
  const code = await main(['--only=gauntlet,arena:king', '--frames=300', `--out=${join(dir, 'o')}`, `--report=${join(dir, 'pp.md')}`], say);
  assert.equal(code, 0);
  assert.equal(calls.length, 2);
  assert.ok(calls.every((c) => c.opts.headless === false && c.args.includes(ON) && c.args.some((a) => a.startsWith('--play-watch='))));
  assert.ok(calls[0].args.includes('--waves=5'), 'the soak\'s swaps: the gauntlet plays on');
  assert.match(lines.at(-1), /^play-pass: DONE: 2 run\(s\), 0 failed; idle-in-reach 1/);
  assert.match(readFileSync(join(dir, 'pp.md'), 'utf8'), /- \*\*foes\*\*: gauntlet@on: a lobber stood idle/);
  assert.match(readFileSync(join(dir, 'pp.md'), 'utf8'), /- the screens: off for idle since x \(stub\)\n- presentation: not throttled/);
  calls.length = 0;
  assert.equal(await main(['--only=gauntlet,arena:king', '--frames=300', '--recheck-off', `--out=${join(dir, 'o2')}`, `--report=${join(dir, 'pp2.md')}`], say), 0);
  assert.equal(calls.length, 3, 'only the case with an anomaly plays again');
  assert.ok(calls[2].args.includes(OFF) && calls[2].args.includes(BEFORE) && !calls[2].args.includes(ON));
  assert.ok(calls[2].args.some((a) => /gauntlet_on\.off\.watch\.json$/.test(a)), 'its own watch file');
  assert.match(readFileSync(join(dir, 'pp2.md'), 'utf8'), /a lobber stood idle .*\(also with the night off: not the night's\)/);
  writeFileSync(join(dir, 'cases.json'), JSON.stringify([{ id: 'roam-take', entry: 'res://dev/arena/arena.tscn', flags: ['--bot=pit'] }]));
  lines.length = 0;
  assert.equal(await main(['--list', `--cases=${join(dir, 'cases.json')}`], say), 0);
  assert.ok(lines.some((l) => /^roam-take@on\s+res:\/\/dev\/arena\/arena\.tscn -- --bot=pit /.test(l) && l.endsWith(` ${ON}`)), 'a lane\'s scene from --cases, the night on');
  assert.equal(await main(['--cases=nope.json'], say), 2);
  calls.length = 0;
  assert.equal(await main(['--list'], say), 0);
  assert.equal(calls.length, 0);
  assert.equal(await main(['--frames=x'], say), 2);
  assert.equal(await main(['--tree=a', '--rev=b'], say), 2);
});

test('offCase and markBase: the night off in place of on, and what the off run shows too is not the night\'s', () => {
  const smoke = { arms: { on: ['--n40=on'], off: ['--n39=on', '--n40=off'] } };
  const c = { id: 'gauntlet', key: 'gauntlet@on', arm: 'on', flags: ['--bot=average', '--n40=on', '--play-watch=x'] };
  assert.deepEqual(offCase(c, smoke), { id: 'gauntlet', key: 'gauntlet@off', arm: 'off', flags: ['--bot=average', '--play-watch=x', '--n39=on', '--n40=off'] });
  const watch = (foe) => ({ episodes: [ep('idle_in_reach', { foe })] });
  const r = ok({ errors: ['ERROR: a'], errorAt: {} });
  const row = { ...r, anomalies: anomalies(r, watch('pouncer'), LANES) };
  const off = { key: 'gauntlet@off', state: 'ok', anomalies: anomalies(ok({ errors: ['ERROR: b'] }), watch('pouncer'), LANES) };
  markBase(row, off);
  assert.deepEqual(row.anomalies.map((a) => [a.kind, a.alsoOff]), [['error', false], ['idle_in_reach', true]]);
  const other = { key: 'gauntlet@off', state: 'ok', anomalies: anomalies(ok(), watch('lobber'), LANES) };
  markBase(row, other);
  assert.equal(row.anomalies[1].alsoOff, false, 'another kind idle is not the same anomaly');
  const text = report({ rows: [{ ...row, watch: watch('pouncer') }], head: { when: 'w', tree: 'T', sha: 's', flags: 'f', frames: 60, seconds: 1 } });
  assert.doesNotMatch(text, /also with the night off/);
  markBase(row, off);
  assert.match(report({ rows: [{ ...row, watch: watch('pouncer') }], head: { when: 'w', tree: 'T', sha: 's', flags: 'f', frames: 60, seconds: 1 } }), /stood idle .* \(also with the night off: not the night's\)/);
});

test('spansTop and a traced stutter: the nodes behind the worst frames, and the lane of the costliest one', () => {
  const doc = { worst_frames: [
    { frame: 1478, sum_ms: 66, top: { 'arena_robot_rigs.gd': 55.1, 'world.gd': 4.3 } },
    { frame: 2498, sum_ms: 51, top: { 'arena_robot_rigs.gd': 42.6, 'world.gd': 2.1 } },
    { frame: 479, sum_ms: 54, top: { 'draw: fx_ground.gd': 39.9, 'world.gd': 4.5 } },
    { frame: 9, sum_ms: 30, top: { 'world.gd': 8 } }] };
  assert.deepEqual(spansTop(doc), [{ label: 'arena_robot_rigs.gd', file: 'arena_robot_rigs.gd', n: 2, ms: 55.1 }, { label: 'fx_ground.gd', file: 'fx_ground.gd', n: 1, ms: 39.9 }]);
  assert.deepEqual(spansTop({ worst_frames: [{ top: { 'draw: Node2D in gauntlet_floor.gd': 25.3 } }] }), [{ label: 'Node2D in gauntlet_floor.gd', file: 'gauntlet_floor.gd', n: 1, ms: 25.3 }]);
  assert.deepEqual(spansTop(null), []);
  const r = ok({ hitches: { settled: 40, foreign: 0, count: 40, worst: { ms: 66, tick: 1478, cause: 'script' } } });
  const [a] = anomalies(r, null, { ...LANES, spans: doc, nodeLane: (f) => (f === 'arena_robot_rigs.gd' ? 'foes' : null) });
  assert.equal(a.lane, 'foes');
  assert.match(a.text, /the worst frames' costliest node: arena_robot_rigs\.gd 55 ms \(x2\), fx_ground\.gd 40 ms$/);
  assert.equal(anomalies(r, null, { ...LANES, spans: doc })[0].lane, 'squad', 'no lane for the node: the case\'s');
});
