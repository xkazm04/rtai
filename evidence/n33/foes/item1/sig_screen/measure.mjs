// node evidence/n33/foes/item1/sig_screen/measure.mjs [seeds...] (from the worktree root)
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
import { runGodot, SCRIPT_ERROR } from '../../../../../tools/lib/godot.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const out = resolve('build/n33/sig_screen');
const slash = path => path.replaceAll('\\', '/');
mkdirSync(out, { recursive: true });
const launcher = join(out, 'launch.gd');
writeFileSync(launcher, `extends SceneTree

func _initialize() -> void:
	call_deferred("_start")

func _start() -> void:
	var script: GDScript = GDScript.new()
	script.source_code = FileAccess.get_file_as_string(${JSON.stringify(slash(join(here, 'observe.gd')))})
	if script.reload() != OK or not script.can_instantiate():
		quit(1)
		return
	var observer: Node = script.new()
	root.add_child(observer)
`);

// The original 20-seed baseline identifies these eight seeds as reaching tier four.
// Continue with consecutive new seeds if either arm still has fewer than 40 carriers.
const chosen = process.argv.slice(2).map(Number);
const seeds = chosen.length ? chosen : [1, 9, 13, 18, 3, 12, 20, 5, ...Array.from({ length: 100 }, (_, i) => i + 21)];
if (seeds.some(s => !Number.isSafeInteger(s) || s < 1)) throw Error('supply positive integer seeds');
const totals = { none: 0, shield_robot: 0 };
for (const seed of seeds) {
  for (const arm of ['none', 'shield_robot']) {
    const stem = join(out, `${seed}-${arm}`);
    const args = ['-s', slash(launcher), '--', '--seed=' + seed, '--bot=average',
      '--controls=wheel', '--pick=greedy', '--waves=30', '--foe-sig=' + arm,
      '--result=' + slash(stem + '.result.json'), '--kinds-out=' + slash(stem + '.json')];
    if (!(existsSync(stem + '.json') && existsSync(stem + '.result.json') && existsSync(stem + '.ok'))) {
      const r = await runGodot(args, { name: 'screen-observer', timeoutMs: 600000, stopOn: SCRIPT_ERROR });
      writeFileSync(stem + '.log', r.out);
      if (r.status !== 0 || r.timedOut || SCRIPT_ERROR.test(r.out)) throw Error(r.out.slice(-4000));
      writeFileSync(stem + '.ok', 'exit 0\n');
    }
    const row = JSON.parse(readFileSync(stem + '.json'));
    const result = JSON.parse(readFileSync(stem + '.result.json'));
    if (result.seed !== seed || row.signature !== arm) throw Error('unexpected seed or arm');
    totals[arm] += row.robots;
    console.log(`seed ${seed} ${arm}: wave ${row.wave}, ${row.robots} shields, ${row.placed}/${row.living} ticks; ${totals[arm]} shields total`);
  }
  if (!chosen.length && Math.min(...Object.values(totals)) >= 40) break;
}
