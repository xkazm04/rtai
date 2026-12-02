import test from 'node:test';
import assert from 'node:assert/strict';
import { aggregate, list, markdown, parse, plan } from './police_run.mjs';

const run = (over = {}) => ({ schema: 'gtai.police-run/1', mode: 'foot', heat: 1, seed: 1, route_ok: true,
  hot_ticks: 1000, seen_ticks: 250, pcar_near_ticks: 0, cop_dist_p10: 4, cop_dist_p50: 20, rounds_fired: 10,
  rounds_through_rivet: 2, peds_killed_hot: 1, crews_out: 0, bail_outs: 0, roadblock_tick: -1, ticks_to_heat0: 1500,
  ...over });

test('lists and args', () => {
  assert.deepEqual(list('1-3,7'), [1, 2, 3, 7]);
  assert.throws(() => list('x'));
  const a = parse(['--out=x', '--mode=foot,car', '--heat=2-3', '--seeds=1-2', '--', '--cop-fire=stop']);
  assert.deepEqual(a.modes, ['foot', 'car']);
  assert.deepEqual(a.heats, [2, 3]);
  assert.deepEqual(a.extra, ['--cop-fire=stop']);
  assert.throws(() => parse(['--out=x', '--heat=4']));
  assert.throws(() => parse(['--mode=foot']));
  const jobs = [...plan(a)];
  assert.equal(jobs.length, 8);
  assert.ok(jobs[0].argv.includes('--cop-fire=stop'));
  assert.match(jobs[0].file, /foot-h2-s1\.json$/);
});

test('pools runs per mode and heat', () => {
  const rows = aggregate([run(), run({ seed: 2, rounds_through_rivet: 0, ticks_to_heat0: -1, cop_dist_p50: 30 }),
    run({ mode: 'car', heat: 2, pcar_near_ticks: 100, roadblock_tick: 400, bail_outs: 1, crews_out: 2 })]);
  assert.equal(rows.length, 2);
  const foot = rows.find((r) => r.mode === 'foot');
  assert.equal(foot.runs, 2);
  assert.equal(foot.seen_share, 0.25);
  assert.equal(foot.rounds_fired, 20);
  assert.equal(foot.through_share, 0.1);
  assert.equal(foot.heat0_runs, 1);
  assert.equal(foot.cop_dist_p50_med, 20);
  const car = rows.find((r) => r.mode === 'car');
  assert.equal(car.pcar_near_share, 0.1);
  assert.equal(car.roadblock_runs, 1);
  const md = markdown(rows);
  assert.match(md, /\| foot \| 1 \| 2 \| 25 \| 0 \|/);
  assert.match(md, /\| car \| 2 \| 1 \|/);
});
