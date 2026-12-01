import assert from 'node:assert/strict';
import { test } from 'node:test';
import { benchDue, ledgerRows, parseArgs, verdict } from './nightly.mjs';

test('PF-15: the bench is due when the head touched native, city or crowd', () => {
  assert.equal(benchDue('auto', ['native/src/sim.cpp', 'docs/x.md']).due, true);
  assert.equal(benchDue('auto', ['project/features/crowd/a.gd']).due, true);
  assert.equal(benchDue('auto', ['project/features/combat/a.gd']).due, false);
  assert.equal(benchDue('auto', null).due, true, 'no earlier night');
  assert.equal(benchDue('off', ['native/x']).due, false);
  assert.equal(benchDue('on', []).due, true);
});

const SUM = (f50, f99, load) => ({ medians: { base: { p50: 5, p99: 7, worst: 12, over25: 0, cpu: 20, load } },
  floor: { p50: { halfWidth: f50 }, p99: { halfWidth: f99 } } });

test('protocol M2: a wide floor or a loaded machine makes the scene VOID and says why', () => {
  assert.equal(verdict(SUM(0.1, 0.5, 0.4)).state, 'ok');
  assert.match(verdict(SUM(0.4, 0.5, 0.4)).why, /p50 floor 0.400 > 0.25/);
  assert.match(verdict(SUM(0.1, 1.5, 0.4)).why, /p99 floor/);
  assert.match(verdict(SUM(0.1, 0.5, 3)).why, /others' cores median 3.0 > 2/);
  assert.equal(verdict({}).state, 'VOID', 'no data is never a verdict');
});

test('ledger rows name the head, the scene and the verdict', () => {
  const md = ledgerRows({ date: 'd', head: 'abc', machine: 'm', command: 'c', bench: { ran: false, why: 'w' },
    scenes: { city: { summary: SUM(0.1, 0.5, 0.4), verdict: { state: 'ok', why: 'fine' } } } });
  assert.match(md, /head `abc`/);
  assert.match(md, /\| city \| 5.00 \| 7.00 \|/);
  assert.match(md, /Bench: not run \(w\)/);
});

test('arguments', () => {
  assert.equal(parseArgs(['--bench=off', '--rounds=2']).rounds, 2);
  assert.throws(() => parseArgs(['--bench=maybe']), /unknown argument/);
});
