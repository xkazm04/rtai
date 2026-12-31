// The umbrella smoke (n39 round 2): the plan against the real tree, every judgement on a planted log, the
// comparison of arms, the owner of a failing line, the report, and the CLI with an injected Godot.
// Run: node --test tools/night/smoke.test.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { resolve as resolveEntry } from '../dev/entries.mjs';
import { ROOT } from '../lib/repo.mjs';
import { eachValues } from '../play/play.mjs';
import { parseState, screenState } from '../lib/screen_state.mjs';
import { main, mergedTree } from './smoke.mjs';
import { adoptNewErrors, compare, costsMore, crashed, forNight, frameCost, hitchSummary, judge, location, machineNote, ownerOf, plan, presentLine, report, sharedErrors, verdict } from './smoke_lib.mjs';

const CFG = forNight(JSON.parse(readFileSync(join(ROOT, 'tools/night/smoke.json'), 'utf8')));
const ON = `--${CFG.night}=on`;
const MODES = JSON.parse(readFileSync(join(ROOT, 'tools/play/modes.json'), 'utf8')).modes;
const SCREENS = { state: 'off', line: 'the screens: off for idle since 2026-12-14 00:35:56 UTC (stub)' };
const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l), screen: () => SCREENS }; };
const run = (out, status = 0, more = {}) => ({ status, out, timedOut: false, stopped: null, durationMs: 1200, ...more });
const CLEAN = 'Godot Engine v4.7.2\n[INFO] arena: open\nWARNING: 440 ObjectDB instances were leaked at exit\nERROR: 121 resources still in use at exit\n';

test('the guard: every planned line is a scene this tree has, with flags its entry or the registry knows', () => {
  const cases = plan({ modes: MODES, cfg: CFG, eachValues: (each) => eachValues(ROOT, each) });
  assert.ok(cases.length >= 30, `${cases.length} runs`);
  for (const id of Object.keys(CFG.modes)) assert.ok(MODES.some((m) => m.id === id), `smoke.json names the mode ${id}, tools/play/modes.json does not`);
  const bad = [];
  // a tonight's lane's scene (a dev row with `lane`) is in the tree only once that lane is merged: the smoke leaves
  // it out and names it until then, so the guard checks it only where it is
  const optional = new Set((CFG.dev ?? []).filter((d) => d.lane).map((d) => d.id));
  for (const c of cases) {
    if (optional.has(c.id) && !existsSync(join(ROOT, 'project', c.scene.slice(6)))) continue;
    const r = resolveEntry(c.scene, c.flags, { projectDir: join(ROOT, 'project'), literals: false });
    if (!r.ok) bad.push(`${c.key}: ${r.error}`);
    else for (const p of r.problems.filter((x) => !x.values || !x.flag.startsWith('--boss'))) bad.push(`${c.key}: ${p.arg}`);
  }
  assert.deepEqual(bad, []);
});

test('plan: three arms a mode, the arena once per boss off and on, --only and --arms narrow, dev entries last', () => {
  const cfg = { arms: { off: ['--n39=off'], on: ['--n39=on'], 'on+stance': ['--n39=on', '--stance=on'] }, modes: { arena: { arms: ['off', 'on'], bot: ['--bot=boss'] }, gauntlet: { bot: ['--bot=average'] } }, dev: [{ id: 'pit', entry: 'res://dev/arena/arena.tscn', flags: ['--bot=pit'], arms: ['on'] }] };
  const modes = [{ id: 'gauntlet', scene: 'res://g.tscn', title: 'G', flags: [] }, { id: 'arena', scene: 'res://a.tscn', title: 'A', flags: ['--stance=on'], each: { flag: '--boss' } }];
  const all = plan({ modes, cfg, eachValues: (each) => (each ? ['king', 'servo'] : []) });
  assert.deepEqual(all.map((c) => c.key), ['gauntlet@off', 'gauntlet@on', 'gauntlet@on+stance', 'arena:king@off', 'arena:king@on', 'arena:servo@off', 'arena:servo@on', 'pit@on']);
  assert.deepEqual(all[2].flags, ['--bot=average', '--n39=on', '--stance=on']);
  assert.deepEqual(all[4].flags, ['--boss=king', '--stance=on', '--bot=boss', '--n39=on']);
  assert.deepEqual(plan({ modes, cfg, eachValues: (each) => (each ? ['king', 'servo'] : []), only: ['arena'], arms: ['on'] }).map((c) => c.key), ['arena:king@on', 'arena:servo@on']);
  assert.deepEqual(plan({ modes, cfg, only: ['arena:servo'], eachValues: (each) => (each ? ['king', 'servo'] : []) }).map((c) => c.key), ['arena:servo@off', 'arena:servo@on']);
  assert.equal(plan({ modes, cfg, dev: false }).some((c) => c.id === 'pit'), false);
});

test('judge: a clean run is ok; the leak lines every Godot exit prints are kept as lines, not as a failure', () => {
  const j = judge(run(CLEAN));
  assert.equal(j.state, 'ok');
  assert.equal(j.first, null);
  assert.equal(j.errors.length, 1);
  assert.equal(j.warnings.length, 1);
});

test('judge: a script error names its first line and location; a parse error (a warning as an error) is one too', () => {
  const j = judge(run(`${CLEAN}SCRIPT ERROR: Invalid access to property 'hp' on a base object of type 'Nil'.\n          at: Impact._on_hit (res://features/fx/impact/impact_answer.gd:47)\n`));
  assert.deepEqual([j.state, j.at, j.scriptErrors], ['SCRIPT ERROR', 'res://features/fx/impact/impact_answer.gd:47', 1]);
  assert.match(j.first, /^SCRIPT ERROR: Invalid access/);
  const p = judge(run('SCRIPT ERROR: Parse Error: The variable "x" is declared but never used (Warning treated as error.)\n   at: GDScript::reload (res://features/souls/soul_file.gd:12)\n', -1, { stopped: 'SCRIPT ERROR: Parse Error' }));
  assert.deepEqual([p.state, p.at], ['SCRIPT ERROR', 'res://features/souls/soul_file.gd:12']);
});

