import test from 'node:test';
import assert from 'node:assert/strict';
import { godotArgs, parseArgs } from './flash_probe.mjs';

test('the flash probe defaults to the pistol on the two cops and the thug at 32 px/m', () => {
  const o = parseArgs(['--out=C:/x/out']);
  assert.equal(o.ppm, '32');
  assert.equal(o.tint, 'print');
  assert.equal(o.kinds, 'patrol_cop,riot_cop,robot_thug');
  const args = godotArgs(o);
  assert.ok(args.includes('res://dev/fight_n33/flash/flash_probe.tscn'));
  assert.ok(args.includes('--weapon=pistol'));
  assert.ok(!args.some((a) => a.startsWith('--feel=')));
  assert.equal(args[args.indexOf('--position') + 1], '0,1440');
});

test('the flash probe passes --feel and refuses unknown arms', () => {
  assert.ok(godotArgs(parseArgs(['--out=C:/x', '--feel=off'])).includes('--feel=off'));
  assert.throws(() => parseArgs(['--out=C:/x', '--tint=red']), /--tint/);
  assert.throws(() => parseArgs(['--out=C:/x', '--ppm=48']), /--ppm/);
  assert.throws(() => parseArgs(['--bogus=1']), /unknown/);
  assert.throws(() => parseArgs([]), /--out/);
});
