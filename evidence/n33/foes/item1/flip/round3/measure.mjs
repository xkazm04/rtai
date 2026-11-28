// Four-wave rocket attribution using the Round 2 kinds runner and a release-level observer.
// node <this file> prepare, then node <this file> <default|none|kind|kind+kind> <seeds> [first]
import { execFileSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT } from '../../../../../../tools/lib/repo.mjs';
import { copyRuntime } from '../../../../../../tools/mutate/worktree.mjs';
import { seedImportCache } from '../../../../../../tools/gauntlet/prepare_worktree.mjs';

const rev = 'b703a077b';
const parent = join(ROOT, 'build/n33/round3');
const tree = join(parent, 'snapshot');
const probe = 'project/dev/foes_n33/kind_probe.gd';
function insert(file, anchor, addition) {
  const path = join(tree, file);
  const original = readFileSync(path, 'utf8').replaceAll('\r\n', '\n');
  if (original.split(anchor).length !== 2) throw Error('ambiguous insertion in ' + file);
  writeFileSync(path, original.replace(anchor, () => addition));
}
function node(args) {
  execFileSync(process.execPath, args, { cwd: tree, stdio: 'inherit', windowsHide: true });
}
function prepare() {
  mkdirSync(parent, { recursive: true });
  mkdirSync(tree); // A fresh snapshot, never overwrite another run.
  const env = { ...process.env, GIT_INDEX_FILE: join(parent, 'source.index') };
  const git = (args, input) => execFileSync('git', args, { cwd: ROOT, env, input, windowsHide: true });
  git(['read-tree', rev]);
  const files = git(['ls-files', '-z', '--', 'tools', 'project', 'versions.toml']);
  git(['checkout-index', '-z', '--stdin', '--prefix=' + tree.replaceAll('\\', '/') + '/'], files);
  copyRuntime(ROOT, tree);
  seedImportCache(ROOT, tree);
  install();
}
function install() {
  const source = execFileSync('git', ['show', rev + ':' + probe], { cwd: ROOT });
  writeFileSync(join(tree, probe), source);
  const observer = readFileSync(new URL('rocket_trace.gd.inc', import.meta.url), 'utf8').trimEnd();
  const body = observer.split(/\r?\n/).map(line => line ? '\t' + line : '').join('\n');
  insert(probe, 'var _kinds_path:', 'class RocketTrace:\n' + body + '\n\n\nvar _kinds_path:');
  insert(probe, 'var _tally: Tally', `var _tally: Tally
var _trace: RocketTrace = RocketTrace.new()


func _open_street(args: ArenaArgs) -> GauntletSession:
	var street_session: GauntletSession = super._open_street(args)
	if street_session != null:
		street_session.stage.arena.squad_ai.rockets = _trace
		_trace.attach(street_session.stage.arena, pilot, run)
	return street_session`);
  insert(probe, '_tally.observe(session.stage)', '_tally.observe(session.stage)\n\t\t_trace.sample(session.stage.arena)');
  insert(probe, '_write(_kinds_path, _tally.to_dict())',
    '_write(_kinds_path, _tally.to_dict())\n\t_write(_kinds_path.get_basename() + ".rockets.json", _trace.report())');
  node(['tools/godot/check.mjs', probe, 'res://dev/foes_n33/kind_probe.tscn']);
}
const [arm, n, first = '1'] = process.argv.slice(2);
if (arm === 'prepare') prepare();
else if (arm === 'install') install();
else {
  if (!/^[a-z_]+(\+[a-z_]+)*$/.test(arm) || !/^\d+$/.test(n) || !/^\d+$/.test(first)) {
    throw Error('expected <arm> <seeds> [first]');
  }
  const out = join(parent, 'data', arm);
  node(['tools/gauntlet/kinds.mjs', '--out=' + out, '--waves=4', '--seed0=' + first, '--seeds=' + n,
    ...(arm === 'default' ? [] : ['--game-flag=--foe-sig=' + arm])]);
  const meta = JSON.parse(readFileSync(join(out, 'kinds.json'), 'utf8')).meta;
  for (const r of meta.runs) {
    if ((r.rerun_status ?? r.status) !== 0) throw Error('failed ' + arm + ' seed ' + r.seed);
    const file = join(out, 'runs', 'average-' + r.seed);
    const tally = JSON.parse(readFileSync(file + '.json', 'utf8'));
    const obs = JSON.parse(readFileSync(file + '.rockets.json', 'utf8'));
    if (obs.seed !== r.seed || obs.shots.length !== (tally.kinds.rocket_trooper?.releases ?? 0)) {
      throw Error('release mismatch ' + file);
    }
  }
}