test('judge: a crash by its handler line or by an NTSTATUS exit, a timeout, a refused flag, a plain non-zero exit', () => {
  assert.equal(judge(run('CrashHandlerException: Program crashed with signal 11\n', 1)).state, 'CRASH');
  assert.equal(judge(run('', 3221225477)).state, 'CRASH');
  assert.equal(crashed(run('', -1, { timedOut: true })), false);
  assert.equal(judge(run('', -1, { timedOut: true })).state, 'TIMEOUT');
  const refused = judge(run('[ERROR] gauntlet: invalid argument --bot=clever\n', 2));
  assert.deepEqual([refused.state, refused.first], ['REFUSED', '[ERROR] gauntlet: invalid argument --bot=clever']);
  assert.equal(judge(run('[WARN] boot: unknown launch arg --n39x=on\n', 0)).state, 'REFUSED');
  assert.equal(judge(run('[WARN] boot: unknown launch arg --drive=foot (ignored)\n', 0), { own: ['--drive'] }).state, 'ok', 'its own flag');
  const exit = judge(run('[ERROR] quest1: no city bake\n   at: start (res://boot/quest1_game.gd:80)\n', 1));
  assert.deepEqual([exit.state, exit.first, exit.at], ['EXIT 1', '[ERROR] quest1: no city bake', 'res://boot/quest1_game.gd:80']);
});

test('judge: the headless tick cap is the smoke\'s own cut-off, not a failure of the build', () => {
  const j = judge(run('[ERROR] gauntlet: headless tick cap reached before run ended\n', 1));
  assert.deepEqual([j.state, j.capped, j.errors], ['ok', true, []]);
});

test('hitchSummary: the game\'s own frames over 25 ms after the warm-up, the worst with its tick and cause; the compositor\'s are counted apart', () => {
  const text = ['{"kind":"session","session":"s"}', '{"frame":3,"tick":3,"wall_ms":410.5,"cause":"script"}', '{"frame":130,"tick":130,"wall_ms":31,"cause":"game"}',
    '{"frame":400,"tick":398,"wall_ms":88.25,"cause":"flush"}', '{"frame":500,"tick":498,"wall_ms":140,"cause":"present"}', '{"frame":501,"tick":499,"wall_ms":300,"cause":"outside"}', 'torn line'].join('\n');
  assert.deepEqual(hitchSummary(text, 120), { count: 5, settled: 2, foreign: 2, worst: { ms: 88.25, frame: 400, tick: 398, cause: 'flush' } });
  assert.deepEqual(hitchSummary('{"kind":"session"}\n', 120), { count: 0, settled: 0, foreign: 0, worst: null });
  assert.equal(hitchSummary(null), null);
});

