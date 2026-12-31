// node --test tools/dev/launch_line.test.mjs
// The front door lets every entry have every registry row (`--n45=on`), so a lab that sets the launch line itself
// must set it ON TOP of the given one: `LaunchArgs.parse(["--seed=7"])` alone takes `--n45=on` and forgets it, and
// the film or the count is of the game without it (n45 tool-truth).
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, relative } from 'node:path';
import { test } from 'node:test';
import { PROJECT, walk } from '../lib/repo.mjs';

/** The line of each `LaunchArgs.parse(` in `text` that starts a fresh list, unless the script refuses flags it does not know. */
export function forgets(text) {
  if (/unknown option/.test(text)) return [];
  return [...text.matchAll(/\bLaunchArgs\.parse\(\s*(?:PackedStringArray\()?\[/g)].map((m) => text.slice(0, m.index).split('\n').length);
}

test('a fresh list forgets the given flags; one laid on top of them, or a lab that refuses them, does not', () => {
  assert.deepEqual(forgets('x\nLaunchArgs.parse(["--seed=7"])'), [2]);
  assert.deepEqual(forgets('LaunchArgs.parse(\n\t\tPackedStringArray(["--bot"])\n)'), [1]);
  assert.deepEqual(forgets('LaunchArgs.parse(OS.get_cmdline_user_args() + PackedStringArray(["--seed=7"]))'), []);
  assert.deepEqual(forgets('Log.error("x", "unknown option " + key)\nLaunchArgs.parse(["--seed=7"])'), []);
});

test('no dev entry takes a flag of the launch and forgets it', () => {
  const found = walk(join(PROJECT, 'dev'), (n) => n.endsWith('.gd'))
    .flatMap((f) => forgets(readFileSync(f, 'utf8')).map((line) => `${relative(PROJECT, f).replace(/\\/g, '/')}:${line}`));
  assert.deepEqual(found, []);
});
