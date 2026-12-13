// The play page (n39): generated from the tree, and its one curated table is checked against the tree.
// Run: node --test tools/play/play.test.mjs
import assert from 'node:assert/strict';
import { existsSync, mkdtempSync, readFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import test from 'node:test';
import { ROOT } from '../lib/repo.mjs';
import { devEntries, eachValues, launchLine, main, parseArgs, playExe, problems, registry, render, tonight } from './play.mjs';

const say = () => { const lines = []; return { lines, out: (l) => lines.push(l), err: (l) => lines.push(l) }; };
const MODES = JSON.parse(readFileSync(join(ROOT, 'tools/play/modes.json'), 'utf8')).modes;

test('the guard: every mode of modes.json names a scene this tree has and flags its entry or the registry knows', () => {
  assert.deepEqual(problems(MODES, ROOT), []);
  const log = say();
  assert.equal(main(['--check'], { ...log, tree: ROOT }), 0);
  assert.match(log.lines[0], /^play: OK: \d+ modes of tools\/play\/modes\.json match this tree/);
});

test('a retired flag, a moved scene and an empty table are each named, and nothing is written', () => {
  const stale = problems([
    { id: 'gone', scene: 'res://dev/nowhere/nowhere.tscn', flags: [] },
    { id: 'typo', scene: 'res://dev/gauntlet/gauntlet.tscn', flags: ['--n39=on', '--no-such-flag-xyz=on'] },
    { id: 'empty', scene: 'res://dev/arena/arena.tscn', flags: [], each: { flag: '--boss', table: 'project/data/tables/bosses.json', key: 'bosses', has: 'no_such_key' } },
  ], ROOT);
  assert.equal(stale.length, 3, stale.join('\n'));
  assert.match(stale[0], /^gone: no scene res:\/\/dev\/nowhere\/nowhere\.tscn$/);
  assert.match(stale[1], /^typo: --no-such-flag-xyz=on is not a flag res:\/\/dev\/gauntlet\/gauntlet\.tscn or the registry knows/);
  assert.match(stale[2], /^empty: project\/data\/tables\/bosses\.json has no bosses row with no_such_key$/);
});

test('tonight: the off/on rows of the newest date; an umbrella row alone turns the night on, else every row does', () => {
  const rows = [{ flag: '--old', added: '2026-12-01', default: 'off', values: ['off', 'on'] },
    { flag: '--n9', added: '2026-12-12', default: 'off', values: ['off', 'on'], note: 'night n9 umbrella: everything' },
    { flag: '--lane-a', added: '2026-12-12', default: 'off', values: ['off', 'on'], note: 'a' },
    { flag: '--speed', added: '2026-12-12', default: '1', values: ['1', '2'] }];
  const t = tonight(rows);
  assert.deepEqual([t.date, t.rows.map((r) => r.flag), t.on], ['2026-12-12', ['--n9', '--lane-a'], ['--n9=on']]);
  assert.deepEqual(tonight(rows.filter((r) => r.flag !== '--n9')).on, ['--lane-a=on']);
  assert.deepEqual(t.choices.map((r) => r.flag), ['--speed'], 'a row of the night with other values is a choice, said apart');
  const page = render({ tree: ROOT, exe: 'godot', shell: 'bash', modes: [], rows, entries: [] }).page;
  assert.match(page, /Not switched on by any line above: add one to a line to try it\.\n\n\| flag \| lane \| what it does \|\n\|---\|---\|---\|\n\| `--speed=2` \(default `1`\) \|/);
  const mention = [...rows, { flag: '--lane-b', added: '2026-12-12', default: 'off', values: ['off', 'on'], note: 'lane b: on (an explicit off wins over the umbrella)' }];
  assert.deepEqual(tonight(mention).on, ['--n9=on'], 'a note that mentions the umbrella is not the umbrella');
  assert.deepEqual(tonight([]), { date: '', rows: [], choices: [], on: [] });
  const live = registry(ROOT);
  assert.ok(live.length > 100 && live.every((r) => r.status === 'live' && r.flag.startsWith('--')));
});

test('launch lines: PowerShell with the call operator, bash with forward slashes, the second screen, flags after --', () => {
  const at = { exe: 'C:\\g\\Godot.exe', project: 'C:\\k\\my game\\project', scene: 'res://dev/x.tscn' };
  assert.equal(launchLine({ ...at, flags: ['--boss=king', '--n39=on'], shell: 'powershell' }),
    '& "C:\\g\\Godot.exe" --path "C:\\k\\my game\\project" --position 0,1440 res://dev/x.tscn -- --boss=king --n39=on');
  assert.equal(launchLine({ ...at, project: 'C:\\k\\project', flags: [], shell: 'bash' }), '"C:/g/Godot.exe" --path C:\\k\\project --position 0,1440 res://dev/x.tscn');
  assert.equal(playExe('C:\\g\\Godot_v4_console.exe', () => true), 'C:\\g\\Godot_v4.exe');
  assert.equal(playExe('C:\\g\\Godot_v4_console.exe', () => false), 'C:\\g\\Godot_v4_console.exe');
  assert.equal(parseArgs(['--shell=fish']).error, 'play: bad argument --shell=fish');
  assert.deepEqual(parseArgs(['--with=--a=on,--b=2', '--all']).with, ['--a=on', '--b=2']);
});

test('render: one line per boss for a mode with `each`, the night\'s switch on every line, entries grouped by folder', () => {
  assert.deepEqual(eachValues(ROOT, MODES.find((m) => m.id === 'arena').each).includes('torque'), true);
  assert.equal(eachValues(ROOT, MODES.find((m) => m.id === 'arena').each).includes('king_gang'), false, 'a boss\'s helpers are not duels');
  const rows = [{ flag: '--n9', added: '2026-12-12', default: 'off', values: ['off', 'on'], note: 'umbrella | all', lane: 'n9' }];
  const entries = [{ entry: 'res://dev/gauntlet/gauntlet.tscn', flags: ['--seed', '--bot'], needsWindow: false }, { entry: 'res://dev/gauntlet/pick_stills.tscn', flags: [], needsWindow: true }];
  const r = render({ tree: ROOT, exe: 'godot', shell: 'bash', modes: MODES, rows, entries, extra: ['--seed=7'], head: 'HEAD LINE' });
  const bosses = r.modes.filter((l) => /arena\.tscn -- --boss=/.test(l));
  assert.ok(bosses.length >= 5, 'a line per boss');
  assert.ok(bosses.every((l) => l.endsWith('--boss-brain=on --duel-kit=on --stance=on --n9=on --seed=7')), bosses[0]);
  assert.ok(r.modes.includes('HEAD LINE'));
  assert.match(r.page, /\| `--n9=on` \| n9 \| umbrella \/ all \|/);
  assert.match(r.page, /## Dev entries \(2\)/);
  assert.match(r.page, /\*\*gauntlet\*\*\n\n- `node tools\/dev\/run\.mjs res:\/\/dev\/gauntlet\/gauntlet\.tscn` flags: `--seed --bot`\n- `node tools\/dev\/run\.mjs res:\/\/dev\/gauntlet\/pick_stills\.tscn --windowed`\n/);
  assert.ok(!r.modes.some((l) => /Dev entries/.test(l)), 'the terminal gets the modes only');
});

test('main: writes the page from the real tree (every declared dev entry is on it), prints the modes and one verdict; bad flags are usage', () => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-test-play-'));
  try {
    const out = join(dir, 'PLAY.md');
    const log = say();
    assert.equal(main([`--out=${out}`, '--shell=bash'], { ...log, tree: ROOT, godot: () => ({ ok: true, bin: 'C:\\g\\Godot_console.exe' }), now: new Date('2026-12-12T22:00:00Z') }), 0);
    const page = readFileSync(out, 'utf8');
    const entries = devEntries(ROOT);
    assert.ok(entries.length > 50 && entries.some((e) => e.entry === 'res://dev/gauntlet/gauntlet.tscn' && e.flags.includes('--waves')));
    for (const e of entries) assert.ok(page.includes(`node tools/dev/run.mjs ${e.entry}`), e.entry);
    assert.match(page, /generated 2026-12-12 22:00 UTC/);
    assert.match(page, /"C:\/g\/Godot_console\.exe" --path .* --position 0,1440 res:\/\/boot\/quest1\.tscn/);
    assert.match(log.lines.at(-1), new RegExp(`^play: OK: ${MODES.length} modes, \\d+ switch\\(es\\) added \\d{4}-\\d\\d-\\d\\d, ${entries.length} dev entries; the page is `));
    const dry = say();
    const unwritten = join(dir, 'not-written.md');
    assert.equal(main([`--out=${unwritten}`, '--dry-run'], { ...dry, tree: ROOT, godot: () => ({ ok: true, bin: 'godot' }) }), 0);
    assert.equal(existsSync(unwritten), false, '--dry-run prints and writes nothing');
    assert.match(dry.lines.at(-1), /DRY RUN, the page would be .*not-written\.md$/);
    assert.ok(dry.lines.some((l) => /res:\/\/boot\/quest1\.tscn/.test(l)), 'the modes are still printed');
    assert.equal(main(['--nope'], say()), 2);
    assert.equal(existsSync(out), true);
  } finally { rmSync(dir, { recursive: true, force: true }); }
});