test('frameCost: the CPU work and the GPU time of a frame after the warm-up; dearer is double and 3 ms more, nothing finer', () => {
  const series = (n, v) => Array.from({ length: n }, (_, i) => (i < 120 ? 40 : v + (i % 100 === 99 ? 10 : 0)));
  const doc = (cpu, gpu) => ({ process_ms: series(400, cpu - 1.5), flush_ms: series(400, 1), render_cpu_ms: series(400, 0.5), render_gpu_ms: series(400, gpu) });
  assert.deepEqual(frameCost(doc(3, 2)), { frames: 280, cpu_p50: 3, cpu_p99: 33, gpu_p50: 2, gpu_p99: 12 });
  assert.equal(frameCost({ process_ms: [1, 2, 3] }), null, 'too short to price');
  assert.equal(frameCost(null), null);
  const [off, a, b, c] = [frameCost(doc(3, 2)), frameCost(doc(4.4, 2)), frameCost(doc(6.5, 2)), frameCost(doc(3, 5.2))];
  assert.deepEqual([costsMore(off, a), costsMore(off, b), costsMore(off, c), costsMore(null, b)], [false, true, true, false], '+46 % is noise on a shared machine; double and 3 ms is not');
  const results = [{ id: 'g', arm: 'off', key: 'g@off', state: 'ok', errors: [], warnings: [], hitches: null, cost: off, title: 'G', status: 0, seconds: 1, scriptErrors: 0, command: 'c', log: 'l' },
    { id: 'g', arm: 'on', key: 'g@on', state: 'ok', errors: [], warnings: [], hitches: null, cost: b, title: 'G', status: 0, seconds: 1, scriptErrors: 0, command: 'c', log: 'l' }];
  const diff = compare(results);
  assert.equal(diff['g@on'].dearer, true);
  assert.match(verdict(results, diff).line, /^smoke: PASS: 2 run\(s\), 0 failed .*, 1 where a frame costs clearly more \(g@on CPU 3 -> 6\.5 ms\)$/);
  assert.match(report({ results, diff, head: { when: 'w', tree: 't', branch: 'b', sha: 's', display: 'd', frames: 1, seconds: 1 } }), /## What a frame costs, the night off against on\n\n.*\n\n\| run \| frames \| CPU median \| CPU p99 \| GPU median \| GPU p99 \| \|\n\|---\|---\|---\|---\|---\|---\|---\|\n\| g@off \| 280 \| 3 \| 33 \| 2 \| 12 \|  \|\n\| g@on \| 280 \| 6\.5 \| 36\.5 \| 2 \| 12 \| \*\*dearer\*\* \|/);
});

test('compare: an error line only the night prints is new (numbers aside); the base\'s own failure is the base\'s', () => {
  const off = { id: 'g', arm: 'off', key: 'g@off', state: 'ok', errors: ['ERROR: 121 resources still in use at exit'], warnings: [], hitches: { settled: 1, worst: { ms: 30 } } };
  const on = { id: 'g', arm: 'on', key: 'g@on', state: 'ok', errors: ['ERROR: 137 resources still in use at exit', 'ERROR: Condition "!x" is true.'], warnings: ['WARNING: no art'], hitches: { settled: 9, worst: { ms: 140 } } };
  const d = compare([off, on], { hitchMs: 50 });
  assert.deepEqual(d['g@on'].newErrors, ['ERROR: Condition "!x" is true.']);
  assert.deepEqual(d['g@on'].newWarnings, ['WARNING: no art']);
  assert.equal(d['g@on'].slow, true);
  assert.deepEqual(d['g@off'], { newErrors: [], newWarnings: [], slow: false, dearer: false, baseFails: false });
  const both = compare([{ ...off, state: 'SCRIPT ERROR' }, { ...on, state: 'SCRIPT ERROR', errors: [] }]);
  assert.equal(both['g@on'].baseFails, true);
  assert.equal(compare([off, { ...on, hitches: { settled: 2, worst: { ms: 45 } } }], { hitchMs: 50 })['g@on'].slow, false, 'under the threshold is not an outlier');
  const lab = { ...on, id: 'lab', key: 'lab@on', based: false, errors: ['ERROR: 137 resources still in use at exit', 'ERROR: Condition "!x" is true.', 'ERROR: old shader'], errorAt: { 'ERROR: old shader': 'res://a.gd:1' } };
  const isBase = (at) => at === 'res://a.gd:1';
  assert.deepEqual(compare([lab], { isBase })['lab@on'].newErrors, ['ERROR: Condition "!x" is true.'], 'a case with no off arm of its own: every error line is new but exit noise and a line older than the night');
  assert.deepEqual(sharedErrors([lab], { isBase }).map((e) => e.line), ['ERROR: old shader'], 'and that old line is listed as the base\'s');
  assert.deepEqual(compare([{ ...lab, based: true }], { isBase })['lab@on'].newErrors, [], 'a run narrowed with --arms=on has no base and claims nothing');
});

test('sharedErrors: an error line the night-off arm prints is the base\'s, unless a lane of the night wrote the line: then it is not gated and the smoke fails', () => {
  const line = 'ERROR: Parent node is busy setting up children, `add_child()` failed.';
  const leak = 'ERROR: 121 resources still in use at exit (run with --verbose for details).';
  const mk = (id, arm, errors, at) => ({ id, arm, key: `${id}@${arm}`, state: 'ok', errors, errorAt: Object.fromEntries(errors.map((e) => [e, at])), warnings: [], hitches: null, title: id, status: 0, seconds: 1, scriptErrors: 0, command: 'c', log: 'l' });
  const results = [mk('city', 'off', [line, leak], 'res://features/city/view/city_textures.gd:69'), mk('city', 'on', [line, leak], 'res://features/city/view/city_textures.gd:69'), mk('menu', 'on', ['ERROR: only on'], null)];
  const shared = sharedErrors(results);
  assert.deepEqual(shared, [{ line, at: 'res://features/city/view/city_textures.gd:69', runs: ['city@off', 'city@on'] }]);
  const diff = compare(results);
  const base = verdict(results.slice(0, 2), diff, shared.map((e) => ({ ...e, owner: ownerOf(e.at, { owners: CFG.owners, blame: () => 'n15 item 6: no worker-thread texture decode' }) })));
  assert.deepEqual([base.ok, base.line], [true, 'smoke: PASS: 2 run(s), 0 failed (0 only with the night on), 0 with a frame-time outlier against the base, 1 error line(s) the base prints too']);
  const lane = shared.map((e) => ({ ...e, owner: ownerOf(e.at, { owners: CFG.owners, blame: () => 'n39(gfx): the road is drawn' }) }));
  const v = verdict(results.slice(0, 2), diff, lane);
  assert.deepEqual([v.ok, v.line], [false, 'smoke: FAIL: 2 run(s), 0 failed (0 only with the night on), 0 with a frame-time outlier against the base, 1 error line(s) of the night printed with the night OFF (gfx)']);
  const text = report({ results: results.slice(0, 2), diff, shared: lane, head: { when: 'w', tree: 't', branch: 'b', sha: 's', display: 'd', frames: 1, seconds: 1 } });
  assert.match(text, /## Error lines printed with the night off too\n\n.*\n\n- `ERROR: Parent node is busy setting up children, 'add_child\(\)' failed\.` at `res:\/\/features\/city\/view\/city_textures\.gd:69`: \*\*NOT GATED, gfx\*\* \(the line's last commit: n39\(gfx\): the road is drawn\); in 2 run\(s\): city@off, city@on\n/);
});

test('ownerOf: the lane of the commit that last wrote the line, else the folder\'s lane, else the base', () => {
  const owners = CFG.owners;
  assert.deepEqual(location('res://features/fx/impact/a.gd:47'), { file: 'project/features/fx/impact/a.gd', line: 47 });
  const blamed = ownerOf('res://features/combat/fighter.gd:12', { owners, blame: () => 'n39(rivet): the parry snap reads the single window' });
  assert.equal(blamed.lane, 'rivet');
  assert.equal(ownerOf('res://features/combat/fighter.gd:12', { owners, blame: () => 'Merge n39-squad: night n39, round 1' }).lane, 'squad');
  assert.equal(ownerOf('res://features/fx/impact/a.gd:47', { owners, blame: () => 'n33 fight: last kill hold' }).lane, 'impact');
  assert.equal(ownerOf('res://features/vehicles/car.gd:3', { owners }).lane, 'vehicles');
  assert.deepEqual([ownerOf('res://features/vehicles/car.gd:3', { owners }).older, ownerOf('res://features/fx/impact/a.gd:47', { owners, blame: () => 'n33 fight: last kill hold' }).older], [false, true], 'only a commit git names makes a line older than the night');
  assert.equal(ownerOf('res://boot/main.gd:3', { owners, blame: () => 'd9: boot' }).lane, 'base');
  assert.equal(ownerOf(null, { owners }).lane, null);
});

test('verdict and report: the failing run with its first line, location, owner and log; a new error line fails a green run', () => {
  const results = [
    { id: 'gauntlet', arm: 'off', key: 'gauntlet@off', title: 'The gauntlet', state: 'ok', status: 0, seconds: 12, scriptErrors: 0, errors: [], warnings: [], hitches: null, command: 'godot g', log: 'g-off.log' },
    { id: 'gauntlet', arm: 'on', key: 'gauntlet@on', title: 'The gauntlet', state: 'SCRIPT ERROR', status: -1, seconds: 9, scriptErrors: 1, errors: [], warnings: [], hitches: null, command: 'godot g --n39=on', log: 'g-on.log',
      first: 'SCRIPT ERROR: Invalid call', at: 'res://features/combat/squad/slots.gd:88', owner: { lane: 'squad', how: 'its folder' } },
    { id: 'arena:king', arm: 'off', key: 'arena:king@off', title: 'The arena (king)', state: 'ok', status: 0, seconds: 16, scriptErrors: 0, errors: [], warnings: [], hitches: { settled: 0, worst: null, count: 2 }, command: 'godot a', log: 'a-off.log' },
    { id: 'arena:king', arm: 'on', key: 'arena:king@on', title: 'The arena (king)', state: 'ok', status: 0, seconds: 16, scriptErrors: 0, errors: ['ERROR: Condition "!samplers" is true.'], errorAt: { 'ERROR: Condition "!samplers" is true.': 'res://features/combat/kills/kill_char_fx.gd:189' },
      warnings: [], hitches: { settled: 2, foreign: 3, worst: { ms: 34.2, frame: 128, tick: 128, cause: 'script' }, count: 9 }, command: 'godot a --n39=on', log: 'a-on.log' },
  ];
  const diff = compare(results);
  assert.deepEqual(adoptNewErrors(results, diff).map((r) => [r.key, r.at]), [['arena:king@on', 'res://features/combat/kills/kill_char_fx.gd:189']]);
  const v = verdict(results, diff);
  assert.equal(v.ok, false);
  assert.match(v.line, /^smoke: FAIL: 4 run\(s\), 2 failed \(2 only with the night on\), 0 with a frame-time outlier against the base; first: gauntlet@on SCRIPT ERROR at res:\/\/features\/combat\/squad\/slots\.gd:88 \(squad\)$/);
  const text = report({ results, diff, head: { when: '02:00', tree: 't', branch: 'b', sha: 'abc', display: 'HEADLESS', frames: 600, seconds: 99 }, covers: ['gauntlet: steps inside _ready'] });
  assert.match(text, /### gauntlet@on: SCRIPT ERROR\n\n- mode: The gauntlet\n- line: `godot g --n39=on`\n- first error: `SCRIPT ERROR: Invalid call`\n- where: `res:\/\/features\/combat\/squad\/slots\.gd:88`\n- owner: \*\*squad\*\* \(its folder\)\n- log: `g-on\.log`/);
  assert.match(text, /### arena:king@on: NEW ERROR LINE/);
  assert.match(text, /\| arena:king@on \| ok \| 0 \| 16 \| 0 \| 1 \| 0 \| 2 over 25 ms, worst 34 ms \(tick 128, script\); \+3 by the compositor or the machine \|/);
  assert.match(text, /\| gauntlet@off \| ok \| 0 \| 12 \| 0 \| 0 \| 0 \| none logged \|/);
  const green = verdict(results.slice(0, 1), compare(results.slice(0, 1)));
  assert.deepEqual([green.ok, green.line], [true, 'smoke: PASS: 1 run(s), 0 failed (0 only with the night on), 0 with a frame-time outlier against the base']);
});

test('the CLI: one Godot per planned run, logs and smoke.json written, the report, one verdict line, exit 1 on a failure', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const calls = [];
  const runner = async (args, opts) => {
    calls.push({ args, opts });
    const on = args.includes(ON);
    const hitch = args.find((a) => a.startsWith('--hitch-log='))?.slice(12);
    writeFileSync(hitch, `{"kind":"session"}\n{"frame":200,"tick":200,"wall_ms":${on ? 130 : 30},"cause":"script"}\n`);
    return run(on && args.includes('--boss=king') ? `${CLEAN}SCRIPT ERROR: Invalid call. Nonexistent function 'reel'.\n   at: KingDuel.step (res://features/bosses/king/king_duel.gd:5)\n` : CLEAN, 0);
  };
  const log = say();
  const code = await main(['--only=arena:king,test_menu', '--frames=90', `--out=${join(dir, 'out')}`, `--report=${join(dir, 'smoke.md')}`], { ...log, runner });
  assert.equal(code, 1, log.lines.join('\n'));
  assert.equal(calls.length, 5, 'test_menu x3 arms, arena:king off and on');
  assert.ok(calls.every((c) => c.opts.headless === true && c.opts.cwd === ROOT && c.opts.timeoutMs === CFG.timeout_s * 1000));
  const king = calls.find((c) => c.args.includes('--boss=king') && c.args.includes(ON)).args;
  assert.deepEqual(king.slice(0, 5), ['--fixed-fps', '60', '--quit-after', '90', 'res://dev/arena/arena.tscn']);
  assert.ok(king.includes('--bot=boss') && king.includes('--stance=on'));
  assert.match(log.lines.at(-1), /^smoke: FAIL: 5 run\(s\), 1 failed \(1 only with the night on\), 3 with a frame-time outlier against the base; first: arena:king@on SCRIPT ERROR at res:\/\/features\/bosses\/king\/king_duel\.gd:5 \(\w+\)$/);
  const saved = JSON.parse(readFileSync(join(dir, 'out', 'smoke.json'), 'utf8'));
  assert.equal(saved.results.length, 5);
  assert.ok(existsSync(join(dir, 'out', 'arena_king_on.log')));
  assert.match(readFileSync(join(dir, 'smoke.md'), 'utf8'), /## What failed\n\n### arena:king@on: SCRIPT ERROR/);
  assert.match(readFileSync(join(dir, 'smoke.md'), 'utf8'), /## Frame-time outliers against the base/);
});

test('the CLI: --list launches nothing; --windowed opens on the second screen; a bad flag and an unknown id are usage', async () => {
  const log = say();
  const none = async () => { throw new Error('launched'); };
  assert.equal(await main(['--list', '--only=gauntlet'], { ...log, runner: none }), 0);
  assert.match(log.lines[0], /^gauntlet@off\s+res:\/\/dev\/gauntlet\/gauntlet\.tscn -- --bot=average --waves=1 --seed=1 --n44=on --n45=off$/);
  assert.match(log.lines.at(-1), /^smoke: 4 run\(s\) planned, nothing launched$/);
  assert.match(log.lines[3], /^gauntlet@on\+rain\s+res:\/\/dev\/gauntlet\/gauntlet\.tscn -- --bot=average --waves=1 --seed=1 --n45=on --sky-n39=rain$/, 'the sky the umbrella does not turn on');
  assert.equal(await main(['--only=no_such_mode'], { ...say(), runner: none }), 2);
  assert.equal(await main(['--arms=sideways'], { ...say(), runner: none }), 2);
  assert.equal(await main(['--tree=x', '--rev=y'], { ...say(), runner: none }), 2);
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  const calls = [];
  try {
    await main(['--only=test_menu', '--arms=on', '--windowed', `--out=${dir}`], { ...say(), runner: async (args, opts) => { calls.push({ args, opts }); return run(CLEAN); } });
  } finally { rmSync(dir, { recursive: true, force: true }); }
  assert.deepEqual([calls[0].args.slice(0, 2), calls[0].opts.headless], [['--position', '0,1440'], false]);
});

test('the CLI: --both is the headless pass then the windowed one on the same tree, one report, a last line for the two', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const calls = [];
  const runner = async (args, opts) => { calls.push({ headless: opts.headless, frames: args[args.indexOf('--quit-after') + 1], rain: args.includes('--sky-n39=rain'), stance: args.includes('--stance=on') }); return run(opts.headless ? CLEAN : `${CLEAN}SCRIPT ERROR: boom\n   at: f (res://core/render/street_wear.gd:9)\n`); };
  const log = say();
  const code = await main(['--both', '--only=quest1', `--out=${dir}`, `--report=${join(dir, 'both.md')}`], { ...log, runner });
  assert.equal(code, 1);
  assert.deepEqual(calls.filter((c) => c.headless).map((c) => [c.frames, c.rain, c.stance]), [['600', false, false], ['600', false, false], ['600', false, true], ['600', true, false]], 'headless: every arm of the mode');
  assert.deepEqual(calls.filter((c) => !c.headless).map((c) => [c.frames, c.rain, c.stance]), [['900', false, false], ['900', false, false], ['900', true, false]], 'windowed: off, on and the rain, longer');
  const text = readFileSync(join(dir, 'both.md'), 'utf8');
  assert.equal(text.match(/^# Smoke /gm).length, 2);
  assert.ok(existsSync(join(dir, 'headless', 'smoke.json')) && existsSync(join(dir, 'windowed', 'quest1_on_rain.log')));
  assert.match(log.lines.at(-1), /^smoke: FAIL: both passes: headless PASS, windowed FAIL; 3 run\(s\), 3 failed \(0 only with the night on\), .* first: quest1@off SCRIPT ERROR at res:\/\/core\/render\/street_wear\.gd:9 \(gfx\)$/);
  const green = say();
  assert.equal(await main(['--both', '--only=test_menu', `--out=${join(dir, 'g')}`], { ...green, runner: async () => run(CLEAN) }), 0);
  assert.equal(green.lines.at(-1), 'smoke: PASS: both passes: headless PASS, windowed PASS');
  assert.equal(await main(['--both', '--windowed'], { ...say(), runner }), 2);
});

test('the CLI: --soak plays the fights on, windowed, the night on: 5400 frames, five waves, no off arm', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const calls = [];
  const runner = async (args, opts) => { calls.push({ args, opts }); return run(args.includes('--boss=king') ? `${CLEAN}ERROR: Condition "!x" is true.\n   at: f (res://features/bosses/king/king_phase.gd:9)\n` : CLEAN); };
  const log = say();
  const code = await main(['--soak', '--only=gauntlet,arena:king', `--out=${dir}`, `--report=${join(dir, 'soak.md')}`], { ...log, runner });
  assert.equal(calls.length, 2, 'one run a case: the night on');
  assert.ok(calls.every((c) => c.opts.headless === false && c.opts.timeoutMs === CFG.soak.timeout_s * 1000 && c.args.includes(ON)));
  const gauntlet = calls.find((c) => c.args.some((a) => a.includes('gauntlet.tscn'))).args;
  assert.ok(gauntlet.includes('--waves=5') && !gauntlet.includes('--waves=1'));
  assert.equal(gauntlet[gauntlet.indexOf('--quit-after') + 1], String(CFG.soak.frames));
  assert.equal(code, 1, 'with no off arm an error line on a file with no older commit is the night\'s');
  assert.match(log.lines.at(-1), /^smoke: FAIL: 2 run\(s\), 1 failed \(1 only with the night on\), .*first: arena:king@on NEW ERROR at res:\/\/features\/bosses\/king\/king_phase\.gd:9/);
  const soakMd = readFileSync(join(dir, 'soak.md'), 'utf8');
  assert.match(soakMd, /SOAK: WINDOWED, the night on/);
  assert.match(soakMd, /- the screens: off for idle since 2026-12-14 00:35:56 UTC \(stub\)\n- presentation: not throttled/, 'a windowed pass says what the screens did');
  const all = say();
  assert.equal(await main(['--soak', '--list'], { ...all, runner }), 0);
  assert.ok(all.lines.some((l) => /^arena:torque@on /.test(l)) && !all.lines.some((l) => /^(test_menu|range|game)@/.test(l)) && !all.lines.some((l) => /@off /.test(l)), all.lines.join('\n'));
  assert.equal(await main(['--soak', '--windowed'], { ...say(), runner }), 2);
  const three = say();
  const seen = [];
  assert.equal(await main(['--both', '--soak', '--only=quest1', `--out=${join(dir, 'three')}`], { ...three, runner: async (args, opts) => { seen.push([opts.headless, args[args.indexOf('--quit-after') + 1]]); return run(CLEAN); } }), 0);
  assert.deepEqual(seen.map((x) => x.join(' ')), ['true 600', 'true 600', 'true 600', 'true 600', 'false 900', 'false 900', 'false 900', 'false 5400'], 'headless every arm, windowed three arms, then the soak');
  assert.equal(three.lines.at(-1), 'smoke: PASS: all three passes: headless PASS, windowed PASS, soak PASS');
});

test('the CLI: --again judges a saved run again from its files and launches nothing', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const runner = async (args) => { writeFileSync(args.find((a) => a.startsWith('--hitch-log=')).slice(12), `{"frame":300,"tick":300,"wall_ms":${args.includes(ON) ? 190 : 30},"cause":"present"}\n`); return run(CLEAN); };
  const first = say();
  assert.equal(await main(['--only=test_menu', '--arms=off,on', `--out=${dir}`], { ...first, runner }), 0);
  assert.match(first.lines.at(-1), /0 with a frame-time outlier against the base$/, 'a frame the compositor held is not the night\'s');
  writeFileSync(join(dir, 'test_menu_on.hitches.jsonl'), '{"frame":300,"tick":300,"wall_ms":190,"cause":"script"}\n');
  const second = say();
  assert.equal(await main([`--again=${dir}`, `--report=${join(dir, 'again.md')}`], { ...second, runner: async () => { throw new Error('launched'); } }), 0);
  assert.match(second.lines.at(-1), /^smoke: PASS: 2 run\(s\), 0 failed \(0 only with the night on\), 1 with a frame-time outlier against the base$/);
  assert.match(readFileSync(join(dir, 'again.md'), 'utf8'), /- test_menu@on: 1 over 25 ms, worst 190 ms \(tick 300, script\); the base: 0 over 25 ms; \+1 by the compositor or the machine/);
  assert.equal(await main([`--again=${join(dir, 'nowhere')}`], { ...say() }), 2);
});

test('the CLI: --append puts a second pass under the first in one report', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const runner = async () => run(CLEAN);
  const file = join(dir, 'smoke.md');
  await main(['--only=test_menu', '--arms=on', `--out=${join(dir, 'a')}`, `--report=${file}`], { ...say(), runner });
  await main(['--only=test_menu', '--arms=on', '--windowed', `--out=${join(dir, 'b')}`, `--report=${file}`, '--append'], { ...say(), runner });
  const text = readFileSync(file, 'utf8');
  assert.equal(text.match(/^# Smoke /gm).length, 2);
  assert.ok(text.indexOf('HEADLESS') < text.indexOf('WINDOWED'));
});

const git = (cwd, ...args) => execFileSync('git', ['-C', cwd, ...args], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] }).trim();
const put = (root, rel, text, msg) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); if (msg) { git(root, 'add', rel); git(root, 'commit', '-q', '-m', msg); } };

test('--night: every lane\'s committed head merged onto int in a throwaway worktree; a conflicting lane is left out and named; all of it is removed', (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const root = join(dir, 'gtai');
  mkdirSync(root);
  git(root, 'init', '-q', '-b', 'main');
  git(root, 'config', 'user.email', 't@t'); git(root, 'config', 'user.name', 't'); git(root, 'config', 'commit.gpgsign', 'false');
  put(root, 'project/project.godot', '', 'base');
  git(root, 'worktree', 'add', '-q', '-b', 'int-n5', join(dir, 'n5-int'));
  for (const [lane, folder, file, text] of [['gfx', 'n5-gfx', 'project/same.gd', 'gfx'], ['squad', 'n4-krump', 'project/same.gd', 'squad'], ['tooling', 'n5-tooling', 'tools/t.mjs', 't']]) {
    git(root, 'worktree', 'add', '-q', '-b', `n5-${lane}`, join(dir, folder));
    put(join(dir, folder), file, text, `n5(${lane}): ${file}`);
  }
  put(join(dir, 'n5-gfx'), 'project/wip.gd', 'not committed');
  const copies = [];
  const m = mergedTree({ night: 'n5', root, tmp: dir, pid: 7, copy: (donors, tree) => copies.push([donors.length, tree]), donors: () => ['a', 'b'] });
  assert.equal(m.error, undefined);
  assert.equal(m.branch, 'rehearse-n5-smoke7');
  assert.ok(existsSync(join(m.tree, 'tools/t.mjs')) && readFileSync(join(m.tree, 'project/same.gd'), 'utf8') === 'gfx', 'tooling and gfx are in; squad conflicts with gfx and is out');
  assert.deepEqual(copies, [[2, m.tree]], 'the runtime (DLLs, bake, import cache) is copied in');
  assert.match(m.covers[0], /^what the merge would produce now: int-n5 \([0-9a-f]+\) \+ the committed heads of tooling [0-9a-f]+, gfx [0-9a-f]+, merged in a throwaway worktree; int-n5 itself was not touched$/);
  assert.match(m.covers[1], /^LEFT OUT, the lane conflicts with the ones before it: n5-squad \(on project\/same\.gd\)$/);
  assert.equal(m.covers[2], 'not in this run (uncommitted in the lane\'s worktree): gfx 1 file(s)');
  assert.equal(git(root, 'rev-parse', 'int-n5'), git(root, 'rev-parse', 'main'), 'the integration branch did not move');
  m.remove();
  assert.equal(existsSync(m.tree), false);
  assert.equal(git(root, 'branch', '--list', 'rehearse-*'), '');
  assert.match(mergedTree({ night: 'n6', root, tmp: dir }).error, /^no worktree is on a n6-\* branch$/);
});

test('the CLI: --night runs the merged tree, says what it covers in the report, and removes it also when a run fails', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  let removed = 0;
  const merged = ({ night }) => ({ tree: ROOT, branch: 'b', covers: [`what the merge would produce now: int-${night} (abc) + the committed heads of gfx def`], remove: () => { removed += 1; } });
  const seen = [];
  const log = say();
  const code = await main(['--night=n5', '--only=test_menu', '--arms=on', `--out=${join(dir, 'o')}`, `--report=${join(dir, 'r.md')}`], { ...log, merged, runner: async (args, opts) => { seen.push(opts.cwd); return run('SCRIPT ERROR: boom\n   at: f (res://boot/main.gd:1)\n', -1, { stopped: 'x' }); } });
  assert.deepEqual([code, removed, seen], [1, 1, [ROOT]]);
  assert.match(readFileSync(join(dir, 'r.md'), 'utf8'), /\n- what the merge would produce now: int-n5 \(abc\) \+ the committed heads of gfx def\n/);
  assert.equal(await main(['--night=n5', '--only=test_menu'], { ...say(), merged: () => ({ error: 'no worktree is on a n5-* branch' }) }), 2);
  assert.equal(await main(['--night=n5', '--rev=main'], { ...say(), merged }), 2);
});

