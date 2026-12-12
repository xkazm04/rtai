import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { feel, feelSummary, feelLines, gaps, writeFeel, FEEL_SCHEMA } from './feel.mjs';
import { parseArgs, BOTS, summarize, runRow } from './numbers.mjs';

const run = (feelBlock, ticks = 3600) => ({ brain: { ticks, feel: feelBlock } });
const f1 = { picks: { a: 3, b: 1 }, n_picks: 4, repeat_share: 0.5, entropy_bits: 0.8, react_n: 2, react_mean_ticks: 10, react_p50_ticks: 10, dead_hist: [1, 2, 0, 1] };
const f2 = { picks: { a: 1 }, n_picks: 1, repeat_share: 0, entropy_bits: 0, react_n: 2, react_mean_ticks: 20, react_p50_ticks: -1, dead_hist: [0, 0, 1, 1] };

test('feel aggregates variety, weighted latency and the dead-time histogram', () => {
  const x = feel([run(f1), run(f2), { brain: null }]);
  assert.equal(x.runs, 2);
  assert.equal(x.picks_per_min, 2.5);
  assert.equal(x.repeat_share, 0.25);
  assert.equal(x.react_mean_ticks, 15);
  assert.equal(x.react_p50_ticks, 10);
  assert.deepEqual(x.dead_hist, { 'lt_0.5s': 1, '0.5-1s': 2, '1-2s': 1, ge_2s: 2 });
  assert.equal(x.dead_ge_2s_share, 0.333);
  assert.deepEqual(x.picks, { a: 4, b: 1 });
  assert.equal(feel([{ brain: null }]), null);
});

test('the summary keeps headline numbers and the feel block, and is written as small JSON', () => {
  const summary = { duel: { n: 2, downed: 2, ttk_mean_s: 50, taken_mean: 30, deaths: 0, script_errors: 0, feel: feel([run(f1)]), brain: { idle_share_mean: 0.1 } } };
  const s = feelSummary({ boss: 'king', label: 'baseline', seeds: [1, 2], quit: 100, gameFlags: ['--x=1'], summary });
  assert.equal(s.schema, FEEL_SCHEMA);
  assert.equal(s.bots.duel.idle_share, 0.1);
  assert.equal(s.bots.duel.feel.runs, 1);
  const dir = mkdtempSync(join(tmpdir(), 'gtai-feel-'));
  const file = writeFeel(join(dir, 'sub', 'k.json'), s);
  try {
    assert.equal(JSON.parse(readFileSync(file, 'utf8')).boss, 'king');
    writeFeel(file, { ...s, bots: { kite: { n: 1 } } });  // another call, same boss and label: merged
    assert.deepEqual(Object.keys(JSON.parse(readFileSync(file, 'utf8')).bots).sort(), ['duel', 'kite']);
  } finally { rmSync(dir, { recursive: true }); }
  assert.match(feelLines(summary)[0], /^duel\s+feel: /);
});

test('numbers knows the human duel bot and the feel-out flags', () => {
  assert.deepEqual(BOTS.humanduel, ['--bot-human', '--bot-style=duel']);
  const o = parseArgs(['--boss=king', '--bots=humanduel', '--feel-out=evidence/bosses/x.json', '--label=baseline']);
  assert.equal(o.feelOut, 'evidence/bosses/x.json');
  assert.equal(o.label, 'baseline');
  const t = { deaths: 0, ticks: 100, boss_fight: { defeated_tick: 60, hp_frac: 0, phase: 1, dealt: 1, tries: {}, landed: {}, rolled: {}, brain: { on: true, ticks: 60, far_share: 0, idle_share: 0, idle_longest: 0, feel: f1 } } };
  assert.equal(summarize({ duel: [runRow(1, t, '')] }).duel.feel.runs, 1);
});

test('n38 gaps: shares weighted by their own ticks, the longest lock over runs, null on old runs', () => {
  const g = gaps([
    { idle_in_reach: 0.5, free_in_reach_ticks: 100, lost_target: 0.2, free_out_ticks: 300, longest_lock_s: 1.5, locks_over_2s: 0 },
    { idle_in_reach: 0.1, free_in_reach_ticks: 300, lost_target: 0.6, free_out_ticks: 100, longest_lock_s: 2.5, locks_over_2s: 2 },
  ]);
  assert.equal(g.idle_in_reach, 0.2);
  assert.equal(g.lost_target, 0.3);
  assert.equal(g.longest_lock_s, 2.5);
  assert.equal(g.longest_lock_mean_s, 2);
  assert.equal(g.locks_over_2s, 2);
  assert.equal(g.free_out_ticks, 400);
  assert.equal(g.idle_why, null);
  assert.deepEqual(gaps([{ idle_why: { gap: 2, free: 1 } }, { idle_why: { gap: 3, cooldown: 4 } }]).idle_why, { gap: 5, free: 1, cooldown: 4 });
  const old = gaps([{ react_n: 1 }]);
  assert.equal(old.idle_in_reach, null);
  assert.equal(old.longest_lock_s, null);
});
