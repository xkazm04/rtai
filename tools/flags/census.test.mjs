import assert from 'node:assert/strict';
import test from 'node:test';
import { copies, readers } from './census.mjs';

const reg = { live: new Set(['--seed', '--gore', '--riot-tell']), families: [], rows: {}, retired: new Map() };

test('copies: live rows in an entry list, entry-valued flags and own flags excluded', () => {
  const files = [
    { path: 'project/dev/a/a.gd', src: 'const KNOWN_FLAGS: PackedStringArray = ["--out", "--gore", "--seed"]\n' },
    { path: 'project/dev/b/b.gd', src: 'const KNOWN: PackedStringArray = [\n\t"--riot-tell",  # n35\n]\n' },
    { path: 'project/dev/c/c.gd', src: 'var x: int = 0\n' },
  ];
  assert.deepEqual(copies(files, reg), [{ file: 'project/dev/a/a.gd', flag: '--gore' }, { file: 'project/dev/b/b.gd', flag: '--riot-tell' }]);
});

test('readers: counts by layer and collects named before values; comments ignored', () => {
  const r = readers([
    { path: 'project/features/x.gd', src: 'var on: bool = LaunchArgs.value("--riot-tell") != "off"\n' },
    { path: 'project/tests/unit/test_x.gd', src: 'LaunchArgs.parse(["--riot-tell=off"])  # "--gore=legacy"\n' },
  ], reg);
  assert.deepEqual(r['--riot-tell'], { readers: { shipped: 1, dev: 0, tests: 1, other: 0 }, befores: ['off'] });
  assert.deepEqual(r['--gore'].befores, []);
});