test('the CLI: --gates runs the unit and scenario gates on the merged tree after the smoke and adds their verdicts to the report', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  let removed = 0;
  const merged = () => ({ tree: ROOT, branch: 'b', covers: ['what the merge would produce now'], remove: () => { removed += 1; } });
  const ran = [];
  const node = (cwd, args) => { ran.push([cwd, args[0]]); return args[0].includes('run_unit')
    ? { status: 1, out: 'unit-tests: 1 failing (6790 passed, 1 failed, 4 skipped)\n  FAIL res://tests/unit/test_soul_answer.gd:31 test_perfect_window - expected 12, got 4\n' }
    : { status: 0, out: 'scenario-tests: 67 passed (headless)\n' }; };
  const log = say();
  const file = join(dir, 'r.md');
  const code = await main(['--night=n5', '--gates', '--only=test_menu', '--arms=on', `--out=${join(dir, 'o')}`, `--report=${file}`], { ...log, merged, node, runner: async () => run(CLEAN) });
  assert.deepEqual([code, removed], [1, 1], 'the smoke was green, the unit gate was not');
  assert.deepEqual(ran, [[ROOT, 'tools/tests/run_unit.mjs'], [ROOT, 'tools/tests/run_scenarios.mjs']], 'both gates, one after the other, in the merged tree');
  assert.ok(log.lines.some((l) => /^smoke: gate unit: RED in \d+ s: unit-tests: 1 failing \(6790 passed, 1 failed, 4 skipped\)$/.test(l)), log.lines.join('\n'));
  assert.ok(log.lines.some((l) => /^smoke: gate scenarios: green in \d+ s: scenario-tests: 67 passed \(headless\)$/.test(l)));
  const text = readFileSync(file, 'utf8');
  assert.match(text, /# The merge's gates, early, on the same merged tree\n\n- \*\*unit: RED\*\* \(\d+ s\): `unit-tests: 1 failing \(6790 passed, 1 failed, 4 skipped\)`\n  - `FAIL res:\/\/tests\/unit\/test_soul_answer\.gd:31 test_perfect_window - expected 12, got 4`\n- \*\*scenarios: green\*\*/);
  assert.equal(await main(['--gates', '--only=test_menu'], { ...say(), merged, node }), 2, '--gates needs --night');
});

