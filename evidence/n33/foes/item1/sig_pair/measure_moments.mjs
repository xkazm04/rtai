// Exact pair-tick counter on a private revision snapshot inside build/. Run with kinds.mjs arguments.
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../../../../../tools/lib/repo.mjs';
import { copyRuntime } from '../../../../../tools/mutate/worktree.mjs';
import { seedImportCache } from '../../../../../tools/gauntlet/prepare_worktree.mjs';

const argv = process.argv.slice(2);
const rev = argv.find(arg => arg.startsWith('--rev='))?.slice(6);
if (!/^[0-9a-f]{40}$/.test(rev ?? '')) throw Error('--rev must be a full commit SHA');
const base = join(realpathSync.native(ROOT), 'build', 'swat-pair-probe');
mkdirSync(base, { recursive: true });
if (realpathSync.native(base) !== base) throw Error('probe scratch path is a link');
const tree = mkdtempSync(join(base, 'rev-'));
try {
  const env = { ...process.env, GIT_INDEX_FILE: join(tree, 'snapshot.index') };
  const git = (args, input) => execFileSync('git', args, { cwd: ROOT, env, input, windowsHide: true });
  git(['read-tree', rev]);
  const files = git(['ls-files', '-z', '--', 'tools', 'project', 'versions.toml']);
  git(['checkout-index', '-z', '--stdin', '--prefix=' + tree.replaceAll('\\', '/') + '/'], files);
  copyRuntime(ROOT, tree);
  seedImportCache(ROOT, tree);
  const tally = join(tree, 'project/dev/foes_n33/kind_tally.gd');
  const source = readFileSync(tally, 'utf8').replaceAll('\r\n', '\n');
  const pairGait = join(tree, 'project/features/combat/squad/foe_sig_pair_gait.gd');
  const launch = readFileSync(pairGait, 'utf8').includes('var run_tick:') ? `
		var pair: FoeSigPairGait = gait if e.id < other.id else buddy
		if pair.run_tick >= 0 and pair.suppressor_id == other.id and live.has(other.id):
			var ray: Vector2 = other.pos - arena.rivet.pos
			var runner: Vector2 = e.pos - arena.rivet.pos
			if ray.x * runner.x < 0 and absf(rad_to_deg(ray.angle_to(runner))) >= 60.0:
				_crossfires[Vector2i(mini(e.id, other.id), pair.run_tick)] = true
		if pair.run_tick == arena.tick and pair.suppressor_id == other.id:
			var to_holder: Vector2 = other.pos - arena.rivet.pos
			var to_goal: Vector2 = pair.flank - arena.rivet.pos
			_launches.append([arena.tick, other.id, e.id, other.shot_tick,
				snappedf(absf(rad_to_deg(to_holder.angle_to(to_goal))), 0.01)])
` : '';
  const observe = `	var moments: Dictionary[int, bool] = {}
	var running: Dictionary[int, bool] = {}
	for h: Fighter in arena.hostiles:
		if not h.alive() or h.archetype != &"swat" or not squad.minds.has(h.id):
			continue
		var e: EnemyAgent = squad.minds[h.id].agent
		var gait: FoeSigPairGait = e.gait as FoeSigPairGait
		if gait == null or not squad.minds.has(gait.partner_id):
			continue
		var other: EnemyAgent = squad.minds[gait.partner_id].agent
		var buddy: FoeSigPairGait = other.gait as FoeSigPairGait
		if buddy == null or buddy.partner_id != e.id:
			continue
${launch}		var foe: Foe = _foes.get(h.id, null)
		if foe == null or not live.has(other.id) or arena.tick - other.shot_tick >= 30:
			continue
		var distance: float = h.pos.distance_to(foe.last_pos)
		var id: int = mini(e.id, other.id)
		if distance > 2.5 * SimClock.TICK_DT:
			moments[id] = true
		if distance > 4.0 * SimClock.TICK_DT and not running.has(id):
			running[id] = true
			var window: Array = _last_window.get(e.id, [])
			if not window.is_empty() and window[1] == arena.tick - 1 and window[3] == other.id:
				window[1] = arena.tick
			else:
				window = [arena.tick, arena.tick, e.id, other.id, _run.wave]
				_last_window[e.id] = window
				_run_windows.append(window)
	_pair_moments += moments.size()
	_run_moments += running.size()
`;
  const anchor = '\tvar seen: Dictionary[int, bool] = {}';
  if (!source.includes(anchor)) throw Error('kind tally observer changed');
  const counters = [
    'var _pair_moments: int = 0', 'var _run_moments: int = 0',
    'var _launches: Array = []', 'var _crossfires: Dictionary[Vector2i, bool] = {}',
    'var _run_windows: Array = []', 'var _last_window: Dictionary[int, Array] = {}', 'var _ticks: int',
  ];
  writeFileSync(tally, source.replace('var _ticks: int', counters.join('\n'))
    .replace(anchor, '\tvar live: Dictionary[int, bool] = {}\n\tfor h: Fighter in arena.hostiles:\n\t\tif h.alive():\n\t\t\tlive[h.id] = true\n' + observe + anchor)
    .replace('"ticks": _ticks,', [
      '"crossfire_legs": _crossfires.size(),', '"pair_launches": _launches,',
      '"pair_moments": _pair_moments,', '"run_moments": _run_moments,',
      '"run_windows": _run_windows,', '"ticks": _ticks,',
    ].join('\n\t\t')));
  // kinds' revision has already been checked out inside build/. Keep the real job loop,
  // run metadata and lane lock, replacing only its external worktree checkout.
  const kinds = join(tree, 'tools/gauntlet/kinds.mjs');
  let runner = readFileSync(kinds, 'utf8');
  const start = runner.indexOf('export function inRevTree(');
  const end = runner.indexOf('function attempt(', start);
  if (start < 0 || end < 0) throw Error('kinds revision checkout changed');
  runner = runner.slice(0, start) + 'export function inRevTree(rev, action) { return action(ROOT, rev); }\n' + runner.slice(end);
  writeFileSync(kinds, runner);
  const { main } = await import(pathToFileURL(kinds));
  process.exitCode = main(argv);
} finally {
  if (realpathSync.native(tree) !== tree) throw Error('probe scratch path changed');
  rmSync(tree, { recursive: true, force: true });
}
