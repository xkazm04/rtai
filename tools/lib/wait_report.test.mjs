import { after, test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { main, median, parse, report, wallS } from './wait_report.mjs';

const dir = mkdtempSync(join(tmpdir(), 'waitrep-'));
after(() => rmSync(dir, { recursive: true, force: true }));
const row = (tree, endS, s, why, split) => JSON.stringify({ schema: 'gtai.wait/1',
  at: new Date(Date.UTC(2026, 11, 30, 12, 0, endS)).toISOString(), tree, for: 'tests', s, why, split });

const TEXT = [row('a', 30, 30, 'processor', { processor: 20, turn: 10 }), row('a', 40, 20, 'turn'),
  row('b', 100, 10, 'memory'), 'not json', '{"schema":"x"}', ''].join('\n');

test('bad lines are counted and the rest read', () => {
  const p = parse(TEXT);
  assert.equal(p.rows.length, 3);
  assert.equal(p.bad, 2);
});

test('median and the clock: overlapping waits count once', () => {
  assert.equal(median([30, 20, 10]), 20);
  assert.equal(median([1, 3]), 2);
  assert.equal(wallS(parse(TEXT).rows.filter((r) => r.tree === 'a')), 40); // 0..30 and 20..40
});

test('sums by tree and reason, longest first, share of a builder', () => {
  const out = report(parse(TEXT), 10);
  assert.match(out, /3 waits, 60\.0 s in all, median 20\.0 s/);
  assert.match(out, /a: 2 waits, 50\.0 s, 40\.0 s of the clock, 6\.7 % of 10 min/);
  assert.match(out, /turn: 30\.0 s \(50\.0 %\)/);
  assert.match(out, /processor: 20\.0 s/);
  assert.match(out, /longest:\n {2}30\.0 s {2}processor {2}tests {2}a {2}12:00:30Z/);
  assert.equal((report(parse(Array(15).fill(row('a', 9, 1, 'turn')).join('\n'))).split('longest:')[1].match(/ s {2}/g)).length, 10);
});

test('the command: usage, a missing file, an empty one', () => {
  const lines = [];
  const log = (l) => lines.push(l);
  assert.equal(main([], log), 2);
  assert.equal(main([join(dir, 'none')], log), 2);
  writeFileSync(join(dir, 'empty'), '');
  assert.equal(main([join(dir, 'empty')], log), 0);
  assert.equal(lines.at(-1), 'no waits logged');
});
