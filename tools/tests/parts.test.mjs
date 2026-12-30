import assert from 'node:assert/strict';
import { test } from 'node:test';
import { mergeJunit, missingText, parsePart, parseParts, partition, unaccounted } from './parts.mjs';
import { fileClock, sideBySide } from './engines.mjs';
import { parseJunit } from './junit.mjs';
import { combined, partMissing, planParts } from './unit_parts.mjs';
import { combinedScenarios, planScenarioParts, scenarioNames } from './scenario_parts.mjs';
import { parseArgs as unitArgs } from './run_unit.mjs';
import { parseArgs as scenarioArgs } from './run_scenarios.mjs';

const files = Array.from({ length: 40 }, (_, i) => `tests/unit/test_${i}.gd`);
const times = Object.fromEntries(files.slice(0, 30).map((f, i) => [f, i + 1]));

test('every file is in exactly one part, evenly by time, the same way twice', () => {
  const parts = partition(files, times, 3);
  assert.deepEqual(parts.flat().sort(), [...files].sort());
  assert.deepEqual(partition([...files].reverse(), times, 3), parts);
  const load = parts.map((p) => p.reduce((a, f) => a + (times[f] ?? 16), 0)); // 16 = the median guess
  assert.ok(Math.max(...load) - Math.min(...load) <= 16, `uneven: ${load}`);
});

test('a group stays in one part; more parts than files leaves some empty', () => {
  const parts = partition(files, times, 3, [{ files: [files[0], files[29], 'tests/unit/gone.gd'], why: 'x' }]);
  assert.ok(parts.some((p) => p.includes(files[0]) && p.includes(files[29])));
  assert.equal(parts.flat().length, files.length);
  assert.equal(partition(['a'], {}, 3).filter((p) => p.length).length, 1);
});

test('--parts and --part are read; nonsense and both at once are refused', () => {
  assert.equal(parseParts('3'), 3);
  assert.deepEqual(parsePart('3/3'), { i: 3, n: 3 });
  for (const bad of ['0', '-1', 'x', '2.5', '17', '']) assert.equal(parseParts(bad), null, bad);
  for (const bad of ['0/3', '4/3', '1', '1/0']) assert.equal(parsePart(bad), null, bad);
  for (const args of [unitArgs, scenarioArgs]) {
    assert.equal(args(['--parts=3']).parts, 3);
    assert.deepEqual(args(['--part=2/3']).part, { i: 2, n: 3 });
    assert.throws(() => args(['--parts=3', '--part=1/3']), /exclude/);
    assert.throws(() => args(['--parts=none']), /unknown or malformed/);
  }
});

test('--part takes the same split as --parts from the committed times, part by part', () => {
  const all = [1, 2, 3].flatMap((i) => planParts(files, { part: { i, n: 3 } }, 'no-such-dir').flatMap((p) => p.files));
  assert.deepEqual(all.sort(), [...files].sort());
  const names = scenarioNames();
  const split = [1, 2, 3].flatMap((i) => planScenarioParts(names, { part: { i, n: 3 } }, 'no-such-dir').flatMap((p) => p.names));
  assert.deepEqual(split.sort(), names);
});

const index = { tests: { a: 'func test_x():\n', b: 'func test_y():\n', empty: 'extends GutTest\n' } };
const kase = (f) => ({ file: `res://${f}`, status: 'pass' });

test('a file that did not report is missing; with no report all of them are, headings or not', () => {
  const seen = new Set(['a', 'b', 'empty']);
  assert.deepEqual(partMissing(['a', 'b', 'empty'], [kase('a')], seen, index, true), ['b']);
  assert.deepEqual(partMissing(['a', 'b', 'empty'], [], seen, index, false), ['a', 'b', 'empty']);
  assert.deepEqual(unaccounted(['x', 'y'], ['y']), ['x']);
  assert.match(missingText('part 2/3', ['a', 'b', 'c', 'd']), /part 2\/3: 4 file\(s\) never reported: a, b, c and 1 more/);
});

