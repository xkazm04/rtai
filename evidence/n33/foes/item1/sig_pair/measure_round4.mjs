// Run kinds.mjs from the named commit in a private build/ snapshot. --observe-legs adds
// passive tick records; --zero changes only the snapshot's SWAT flank_deg for the control.
// Example: node measure_round4.mjs --observe-legs --rev=<full SHA> --out=<dir> --seeds=10 --waves=10
import { execFileSync } from 'node:child_process';
import { mkdirSync, mkdtempSync, readFileSync, readdirSync, realpathSync, rmSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../../../../../tools/lib/repo.mjs';
import { copyRuntime } from '../../../../../tools/mutate/worktree.mjs';
import { seedImportCache } from '../../../../../tools/gauntlet/prepare_worktree.mjs';

const input = process.argv.slice(2);
const pairRev = input.find(arg => arg.startsWith('--pair-rev='))?.slice(11);
if (pairRev && !/^[0-9a-f]{40}$/.test(pairRev)) throw Error('--pair-rev must be a full commit SHA');
const argv = input.filter(arg => !['--observe-legs', '--zero'].includes(arg) && !arg.startsWith('--pair-rev='));
const rev = argv.find(arg => arg.startsWith('--rev='))?.slice(6);
if (!/^[0-9a-f]{40}$/.test(rev ?? '')) throw Error('--rev must be a full commit SHA');

function installObservers(tree) {
  const tally = join(tree, 'project/dev/foes_n33/kind_tally.gd');
  const source = readFileSync(tally, 'utf8').replaceAll('\r\n', '\n');
  const pairFile = join(tree, 'project/features/combat/squad/foe_sig_pair.gd');
  const gaitFile = join(tree, 'project/features/combat/squad/foe_sig_pair_gait.gd');
  let pair = readFileSync(pairFile, 'utf8').replaceAll('\r\n', '\n');
  let gait = readFileSync(gaitFile, 'utf8').replaceAll('\r\n', '\n');
  const why = (pad, cause) => [
    pad + 'if pair.run_tick >= 0:',
    pad + '\tFoeSigPairGait.ends[[pair.run_tick, mover.id]] = ' + cause,
    '',
  ].join('\n');
  pair = pair.replace('\t\t\tpair.clear_run()\n\t\t\treturn', why('\t\t\t', '"danger"') + '\t\t\tpair.clear_run()\n\t\t\treturn');
  const handoff = '"holder unavailable" if not can_hold else ("arrival" if mover.pos.distance_to(pair.flank) <= ARRIVAL_M else "timeout")';
  pair = pair.replace('\t\tpair.change_holder(mover.id)', why('\t\t', handoff) + '\t\tpair.change_holder(mover.id)');
  pair = pair.replace('\t\tpair.clear_run()\n\t\treturn', why('\t\t', '(' + handoff + ') if handoff else "mover unavailable"') + '\t\tpair.clear_run()\n\t\treturn');
  gait = gait.replace('var partner_id:', 'static var ends: Dictionary = {}\nstatic var launches: Array = []\nvar partner_id:');
  gait = gait.replace('\t_runner = weakref(e)', '\tlaunches.append([tick, e.id, suppressor_id, e.pos.x, e.pos.y, flank.x, flank.y])\n\t_runner = weakref(e)');
  writeFileSync(pairFile, pair);
  writeFileSync(gaitFile, gait);
  const observe = `
func _observe_pairs(arena: CombatArena, squad: ArenaSquad) -> void:
	var fighters: Array = []
	for h: Fighter in arena.hostiles:
		if h.archetype != &"swat":
			continue
		var other: int = -1
		var start: int = -1
		var mind: SquadMind = squad.minds.get(h.id)
		if mind != null and mind.agent.gait is FoeSigPairGait:
			var gait: FoeSigPairGait = mind.agent.gait as FoeSigPairGait
			other = gait.partner_id
			var pair: FoeSigPairGait = gait if gait.lead == null else gait.lead
			if h.id != pair.suppressor_id:
				start = pair.run_tick
		fighters.append([h.id, h.alive(), h.pos.x, h.pos.y, other, start])
	if not fighters.is_empty() or not FoeSigPairGait.launches.is_empty():
		var ends: Array = []
		for key: Array in FoeSigPairGait.ends:
			ends.append([key[0], key[1], FoeSigPairGait.ends[key]])
		_pair_ticks.append([arena.tick, _run.wave, squad.pit.rivet_pos.x, squad.pit.rivet_pos.y,
			fighters, FoeSigPairGait.launches.duplicate(), ends])
	FoeSigPairGait.launches.clear()
	FoeSigPairGait.ends.clear()
`;
  writeFileSync(tally, source.replace('var _ticks: int', 'var _pair_ticks: Array = []\nvar _ticks: int')
    .replace('\t_ticks += 1','\t_observe_pairs(arena, squad)\n\t_ticks += 1')
    .replace('"ticks": _ticks,','"pair_ticks": _pair_ticks,\n\t\t"ticks": _ticks,') + observe);
}

// Express bearing about the frozen launch centre. Include the first integrated stride.
function reduceRun(data) {
  const active = new Map();
  const legs = [];
  const spacing = new Map();
  const deaths = new Set(data.pair_ticks.flatMap(tick => tick[4].filter(f => !f[1]).map(f => f[0])));
  const distance = ([ax, ay], [bx, by]) => Math.hypot(ax - bx, ay - by);
  function finish(key, leg, reason) {
    const bearing = ([x, y]) => Math.atan2(y - leg.rivet[1], x - leg.rivet[0]);
    const delta = bearing(leg.end) - bearing(leg.origin);
    leg.bearing_deg = Math.abs(Math.atan2(Math.sin(delta), Math.cos(delta))) * 180 / Math.PI;
    leg.seconds = leg.ticks / data.tick_hz;
    leg.reason = reason;
    legs.push(leg);
    active.delete(key);
  }
  function lost(fighter, uid, reason) {
    if (!fighter) return deaths.has(uid) ? reason : 'removed';
    return fighter[1] ? null : reason;
  }
  for (const [tick, wave, rx, ry, frames, launches, ends] of data.pair_ticks) {
    const fighters = new Map(frames.map(f => [f[0], f]));
    const midpoints = [];
    for (const [uid, alive, x, y, other] of frames) {
      const mate = fighters.get(other);
      if (!alive || !mate?.[1] || mate[4] !== uid || uid >= other) continue;
      const centre = [(x + mate[2]) / 2, (y + mate[3]) / 2];
      for (const previous of midpoints) {
        if (!spacing.has(wave)) spacing.set(wave, []);
        spacing.get(wave).push(distance(previous, centre));
      }
      midpoints.push(centre);
    }
    for (const [start, mover, holder, x, y, gx, gy] of launches) {
      active.set(start + '/' + mover, {seed: data.seed, wave, start, mover, holder,
        origin: [x, y], rivet: [rx, ry], goal: [gx, gy], end: [x, y], ticks: 0, ground_m: 0});
    }
    const ended = new Map(ends.map(([start, id, why]) => [start + '/' + id, why]));
    for (const [key, leg] of active) {
      const mover = fighters.get(leg.mover);
      const holder = fighters.get(leg.holder);
      const running = mover && mover[5] === leg.start && mover[4] === leg.holder;
      if (running || leg.start === tick) {
        if (mover) {
          const at = mover.slice(2, 4);
          leg.ground_m += distance(leg.end, at);
          leg.end = at;
        }
        leg.ticks++;
      }
      const why = ended.get(key) ?? lost(mover, leg.mover, 'mover death') ??
        lost(holder, leg.holder, 'partner death');
      if (why || !running) finish(key, leg, why ?? 'role interrupted');
    }
  }
  for (const [key, leg] of active) finish(key, leg, 'run ended');
  return {legs, spacing};
}

function summarize(dir) {
  const meta = JSON.parse(readFileSync(join(dir, 'kinds.json'), 'utf8')).meta;
  if (meta.rev !== rev || meta.runs.some(run => (run.rerun_status ?? run.status) !== 0)) {
    throw Error('The run directory must contain successful runs at the named revision');
  }
  const legs = [];
  const waves = [];
  const median = xs => {
    xs.sort((a, b) => a - b);
    return (xs[(xs.length - 1) >> 1] + xs[xs.length >> 1]) / 2;
  };
  for (const name of readdirSync(join(dir, 'runs')).filter(n => /^average-\d+\.json$/.test(n))) {
    const run = JSON.parse(readFileSync(join(dir, 'runs', name)));
    const measured = reduceRun(run);
    legs.push(...measured.legs);
    for (const [wave, distances] of measured.spacing) {
      waves.push({seed: run.seed, wave, ticks: distances.length, median_centroid_m: median(distances)});
    }
  }
  legs.sort((a,b) => a.seed - b.seed || a.start - b.start);
  waves.sort((a,b) => a.seed - b.seed || a.wave - b.wave);
  writeFileSync(join(dir, 'legs.json'), JSON.stringify({schema: 'gtai.swat-legs/1', rev, legs, waves}, null, 2) + '\n');
}

const from = argv.find(arg => arg.startsWith('--from='))?.slice(7);
if (from && input.includes('--observe-legs')) {
  summarize(from);
  process.exit(0);
}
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
  // Prove compatibility against the original round-3 fight using that revision's other game data.
  if (pairRev) {
    for (const name of ['foe_sig_pair', 'foe_sig_pair_gait', 'foe_sig_row']) {
      const path = 'project/features/combat/squad/' + name + '.gd';
      writeFileSync(join(tree, path), git(['show', pairRev + ':' + path]));
    }
  }
  if (input.includes('--observe-legs')) installObservers(tree);
  if (input.includes('--zero')) {
    const file = join(tree, 'project/data/tables/enemies.json');
    const table = JSON.parse(readFileSync(file, 'utf8'));
    const swat = table.archetypes.find(row => row.id === 'swat');
    swat.signature.flank_deg = 0;
    writeFileSync(file, JSON.stringify(table, null, 2) + '\n');
  }
  // kinds' revision has already been checked out inside build/. Keep the real job loop,
  // run metadata and lane lock, replacing only its external worktree checkout.
  const kinds = join(tree, 'tools/gauntlet/kinds.mjs');
  let runner = readFileSync(kinds, 'utf8');
  const start = runner.indexOf('export function inRevTree(');
  const end = runner.indexOf('function attempt(', start);
  if (start < 0 || end < 0) throw Error('kinds revision checkout changed');
  runner = runner.slice(0, start) + 'export function inRevTree(rev, action) { return action(ROOT, rev); }\n' + runner.slice(end);
  runner = runner.replace("join(ROOT, 'build', 'n33', 'godot.lock')", JSON.stringify(join(ROOT, 'build', 'n33', 'godot.lock')));
  writeFileSync(kinds, runner);
  const { main } = await import(pathToFileURL(kinds));
  process.exitCode = main(argv);
  if (process.exitCode === 0 && input.includes('--observe-legs')) {
    summarize(argv.find(arg => arg.startsWith('--out=')).slice(6));
  }
} finally {
  if (realpathSync.native(tree) !== tree) throw Error('probe scratch path changed');
  rmSync(tree, { recursive: true, force: true });
}