test('forNight: the arms name the night the table (or --night) gives, and nothing else moves', () => {
  const cfg = { night: 'n40', arms: { off: ['--n39=on', '--{night}=off'], on: ['--{night}=on'] }, frames: 600 };
  assert.deepEqual(forNight(cfg).arms, { off: ['--n39=on', '--n40=off'], on: ['--n40=on'] });
  assert.deepEqual(forNight(cfg, 'n41').arms.on, ['--n41=on']);
  assert.equal(forNight(cfg, 'n41').night, 'n41');
  assert.equal(forNight(cfg).frames, 600);
  assert.deepEqual(cfg.arms.on, ['--{night}=on'], 'the table read is not changed');
  assert.ok(Object.values(CFG.arms).flat().every((f) => !f.includes('{')), 'the real table resolves every arm');
});

test('presentLine: a windowed pass names the runs where one settled frame in ten waited on the compositor', () => {
  const r = (key, foreign) => ({ key, hitches: foreign === null ? null : { foreign, settled: 0, count: foreign } });
  assert.match(presentLine([r('a@on', 3), r('b@on', null)], 600, 120), /^presentation: not throttled/);
  const line = presentLine([r('king@on', 1774), r('gauntlet@on', 2)], 5400, 120);
  assert.match(line, /^presentation THROTTLED in 1 of 2 run\(s\): king@on 34 % of the settled frames/);
  assert.match(presentLine([r('a@on', 48)], 600, 120), /THROTTLED in 1 of 1/, 'the line is one in ten of the settled span');
});

