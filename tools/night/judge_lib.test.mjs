// The judge's pure parts: the diff, ownership, the smells, the guard list, the pairs of takes.
import assert from 'node:assert/strict';
import test from 'node:test';
import { bare, guardMissing, outside, ownsOf, parseDiff, questFiles, smellsOf, tunedNumbers, workIn } from './judge_lib.mjs';
import { pairsOf, timesOf } from './judge.mjs';

const added = (file, text) => ({ file, lines: text.split('\n').map((t, i) => ({ n: i + 1, text: t })) });
const whats = (file, text, before = '') => smellsOf(added(file, text), before, text).map((s) => `${s.line} ${s.what}`);

test('a diff gives each file its line numbers, and content that looks like a header stays content', () => {
  const d = parseDiff(['diff --git a/a.gd b/a.gd', '--- a/a.gd', '+++ b/a.gd', '@@ -3 +3,2 @@ func x', '-old', '+new', '+++ b/fake', 'diff --git a/b.gd b/b.gd', 'new file mode 100644', '--- /dev/null', '+++ b/b.gd', '@@ -0,0 +1 @@', '+one'].join('\n'));
  assert.deepEqual(d.map((f) => [f.file, f.added, f.removed, f.fresh ?? false]), [['a.gd', 2, 1, false], ['b.gd', 1, 0, true]]);
  assert.deepEqual(d[0].lines, [{ n: 3, text: 'new' }, { n: 4, text: '++ b/fake' }]);
});

test('outside: the lane\'s report, its flag row and new tests are nobody\'s; another lane\'s report is not', () => {
  const f = (file, fresh = false) => ({ file, fresh });
  const diff = [f('project/features/a/x.gd'), f('project/features/a/x.gd.uid'), f('docs/night/2026-12-30/n3-one/REPORT.md'), f('docs/night/2026-12-30/n3-two/REPORT.md'),
    f('project/data/tables/launch_flags.json'), f('project/tests/unit/test_new.gd', true), f('project/tests/unit/test_old.gd'), f('project/features/b/y.gd')];
  assert.deepEqual(outside(diff, ['project/features/a/'], 'n3-one'), ['docs/night/2026-12-30/n3-two/REPORT.md', 'project/tests/unit/test_old.gd', 'project/features/b/y.gd']);
  assert.deepEqual(outside([f('project/x/rivet_cut_a.gd')], ['*rivet_cut*.gd'], 'n3-one'), []);
});

test('the brief\'s Owns line: only its first sentence, braces as a star, prose ignored', () => {
  assert.deepEqual(ownsOf('x\n**Owns:** `project/a/{p55,p70}/`, new `cut*.gd`, `--x-n3`. `project/king/` is somebody else\'s.\n'), ['project/a/*/', '*cut*.gd']);
  assert.deepEqual(ownsOf('**Owns:** the police\'s own folders.'), []);
});

test('work inside an assert is named, asking is not, and the brackets may span lines', () => {
  assert.equal(workIn('is_instance_valid(x) and list.size() > 0 and Vector2(1, 2) != a'), null);
  assert.equal(workIn('a == b and c <= d and e != f'), null);
  assert.match(workIn('sig.connect(f) == OK'), /connect/);
  assert.equal(workIn('x = 3'), 'an assignment');
  assert.deepEqual(whats('project/a.gd', 'func a() -> void:\n\tassert(\n\t\tbytes.decompress(4) != null,\n\t\t"why ("\n\t)'), ['2 work inside assert: decompress()']);
});

test('print and global random are found; a method, a string and a comment are not', () => {
  assert.deepEqual(whats('project/a.gd', 'print("a")\nvar a: int = randi()\nlist.shuffle()'), ['1 print(', '2 global random: randi(', '3 global random: shuffle(']);
  assert.deepEqual(whats('project/a.gd', 'rng.randi()\nvar s: String = "print( # x"\n# randf()\nblueprint(1)'), []);
  assert.equal(bare('a("x # y") # z'), 'a("") ');
});

test('a function over 40 lines is named with its line, unless it was that long before', () => {
  const long = `var a: int = 0\nfunc big() -> void:\n${'\tpass\n'.repeat(41)}`;
  assert.deepEqual(whats('project/a.gd', long), ['2 func big: 42 lines']);
  assert.deepEqual(whats('project/a.gd', long, long), []);
});

test('changed numbers of health, damage and cooldown; a new row and other numbers are not', () => {
  const t = (rows) => JSON.stringify({ rows });
  const before = t([{ id: 'a', damage: 4, speed: 1, hp: 3 }, { id: 'b', cooldown_s: 1 }]);
  assert.deepEqual(tunedNumbers(before, t([{ id: 'new', damage: 9 }, { id: 'a', damage: 5, speed: 2, hp: 3 }, { id: 'b' }])), ['rows.a.damage 4 -> 5', 'rows.b.cooldown_s 1 -> gone']);
  assert.deepEqual(tunedNumbers('{', before), []);
});

test('the guard list: default-on sim rows named after a night, no older ones', () => {
  const row = (flag, extra = {}) => ({ flag, default: 'on', sim: true, ...extra });
  const rows = [row('--held-n3'), row('--lost-n3'), row('--draws-n3', { sim: false }), row('--off-n3', { default: 'off' }), row('--claw-graze')];
  assert.deepEqual(guardMissing(rows, '"--held-n3=off",'), ['--lost-n3']);
});

test('quest paths', () => {
  assert.deepEqual(questFiles(['project/quests/a.json', 'project/boot/quest1_x.gd', 'project/data/tables/dialogue.json', 'project/features/city/a.gd']).length, 3);
});

test('pairs: both ways of naming, also inside a name; the page copy goes, frames.json gives the order', () => {
  const r = pairsOf(['a_off.mp4', 'a_on.mp4', 'a_off_page.mp4', 'a_on_page.mp4', 'fight_before_8s.mp4', 'fight_after_8s.mp4', 's_on.jpg', 's_off.jpg', 'lone_on.mp4', 'button.png', 'frames.json'], ['fight_after_8s.mp4']);
  assert.deepEqual(r.pairs.map((p) => [p.name, p.off, p.on, p.film]), [['fight_8s', 'fight_before_8s.mp4', 'fight_after_8s.mp4', true], ['a', 'a_off.mp4', 'a_on.mp4', true], ['s', 's_off.jpg', 's_on.jpg', false]]);
  assert.deepEqual(r.single, ['lone_on.mp4']);
});

test('the times are the same on both sides and stay inside the shorter film', () => {
  const t = timesOf(6, 9, 12);
  assert.equal(t.length, 12);
  assert.ok(t[0] > 0 && t.at(-1) < 6);
});
