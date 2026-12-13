// The main-script-autoload lint check (n39 round 2): an -s main script that names an autoload is refused.
// Run: node --test tools/lint/checks/main-script-autoload.test.mjs
import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { ROOT } from '../../lib/repo.mjs';
import { autoloads, check, codeOf, name, named } from './main-script-autoload.mjs';

const write = (root, rel, text) => { mkdirSync(dirname(join(root, rel)), { recursive: true }); writeFileSync(join(root, rel), text); };
const GODOT = '[application]\n\nconfig/name="x"\n\n[autoload]\n\nLog="*res://core/log/log.gd"\nLaunchArgs="*res://boot/launch_args.gd"\nData="*res://core/data/data.gd"\n\n[debug]\n\nx=1\n';

test('autoloads: the names of the [autoload] section, wherever it sits', () => {
  assert.deepEqual(autoloads(GODOT), ['Log', 'LaunchArgs', 'Data']);
  assert.deepEqual(autoloads('[application]\nconfig/name="x"\n[autoload]\nEvents="*res://e.gd"\n'), ['Events']);
  assert.deepEqual(autoloads('[application]\nLog="no"\n'), []);
});

test('codeOf: comments and string contents are not code', () => {
  assert.equal(codeOf('\tprinterr("uses LaunchArgs.has here") # and Log.info there'), '\tprinterr("") ');
  assert.equal(codeOf("var a: String = 'Data # x' + b"), "var a: String = '' + b");
  assert.equal(codeOf('var s: String = "a \\" Log.x"'), 'var s: String = ""');
});

test('named: an -s main script that calls an autoload, passes one along or reads its member is caught; names in comments, strings and its own members are not', () => {
  const names = ['Log', 'LaunchArgs', 'Data'];
  const script = ['extends SceneTree', '## LaunchArgs cannot be named here.', 'const Data: int = 3', 'var Log = 1', '', 'func _initialize() -> void:', '\tif not LaunchArgs.is_known("--x"):',
    '\t\tprinterr("Log.error is not for us")', '\tvar s: Node = build(Log)', '\tself.Data.x = 1', '\tvar LogBook: int = Data'].join('\n');
  assert.deepEqual(named(script, names), [{ line: 7, name: 'LaunchArgs' }, { line: 9, name: 'Log' }, { line: 11, name: 'Data' }]);
  assert.deepEqual(named('extends Node\nfunc f() -> void:\n\tLog.info("a", "b")\n', names), [], 'a scene script sees the autoloads');
  assert.deepEqual(named('extends MainLoop\nfunc f() -> void:\n\tLog.info("a", "b")\n', names), [{ line: 3, name: 'Log' }]);
  assert.deepEqual(named(script, []), []);
});

test('check: one line a hit with the file, the line and the way out; addons and a tree with no project are left alone', () => {
  const root = mkdtempSync(join(tmpdir(), 'gtai-test-mainscript-'));
  try {
    assert.deepEqual(check({ scope: null, root }), { name, ok: true, issues: [], warnings: [] });
    write(root, 'project/project.godot', GODOT);
    write(root, 'project/dev/frames/clip.gd', 'extends SceneTree\n\nfunc _initialize() -> void:\n\tif LaunchArgs.has("--x"):\n\t\tquit(2)\n');
    write(root, 'project/dev/frames/clip_rec.gd', 'extends Node\n\nfunc _ready() -> void:\n\tLog.info("clip", "the working script may")\n');
    write(root, 'project/addons/gut/cli.gd', 'extends SceneTree\n\nfunc _init() -> void:\n\tLog.info("a", "b")\n');
    write(root, 'tools/canary.gd', 'extends SceneTree\n\nfunc _init() -> void:\n\tquit(Data.rows)\n');
    const r = check({ scope: null, root });
    assert.equal(r.ok, false);
    assert.deepEqual(r.issues.map((i) => i.split(': an -s main script names the autoload ')[0]), ['project/dev/frames/clip.gd:4', 'tools/canary.gd:4']);
    assert.match(r.issues[0], /names the autoload LaunchArgs: it compiles before the autoloads exist \("Identifier not found"\); read the table \(DevFlagRows\.is_known\(\)\) or load the working script from _initialize/);
  } finally { rmSync(root, { recursive: true, force: true }); }
});

test('the guard: no -s main script of this tree names an autoload', () => {
  const r = check({ scope: null, root: ROOT });
  assert.deepEqual(r.issues, []);
});
