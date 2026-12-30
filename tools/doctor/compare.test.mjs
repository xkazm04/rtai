import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import { comparePage, judge, pair, parseCompare, sameCourse, seeds, text } from './compare.mjs';
import { main } from './doctor.mjs';

const f = (rule, x, y = 0, key = `k${x}`) => ({ rule, key, what: `${rule} <${x}>`, place: [x, y], tick: 60, last_tick: 90, times: 1, bad: 50, still: 'a.jpg' });
const doc = (findings, course = ['a', 'b']) => ({ findings, course, looks: { car_in_car: 3 }, unread: {} });

test('seeds: one, a range, a list', () => {
  assert.deepEqual([seeds('3'), seeds('1..3'), seeds('2,7')], [[3], [1, 2, 3], [2, 7]]);
  assert.deepEqual([seeds('3..1'), seeds('x')], [null, null]);
});

test('on the same course a fault is the same only at the same place and of the same kind', () => {
  const p = pair([f('car_in_car', 0), f('car_in_car', 50), f('pops', 0)], [f('car_in_car', 2), f('car_in_car', 90), f('glides', 0)], true);
  assert.deepEqual(p.still.map(([a, b]) => [a.place[0], b.place[0]]), [[0, 2]]);
  assert.deepEqual([p.gone.map((x) => x.place[0]), p.fresh.map((x) => x.place[0])], [[50, 0], [90, 0]]);
});

test('each fault is paired once, the nearest first', () => {
  const p = pair([f('pops', 0), f('pops', 3)], [f('pops', 3.5)], true);
  assert.deepEqual([p.still[0][0].place[0], p.gone[0].place[0], p.fresh.length], [3, 0, 0]);
});

test('a parted course matches by kind and count, however far apart', () => {
  const r = judge([{ id: 'city', seed: 1, off: doc([f('car_in_car', 0), f('car_in_car', 50), f('car_in_car', 70)]), on: doc([f('car_in_car', 900)], ['a', 'z']) }]);
  assert.equal(r.scenes[0].same, false);
  assert.deepEqual(r.kinds.car_in_car, { off: 3, on: 1, gone: 2, fresh: 0, still: 1 });
  assert.match(text(r, ['--x=on']), /ANOTHER COURSE.*city seed 1[\s\S]*car_in_car\s+3\s+1\s+0\s+2\s+1/);
  assert.equal(sameCourse({ findings: [] }, { findings: [] }), false);
});

test('the page puts new before gone, links each arm\'s own stills and escapes', () => {
  const html = comparePage(judge([{ id: 'a', seed: 2, off: doc([f('pops', 0)]), on: doc([f('glides', 9)]) }]), ['--x=on']);
  assert.ok(html.indexOf('NEW glides') < html.indexOf('GONE pops'));
  assert.match(html, /on\/s2\/a\/a\.jpg/);
  assert.match(html, /off\/s2\/a\/a\.jpg/);
  assert.match(html, /pops &lt;0&gt;/);
});

test('compare wants flags, and knows the game flags from its own', () => {
  assert.match(parseCompare(['city_dock']).error, /which flags/);
  const p = parseCompare(['city_dock', '--seed=1..2', '--reuse', '--', '--traffic-n45=on']);
  assert.deepEqual([p.names, p.seeds, p.reuse, p.flags], [['city_dock'], [1, 2], true, ['--traffic-n45=on']]);
});

test('compare runs both arms, lists what is gone, and --reuse runs nothing again', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-compare-'));
  try {
    let ran = 0;
    const runner = async (args, { env }) => {
      ran += 1;
      const on = args.includes('--traffic-n45=on');
      mkdirSync(env.GTAI_DOCTOR_OUT, { recursive: true });
      writeFileSync(join(env.GTAI_DOCTOR_OUT, 'findings.json'), JSON.stringify(doc(on ? [] : [f('car_in_car', 1)], [on ? 'b' : 'a'])));
      return { out: '', status: 0, durationMs: 1 };
    };
    const said = [];
    const argv = ['compare', 'city_dock', `--out=${dir}`, '--reuse', '--', '--traffic-n45=on'];
    assert.equal(await main(argv, { runner, out: (l) => said.push(l) }), 0, said.join('\n'));
    assert.match(said.join('\n'), /GONE  city_dock seed 1  car_in_car/);
    assert.equal(await main(argv, { runner, out: () => {} }), 0);
    assert.equal(ran, 2);
    assert.ok(existsSync(join(dir, 'compare.html')));
    assert.equal(JSON.parse(readFileSync(join(dir, 'compare.json'), 'utf8')).kinds.car_in_car.gone, 1);
    assert.equal(await main(['compare', 'city_dock', `--out=${dir}`, '--reuse', '--', '--n45=on'], { runner, out: () => {} }), 2);
  } finally { rmSync(dir, { recursive: true, force: true }); }
});

test('the command itself reaches compare (it imports doctor.mjs back)', () => {
  const doctor = fileURLToPath(new URL('./doctor.mjs', import.meta.url));
  const r = spawnSync(process.execPath, [doctor, 'compare', 'city_dock', '--dry-run', '--', '--traffic-n45=on'], { encoding: 'utf8', timeout: 60000 });
  assert.equal(r.status, 0, `${r.stdout}${r.stderr}`);
  assert.match(r.stdout, /city_dock x seeds 1, without and with --traffic-n45=on: 2 runs/);
});