test('screenState: Windows\' Kernel-Power 566 line as the screens\' state, and unknown when it cannot be read', () => {
  assert.deepEqual(parseState('2026-12-13T19:39:07.1234567Z|1|12\r\n'), { state: 'off', since: '2026-12-13T19:39:07.1234567Z', reason: 12, second: null, line: 'the screens: off for idle since 2026-12-13 19:39:07 UTC (Windows\' Kernel-Power 566)' });
  assert.match(parseState('2026-12-13T19:39:07Z|1|12|0,1440,1920x1080;0,0,3440x1440').line, /; 2 screen\(s\) on the desktop, the second one \(0,1440\) among them$/);
  const gone = parseState('2026-12-13T19:39:07Z|1|12|0,0,3440x1440');
  assert.equal(gone.second, false);
  assert.match(gone.line, /NONE at 0,1440/);
  assert.equal(parseState('2026-12-13T22:12:41Z|0|31').state, 'on');
  assert.equal(parseState('').state, null);
  assert.equal(parseState('x|7|1').state, null);
  assert.equal(screenState({ run: () => { throw new Error('no powershell'); } }).state, null);
});

test('the CLI: --quick is the close\'s pair: headless on off and on only, then the four windowed cases short', async (t) => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-smoke-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const calls = [];
  const runner = async (args, opts) => { calls.push({ headless: opts.headless, frames: args[args.indexOf('--quit-after') + 1], args }); return run(CLEAN); };
  const log = say();
  assert.equal(await main(['--quick', '--no-dev', `--out=${dir}`], { ...log, runner }), 0, log.lines.join('\n'));
  const headless = calls.filter((c) => c.headless);
  const windowed = calls.filter((c) => !c.headless);
  assert.ok(headless.length > 0 && headless.every((c) => !c.args.includes('--stance=on') || c.args.includes('--boss-brain=on')), 'no on+stance arm');
  assert.ok(headless.every((c) => !c.args.includes('--sky-n39=rain')), 'no rain arm');
  const bosses = windowed.filter((c) => c.frames === String(CFG.quick.bosses.frames));
  const short = windowed.filter((c) => c.frames === String(CFG.quick.windowed.frames));
  assert.equal(short.length, CFG.quick.windowed.only.length * 2, 'the four cases, off and on');
  assert.equal(bosses.length, 5, 'then each boss longer, the night on');
  assert.ok(bosses.every((c) => c.args.includes('--n45=on') && c.args.some((x) => x.startsWith('--boss='))));
  assert.match(log.lines.at(-1), /^smoke: PASS: quick, both passes: headless PASS, windowed PASS, bosses PASS/);
  assert.equal(await main(['--quick', '--both'], { ...say(), runner }), 2);
});

