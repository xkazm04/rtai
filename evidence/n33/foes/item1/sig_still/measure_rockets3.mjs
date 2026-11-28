// Run the ordinary kinds jobs on a private revision snapshot under build/.
// Observe each rocket by object identity, including same-tick and posthumous impacts.
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../../../../../tools/lib/repo.mjs';
import { copyRuntime } from '../../../../../tools/mutate/worktree.mjs';
import { seedImportCache } from '../../../../../tools/gauntlet/prepare_worktree.mjs';

const args = process.argv.slice(2);
const rev = args.find(arg => arg.startsWith('--rev='))?.slice(6);
if (!/^[0-9a-f]{40}$/.test(rev ?? '')) throw Error('--rev must name a full commit SHA');
const base = join(realpathSync.native(ROOT), 'build', 'n33', 'b22');
mkdirSync(base, { recursive: true });
if (realpathSync.native(base) !== base) throw Error('snapshot parent is a link');
const tree = mkdtempSync(join(base, 'rev-'));
function insert(path, edits) {
  const file = join(tree, path);
  let source = readFileSync(file, 'utf8').replaceAll('\r\n', '\n');
  for (const [anchor, replacement] of edits) {
    if (source.split(anchor).length !== 2) throw Error('missing or ambiguous anchor: ' + anchor);
    source = source.replace(anchor, () => replacement);
  }
  writeFileSync(file, source);
}
try {
  const env = { ...process.env, GIT_INDEX_FILE: join(tree, 'snapshot.index') };
  const git = (argv, input) => execFileSync('git', argv, { cwd: ROOT, env, input, windowsHide: true });
  git(['read-tree', rev]);
  const paths = git(['ls-files', '-z', '--', 'tools', 'project', 'versions.toml']);
  git(['checkout-index', '-z', '--stdin', '--prefix=' + tree.replaceAll('\\', '/') + '/'], paths);
  copyRuntime(ROOT, tree);
  seedImportCache(ROOT, tree);
  insert('project/features/combat/squad/foe_rocket_flight.gd', [
    ['signal burst', 'signal observed_launch(shot: Shot)\nsignal burst'],
    ['\t_live.append(s)', '\t_live.append(s)\n\tobserved_launch.emit(s)'],
  ]);
  insert('project/dev/foes_n33/kind_probe.gd', [
    ['var _tally: Tally', `var _tally: Tally
var _shots: Dictionary[Shot, Dictionary] = {}
var _scored: bool = false
var _tells: Dictionary[int, int] = {}


func _watch_tells() -> void:
	var arena: CombatArena = session.stage.arena
	for h: Fighter in arena.hostiles:
		if h.archetype != &"rocket_trooper":
			continue
		if h.tell_left > 0 and not _tells.has(h.id):
			_tells[h.id] = arena.tick
		elif h.tell_left == 0:
			@warning_ignore("return_value_discarded")
			_tells.erase(h.id)


func _observe_launch(shot: Shot) -> void:
	if shot.weapon != &"rocket":
		return
	var arena: CombatArena = session.stage.arena
	_shots[shot] = {
		"tick": arena.tick, "wave": run.wave, "id": shot.shooter_id,
		"speed_mps": arena.squad_ai.pit.rivet_vel.length(), "hit": false,
		"tell_start": _tells.get(shot.shooter_id, -1),
	}


func _observe_hit(victim: Fighter, _dir: Vector2, _lethal: bool, weapon: StringName) -> void:
	if victim == session.stage.arena.rivet and weapon == &"rocket":
		_scored = true


func _observe_burst(_at: Vector2, _radius: float, shot: Shot) -> void:
	if shot.weapon != &"rocket":
		return
	_shots[shot]["hit"] = _scored
	_scored = false`],
    ['\t\t_tally.observe(session.stage)', '\t\t_tally.observe(session.stage)\n\t\t_watch_tells()'],
    ['\tlinks.append(arena.kill_landed', `	links.append(arena.squad_ai.rockets.observed_launch.connect(_observe_launch))
	links.append(arena.struck.connect(_observe_hit))
	links.append(arena.squad_ai.rockets.burst.connect(_observe_burst))
	links.append(arena.kill_landed`],
    ['\t_write(_kinds_path, _tally.to_dict())', `	_write(_kinds_path, _tally.to_dict())
	_write(_kinds_path.get_basename() + ".rockets.json", {
		"schema": "gtai.rocket-releases/1", "seed": run.seed, "releases": _shots.values()
	})`],
  ]);
  // Keep kinds' jobs, lane lock, flags and metadata. The revision already lives in this snapshot.
  const file = join(tree, 'tools/gauntlet/kinds.mjs');
  const runner = readFileSync(file, 'utf8').replace("join(ROOT, 'build', 'n33', 'godot.lock')",
    JSON.stringify(join(ROOT, 'build', 'n33', 'godot.lock')));
  const start = runner.indexOf('export function inRevTree(');
  const end = runner.indexOf('function attempt(', start);
  if (start < 0 || end < 0) throw Error('unknown revision checkout');
  writeFileSync(file, runner.slice(0, start) +
    'export function inRevTree(rev, action) { return action(ROOT, rev); }\n' + runner.slice(end));
  const { main } = await import(pathToFileURL(file));
  process.exitCode = main(args);
  const out = resolve(args.find(arg => arg.startsWith('--out=')).slice(6));
  const { meta } = JSON.parse(readFileSync(join(out, 'kinds.json'), 'utf8'));
  for (const job of meta.runs) {
    if ((job.rerun_status ?? job.status) !== 0) throw Error('failed seed ' + job.seed);
    const sidecar = join(out, 'runs', job.profile + '-' + job.seed + '.rockets.json');
    if (JSON.parse(readFileSync(sidecar, 'utf8')).seed !== job.seed) throw Error(sidecar);
  }
} finally {
  if (dirname(tree) !== base || realpathSync.native(tree) !== tree) throw Error('unsafe scratch path');
  rmSync(tree, { recursive: true, force: true });
}
