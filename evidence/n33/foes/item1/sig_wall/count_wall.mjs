// Replay the measured seeds with the hit/slot observer and verify the ordinary result byte for byte.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { parseArgs } from 'node:util';
import { runGodot, SCRIPT_ERROR } from '../../../../../tools/lib/godot.mjs';
import { withLaneLockAsync } from '../../../../../tools/gauntlet/rev_tree.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const { values, positionals } = parseArgs({ options: { arm: { type: 'string' } }, allowPositionals: true });
const arm = values.arm ?? 'on';
if (!['on', 'k100', 'k050'].includes(arm)) throw Error('expected --arm=on, k100 or k050');
const countsDir = join(here, arm === 'on' ? '' : arm, 'counts');
const root = resolve(here, '../../../../..');
const scratch = join(root, 'build/n33/sig_wall_counts', arm);
mkdirSync(scratch, { recursive: true });
mkdirSync(countsDir, { recursive: true });
const slash = (p) => p.replaceAll('\\', '/');
const launch = slash(join(scratch, 'launch.gd'));
const observer = JSON.stringify(slash(join(here, 'count_wall.gd')));
writeFileSync(launch, `extends SceneTree

func _initialize() -> void:
	call_deferred("_start")

func _start() -> void:
	var script: GDScript = GDScript.new()
	script.source_code = FileAccess.get_file_as_string(${observer})
	if script.reload() != OK or not script.can_instantiate():
		quit(1)
		return
	var node: Node = script.new()
	root.add_child(node)
`);

const seeds = positionals.length ? positionals.map(Number) : Array.from({ length: 10 }, (_, i) => i + 1);
for (const seed of seeds) {
  const stem = 'average-' + seed;
  const result = slash(join(scratch, stem + '.result.json'));
  const counts = slash(join(countsDir, stem + '.json'));
  const original = join(here, arm, 'runs', stem + '.result.json');
  const args = ['-s', launch, '--', '--seed=' + seed, '--bot=average', '--pick=greedy', '--controls=wheel',
    '--waves=10', '--foe-sig=riot_cop', '--result=' + result, '--kinds-out=' + counts];
  const run = await withLaneLockAsync('riot-wall-counts', () => runGodot(args, {
    name: 'riot-wall-counts', timeoutMs: 600000, stopOn: SCRIPT_ERROR,
  }), { lock: join(root, 'build/n33/godot.lock') });
  writeFileSync(join(scratch, stem + '.log'), run.out);
  if (run.status !== 0 || run.timedOut || SCRIPT_ERROR.test(run.out)) throw Error(run.out.slice(-4000));
  if (!readFileSync(result).equals(readFileSync(original))) throw Error(stem + ' result diverged');
  console.log(stem, 'byte-identical', readFileSync(counts, 'utf8').trim());
}
