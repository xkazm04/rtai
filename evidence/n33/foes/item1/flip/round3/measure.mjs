// Four-wave rocket attribution using the Round 2 kinds runner and a release-level observer.
// node <this file> prepare, then node <this file> <default|none|kind|kind+kind> <seeds> [first]
// node <this file> rail <kind+kind> runs the Round 2 ten-wave rail and saves wave 1–4 rocket HP.
import { execFileSync } from 'node:child_process';
import { mkdirSync, readdirSync, readFileSync, writeFileSync } from 'node:fs';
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
function install(earlyHp = false) {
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
  if (earlyHp) {
    insert(probe, 'var _trace: RocketTrace', 'var _early_hp: float = 0.0\nvar _trace: RocketTrace');
    insert(probe, '_trace.sample(session.stage.arena)', `_trace.sample(session.stage.arena)
		if run.wave <= 4 and _tally._rows.has(&"rocket_trooper"):
			_early_hp = _tally._rows[&"rocket_trooper"].damage`);
    insert(probe, '_write(_kinds_path, _tally.to_dict())',
      '_write(_kinds_path, _tally.to_dict())\n\t_write(_kinds_path.get_basename() + ".early.json", {"rocket_hp": _early_hp})');
  }
  node(['tools/godot/check.mjs', probe, 'res://dev/foes_n33/kind_probe.tscn']);
}
const [arm, n, first = '1'] = process.argv.slice(2);
if (arm === 'prepare') prepare();
else if (arm === 'install') install();
else if (arm === 'verify') verify(join(parent, 'data', n));
else if (arm === 'rail') {
  if (!/^[a-z_]+(\+[a-z_]+)*$/.test(n)) throw Error('expected signature selection');
  const out = join(parent, 'rail', n);
  install(true);
  node(['tools/gauntlet/kinds.mjs', '--out=' + out, '--waves=10', '--seeds=20', '--game-flag=--foe-sig=' + n]);
  verify(out);
}
else {
  if (!/^[a-z_]+(\+[a-z_]+)*$/.test(arm) || !/^\d+$/.test(n) || !/^\d+$/.test(first)) {
    throw Error('expected <arm> <seeds> [first]');
  }
  const out = join(parent, 'data', arm);
  node(['tools/gauntlet/kinds.mjs', '--out=' + out, '--waves=4', '--seed0=' + first, '--seeds=' + n,
    ...(arm === 'default' ? [] : ['--game-flag=--foe-sig=' + arm])]);
  verify(out);
}
function verify(out) {
  const dir = join(tree, 'build/dev');
  const hits = new Map();
  for (const name of readdirSync(dir).filter(name => name.startsWith('kind_probe-')).sort()) {
    const log = readFileSync(join(dir, name), 'utf8');
    const result = /^# .* --result=(\S+)/.exec(log)?.[1];
    const waves = [...log.matchAll(/rocket-probe: wave \d+ rocket_hits (\d+)/g)];
    if (result && waves.length) hits.set(result, waves.reduce((sum, m) => sum + Number(m[1]), 0));
  }
  const meta = JSON.parse(readFileSync(join(out, 'kinds.json'), 'utf8')).meta;
  for (const r of meta.runs) {
    if ((r.rerun_status ?? r.status) !== 0) throw Error('failed ' + arm + ' seed ' + r.seed);
    const file = join(out, 'runs', 'average-' + r.seed);
    const tally = JSON.parse(readFileSync(file + '.json', 'utf8'));
    const obs = JSON.parse(readFileSync(file + '.rockets.json', 'utf8'));
    // The end-of-tick tally sees only surviving, unstunned shooters. launch() sees every round.
    const launches = new Set(obs.shots.map(s => s.id + '/' + s.tick));
    if (obs.seed !== r.seed || launches.size !== obs.shots.length ||
        launches.size < (tally.kinds.rocket_trooper?.releases ?? 0) ||
        obs.shots.filter(s => s.hit).length !== hits.get(file + '.result.json')) {
      throw Error('rocket trace mismatch ' + file);
    }
  }
}