const suite = (f, fails) => `  <testsuite name="${f}" tests="1" failures="${fails}">\n    <testcase name="test_x" status="${fails ? 'fail' : 'pass'}" time="0.5">\n${fails ? '    <failure message="failed"><![CDATA[boom\nat line 3]]></failure>\n' : ''}    </testcase>\n  </testsuite>\n`;
const report = (f, fails) => `<?xml version="1.0" encoding="UTF-8"?>\n<testsuites name="GutTests" failures="${fails}" tests="1">\n${suite(f, fails)}</testsuites>`;

test('the merged JUnit holds every suite and the sums', () => {
  const xml = mergeJunit([report('tests/unit/a.gd', 0), report('tests/unit/b.gd', 1)]);
  assert.match(xml, /<testsuites name="GutTests" failures="1" tests="2">/);
  const { counts, cases } = parseJunit(xml);
  assert.deepEqual(counts, { passed: 1, failed: 1, skipped: 0 });
  assert.deepEqual(cases.map((c) => c.file), ['res://tests/unit/a.gd', 'res://tests/unit/b.gd']);
  assert.equal(cases[1].line, 3);
});

test('parts add up; each step keeps its own failures so a crash is not excused by another part', () => {
  const part = (i, failed) => ({ i, n: 2, counts: { passed: 2, failed, skipped: 0 }, r: { out: `o${i}`, durationMs: i },
    cases: failed ? [{ status: 'fail' }] : [] });
  const c = combined([part(1, 1), part(2, 0)]);
  assert.deepEqual(c.gut.counts, { passed: 4, failed: 1, skipped: 0 });
  assert.deepEqual(c.steps.map(([name, , fails]) => [name, fails]), [['gut part 1/2', 1], ['gut part 2/2', 0]]);
  assert.equal(c.gut.r.out, 'o1\no2');
});

test('scenario parts: a part that dies names what it never ran and the sum is short, not green', () => {
  const res = (status, timedOut = false) => ({ status, timedOut, durationMs: 1000, initial: 0, out: '' });
  const ok = { i: 1, n: 2, names: ['a', 'b'], reported: new Map([['a', 1], ['b', 1]]), res: res(0), ran: 2, failed: 0, fails: [] };
  const dead = { i: 2, n: 2, names: ['c', 'd'], reported: new Map([['c', 1]]), res: res(-1073741819), ran: 0, failed: 0, fails: [] };
  const sum = combinedScenarios([ok, dead], 5000);
  assert.equal(sum.first.ran, 3); // 'c' ran before the part died
  assert.notEqual(sum.res.status, 0);
  assert.match(sum.problems.join('; '), /part 2\/2: 1 scenario\(s\) never reported: d/);
  assert.match(sum.problems.join('; '), /part 2\/2 exit/);
});

test('the file clock times a file from its heading to the next or the summary', () => {
  let now = 0;
  const clock = fileClock(() => now);
  clock.line('res://tests/unit/a.gd'); now = 2000;
  clock.line('* test_x');
  clock.line('res://tests/unit/b.gd'); now = 5000;
  clock.line('res://tests/unit/b.gd.Inner'); now = 6000;
  clock.line('= Run Summary'); now = 9000;
  clock.done();
  assert.deepEqual(clock.times, { 'tests/unit/a.gd': 2, 'tests/unit/b.gd': 4 });
});

test('side by side: the next starts after the one before said something, or ended silently', async () => {
  const order = [];
  const got = await sideBySide([
    async (started) => { order.push('a'); await new Promise((r) => setTimeout(r, 20)); order.push('a up'); started(); return 1; },
    async () => { order.push('b'); return 2; },
    async () => { order.push('c'); return 3; },
  ], { gapMs: 0 });
  assert.deepEqual(got, [1, 2, 3]);
  assert.deepEqual(order, ['a', 'a up', 'b', 'c']);
});
