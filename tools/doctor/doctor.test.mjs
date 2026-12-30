import { test } from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { main, page, parseArgv, plan, table } from './doctor.mjs';

const FOUND = { rule: 'car_in_car', key: 'a+b', what: 'a van <in> a taxi', place: [1, 2], tick: 60, last_tick: 90, times: 3, bad: 80, still: '000_car_in_car.jpg' };
const DOC = { schema: 'gtai.scene-doctor/1', scene: 'res://x.tscn', seed: 4, ticks: 600, looks: { car_in_car: 9 }, findings: [FOUND] };

test('arguments: names, own flags, and the game flags after --', () => {
  const p = parseArgv(['city_dock', '--seed=4', '--walk=off', '--', '--n44=on']);
  assert.deepEqual([p.names, p.o.seed, p.o.walk, p.game], [['city_dock'], 4, 'off', ['--n44=on']]);
  assert.match(parseArgv(['x', '--sed=4']).error, /--sed=4/);
  assert.match(parseArgv([]).error, /which scene/);
});

test('all is the table; a scene outside it is a case of its own', () => {
  const cases = [{ id: 'a' }, { id: 'b' }];
  assert.deepEqual(plan(['all'], cases), cases);
  assert.equal(plan(['res://dev/x/y.tscn'], cases)[0].id, 'dev_x_y');
});

test('every case of the table names a scene and flags this tree has', async () => {
  const said = [];
  assert.equal(await main(['all', '--dry-run'], { out: (l) => said.push(l) }), 0, said.join('\n'));
  assert.ok(said.length >= 7);
});

test('the report names what a rule never looked at, and the page escapes what it prints', () => {
  assert.match(table('city', DOC), /NOT COVERED.*glides/);
  assert.match(page([{ id: 'city', doc: DOC }]), /a van &lt;in&gt; a taxi/);
});

test('a run without a report fails and says where its log is; one with a report makes a page', async () => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-doctor-'));
  try {
    const said = [];
    const dead = async () => ({ out: 'boom', status: 1, durationMs: 10 });
    assert.equal(await main(['gauntlet', `--out=${dir}`], { runner: dead, out: (l) => said.push(l) }), 1);
    assert.match(said.join('\n'), /gauntlet FAILED.*run\.log/);
    const fine = async (_args, { env }) => {
      mkdirSync(env.GTAI_DOCTOR_OUT, { recursive: true });
      writeFileSync(join(env.GTAI_DOCTOR_OUT, 'findings.json'), JSON.stringify(DOC));
      return { out: '', status: 0, durationMs: 10 };
    };
    assert.equal(await main(['gauntlet', `--out=${dir}`], { runner: fine, out: () => {} }), 0);
    assert.match(readFileSync(join(dir, 'index.html'), 'utf8'), /gauntlet\/000_car_in_car\.jpg/);
    assert.ok(existsSync(join(dir, 'gauntlet', 'run.log')));
  } finally { rmSync(dir, { recursive: true, force: true }); }
});