test('judge: the machine\'s missing audio device is not the build\'s error line (n40 soak: 12 runs of 12 with the screens asleep)', () => {
  const out = `${CLEAN}ERROR: Condition "hr != ((HRESULT)0x00000000)" is true. Returning: ERR_CANT_OPEN\n   at: audio_device_init (drivers/wasapi/audio_driver_wasapi.cpp:275)\nERROR: WASAPI: init_output_device error.\n   at: init (drivers/wasapi/audio_driver_wasapi.cpp:600)\nWARNING: All audio drivers failed, falling back to the dummy driver.\n   at: initialize (servers/audio/audio_server.cpp:258)\nERROR: Condition "hr != ((HRESULT)0x00000000)" is true.\n   at: f (res://features/x.gd:3)\n`;
  const j = judge(run(out));
  assert.equal(j.machine.length, 3);
  assert.ok(!j.warnings.some((l) => /audio drivers/.test(l)));
  assert.deepEqual(j.errors.filter((l) => !/at exit/.test(l)), ['ERROR: Condition "hr != ((HRESULT)0x00000000)" is true.'], 'a line of the build is still an error');
  assert.match(machineNote([{ machine: j.machine }, { machine: [] }]), /^the machine: no audio output device in 1 of 2 run\(s\)/);
  assert.equal(machineNote([{ machine: [] }]), null);
});

test('compare: an exit leak report only the on arm prints is not a new error (it would fail the close)', () => {
  const r = (arm, errors) => ({ id: 'game', arm, key: `game@${arm}`, based: true, errors, warnings: [], hitches: null });
  const d = compare([r('off', []), r('on', ['ERROR: 158 resources still in use at exit (run with --verbose for details).', 'ERROR: real'])]);
  assert.deepEqual(d['game@on'].newErrors, ['ERROR: real']);
});
