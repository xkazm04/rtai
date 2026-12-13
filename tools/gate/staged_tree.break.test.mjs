import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import {
  copyFileSync, existsSync, mkdirSync, mkdtempSync, readFileSync, readdirSync,
  realpathSync, rmSync, statSync, writeFileSync,
} from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, relative, sep } from 'node:path';
import test from 'node:test';
import { isInert } from '../evidence/scope.mjs';
import { withoutGitEnv } from '../lint/lint.mjs';
import { lintTarget, main } from './precommit.mjs';
import { changedLinks, discardExport, driftPaths, exportIndex, PARALLEL, PREFIX, removeExport, wanted } from './staged_tree.mjs';

const ok = (stdout = '') => ({ status: 0, stdout });
const inert = ['docs/nested/a.gd', 'evidence/a.json', 'JOURNAL.md', 'REPORT.md', 'ASSETS-REPLIES.md'];
const erase = (dir) => rmSync(dir, { recursive: true, force: true });
function put(dir, path, bytes = 'index\n') {
  mkdirSync(dirname(join(dir, path)), { recursive: true });
  writeFileSync(join(dir, path), bytes);
}

// Every real git call is confined to this newly created repo, even under hook GIT_* pollution.
// No commits or config writes are needed: the index alone is the subject of these tests.
function inRepo(body) {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-break-repo-'));
  try {
    const git = (args, extra = {}) => spawnSync('git', [
      '-C', dir, '-c', 'core.autocrlf=false', ...args,
    ], { encoding: 'utf8', windowsHide: true, env: { ...withoutGitEnv(), ...extra } });
    const run = (...args) => {
      const r = git(args);
      assert.equal(r.status, 0, `fixture git ${args[0]}: ${r.stderr || r.error || ''}`);
      return r.stdout;
    };
    const adapter = (extra = {}) => (cmd, args, options) => {
      assert.equal(cmd, 'git');
      assert.equal(options.cwd, dir, 'git must stay inside this test repo');
      return spawnSync('git', ['-C', dir, '-c', 'core.autocrlf=false', ...args], {
        ...options, env: { ...withoutGitEnv(), ...extra },
      });
    };
    run('init', '-q');
    put(dir, '.gitattributes', '* -text\n');
    run('add', '--', '.gitattributes');
    body({ dir, run, git, adapter });
  } finally { erase(dir); }
}

test('driftPaths lists edits, deletions, binary drift and nested untracked Unicode/spaced paths, excluding inert and ignored', () => {
  inRepo(({ dir, run, adapter }) => {
    const tracked = ['project/edit.gd', 'project/delete.gd', 'project/image.png', ...inert];
    for (const p of tracked) put(dir, p);
    put(dir, '.gitignore', 'ignored/\n*.ignored\n');
    run('add', '--', '.gitignore', ...tracked);
    for (const p of tracked) put(dir, p, 'different working bytes\n');
    rmSync(join(dir, 'project/delete.gd'));
    const untracked = ['new directory/deep/žluťoučký file.gd', 'loose file.mjs', 'AGENTS.md'];
    for (const p of [...untracked, 'ignored/deep/x.gd', 'x.ignored', 'docs/new.gd', 'evidence/new.json']) put(dir, p);
    assert.deepEqual(new Set(driftPaths(dir, adapter())), new Set([...tracked.filter((p) => !isInert(p)), ...untracked]));
  });
});

test('driftPaths returns an empty list for index-equal code despite inert and ignored working changes', () => {
  inRepo(({ dir, run, adapter }) => {
    put(dir, 'project/clean.gd');
    put(dir, '.gitignore', 'ignored/\n');
    run('add', '--', 'project/clean.gd', '.gitignore');
    for (const p of [...inert, 'ignored/untracked.gd']) put(dir, p);
    assert.deepEqual(driftPaths(dir, adapter()), []);
  });
});

for (const which of ['diff', 'ls-files']) {
  for (const failure of [{ status: 128, stdout: '' }, { status: null, error: new Error('spawn failed') }, { status: 0, stdout: null }]) {
    test(`driftPaths returns null rather than clean when ${which} fails with status ${failure.status} and stdout ${typeof failure.stdout}`, () => {
      const git = (_cmd, args) => args[0] === which ? failure : ok();
      assert.equal(driftPaths('/fake', git), null);
    });
  }
}

for (const flag of ['--assume-unchanged', '--skip-worktree']) {
  test(`driftPaths never claims index equality for changed content hidden by ${flag}`, () => {
    inRepo(({ dir, run, adapter }) => {
      put(dir, 'project/hidden.gd');
      run('add', '--', 'project/hidden.gd');
      run('update-index', flag, '--', 'project/hidden.gd');
      put(dir, 'project/hidden.gd', 'broken unstaged content\n');
      assert.deepEqual(driftPaths(dir, adapter()), ['project/hidden.gd']);
    });
  });
}

test('exportIndex exports all wanted staged bytes including Unicode, spaces, nested paths and binaries, omitting deleted, inert and untracked files', () => {
  inRepo(({ dir, run, adapter }) => {
    const keep = ['nested dir/žába file.gd', 'tools/deep/test.mjs', 'project/image.png.import', 'AGENTS.md'];
    const binary = [
      'png', 'jpg', 'jpeg', 'WEBP', 'exr', 'hdr', 'wav', 'ogg', 'mp3', 'glb', 'gltf',
      'blend', 'ttf', 'otf', 'dll', 'so', 'dylib', 'exe', 'pck', 'zip', 'mp4', 'log',
    ].map((ext) => `project/image.${ext}`);
    const tracked = [...keep, ...binary, ...inert, 'project/deleted.gd'];
    for (const p of tracked) put(dir, p, `staged ${p}\n`);
    run('add', '--', ...tracked);
    run('rm', '--cached', '--', 'project/deleted.gd');
    for (const p of keep) put(dir, p, 'unstaged replacement\n');
    put(dir, 'untracked/new.gd');
    let out;
    try {
      out = exportIndex(dir, adapter());
      assert.equal(realpathSync(dirname(out.dir)), realpathSync(tmpdir()));
      assert.ok(basename(out.dir).startsWith(PREFIX));
      assert.equal(out.count, keep.length + binary.length + 1); // also .gitattributes
      for (const p of keep) {
        assert.equal(wanted(p), true);
        assert.equal(readFileSync(join(out.dir, p), 'utf8'), `staged ${p}\n`);
      }
      for (const p of binary) assert.equal(readFileSync(join(out.dir, p), 'utf8'), `staged ${p}\n`, `${p} carries its bytes`);
      for (const p of [...inert, 'project/deleted.gd', 'untracked/new.gd']) {
        assert.equal(existsSync(join(out.dir, p)), false, `${p} must be absent`);
      }
    } finally { if (out) erase(out.dir); }
  });
});

test('enemy-register sees exactly the indexed character sheets in both pitch directories', () => {
  inRepo(({ dir, run, adapter }) => {
    const art = 'project/features/characters/art/view';
    const staged = ['p55/cop_riot_card.png', 'p70/cop_riot_attack.png'];
    const removed = 'p70/removed.png';
    for (const sheet of [...staged, removed]) put(dir, join(art, sheet));
    run('add', '--', art);
    run('rm', '--cached', '--', `${art}/${removed}`);
    rmSync(join(dir, art, staged[0]));
    put(dir, join(art, 'p55/untracked.png'));
    const out = exportIndex(dir, adapter());
    try {
      for (const sheet of staged) assert.equal(existsSync(join(out.dir, art, sheet)), true, sheet);
      for (const sheet of [removed, 'p55/untracked.png']) assert.equal(existsSync(join(out.dir, art, sheet)), false, sheet);
    } finally { removeExport(out.dir); }
  });
});

test('exportIndex follows GIT_INDEX_FILE rather than either the ordinary index or working bytes', () => {
  inRepo(({ dir, run, git, adapter }) => {
    put(dir, 'project/a.gd', 'ordinary index\n');
    run('add', '--', 'project/a.gd');
    const alt = join(dir, '.git', 'test-index');
    copyFileSync(join(dir, '.git', 'index'), alt);
    put(dir, 'project/a.gd', 'alternate staged bytes\n');
    put(dir, 'alternate only/číslo.gd', 'alternate new file\n');
    const r = git(['add', '--', 'project/a.gd', 'alternate only/číslo.gd'], { GIT_INDEX_FILE: alt });
    assert.equal(r.status, 0, r.stderr);
    put(dir, 'project/a.gd', 'working tree\n');
    let out;
    try {
      out = exportIndex(dir, adapter({ GIT_INDEX_FILE: alt }));
      assert.equal(readFileSync(join(out.dir, 'project/a.gd'), 'utf8'), 'alternate staged bytes\n');
      assert.equal(readFileSync(join(out.dir, 'alternate only/číslo.gd'), 'utf8'), 'alternate new file\n');
    } finally { if (out) erase(out.dir); }
  });
});

// (A test that the export ignores the commit's eol attributes was thrown away in review: the export
// is a checkout of the commit, and lint must see what any checkout of it gives.)

// A private base makes leak detection independent of concurrent pre-commit exports.
for (const phase of ['list status', 'checkout status', 'checkout throw']) {
  test(`exportIndex throws and leaves no export directory after a git ${phase} failure`, () => {
    const base = mkdtempSync(join(tmpdir(), 'gtai-break-base-'));
    try {
      const failure = new Error('git spawn threw');
      const git = (_cmd, args) => {
        if (args[0] === 'ls-files') return phase === 'list status' ? { status: 128 } : ok('project/a.gd\0');
        const prefix = args.find((a) => a.startsWith('--prefix=')).slice('--prefix='.length);
        put(prefix, 'project/partial.gd');
        if (phase === 'checkout throw') throw failure;
        return { status: null, signal: 'SIGKILL', stderr: 'checkout failed' };
      };
      assert.throws(() => exportIndex('/fake', git, base));
      assert.deepEqual(readdirSync(base), [], 'a failed export must not leak even partially written files');
    } finally { erase(base); }
  });
}

test('exportIndex can export an index whose every entry is unwanted as an empty snapshot', () => {
  inRepo(({ dir, run, adapter }) => {
    run('rm', '--cached', '--', '.gitattributes');
    put(dir, 'docs/only.md');
    run('add', '--', 'docs/only.md');
    let out;
    try {
      out = exportIndex(dir, adapter());
      assert.equal(out.count, 0);
      assert.deepEqual(readdirSync(out.dir), []);
    } finally { if (out) erase(out.dir); }
  });
});

for (const kind of ['nested', 'look-alike sibling', 'base itself', 'relative', 'dot-dot outside']) {
  test(`removeExport refuses a ${kind} path and deletes nothing`, () => {
    const root = mkdtempSync(join(tmpdir(), 'gtai-break-remove-'));
    try {
      const base = join(root, 'temp');
      const valid = join(base, `${PREFIX}owned`);
      const outside = join(root, `${PREFIX}outside`);
      const lookalike = join(base, 'gtai-precommit_lookalike');
      const nested = join(valid, `${PREFIX}nested`);
      for (const dir of [base, valid, outside, lookalike, nested]) put(dir, 'sentinel', 'keep');
      const paths = {
        nested, 'look-alike sibling': lookalike, 'base itself': base,
        relative: relative(process.cwd(), valid),
        'dot-dot outside': `${base}${sep}..${sep}${basename(outside)}`,
      };
      assert.throws(() => removeExport(paths[kind], base));
      for (const dir of [base, valid, outside, lookalike, nested]) {
        assert.equal(readFileSync(join(dir, 'sentinel'), 'utf8'), 'keep');
      }
    } finally { erase(root); }
  });
}

test('removeExport removes a test-owned direct prefixed child of the actual temp directory', () => {
  const dir = mkdtempSync(join(tmpdir(), PREFIX));
  try {
    put(dir, 'nested/sentinel');
    removeExport(dir);
    assert.equal(existsSync(dir), false);
  } finally { erase(dir); }
});

// These fakes distinguish staged listing, unstaged diff and untracked listing without real git.
const fakeGit = (drift = '', unknown = false) => (_cmd, args) => {
  if (args.includes('--cached')) return ok('tools/changed.mjs\0');
  if (unknown) return { status: 128, stdout: '' };
  return ok(args[0] === 'diff' ? drift : '');
};
const forbidden = () => assert.fail('unexpected export/removal');

test('driftPaths reports a path once even if git lists it more than once, without dropping inert-looking code', () => {
  const code = ['project/JOURNAL.md', 'docs_like/a.gd', 'journal.md'];
  const git = () => ok([...code, ...code, ...inert].join('\0') + '\0');
  const drift = driftPaths('/fake', git);
  assert.equal(drift.length, code.length);
  assert.deepEqual(new Set(drift), new Set(code));
});

for (const mode of ['clean', 'drift', 'unknown', 'export throws']) {
  test(`lintTarget chooses the promised directory and truthful diagnostic for ${mode}`, () => {
    let exports = 0;
    const removed = [];
    const cwd = '/fake/tree';
    const snapshot = '/fake/snapshot';
    const t = lintTarget(cwd, {
      git: fakeGit(mode === 'clean' ? 'docs/inert.md\0' : 'project/a.gd\0', mode === 'unknown'),
      exporter: () => {
        exports += 1;
        if (mode === 'export throws') throw new Error('disk full');
        return { dir: snapshot, count: 2 };
      },
      remover: (dir) => removed.push(dir),
    });
    // n16 s5: a failed export is tried once more before the tree is linted (precommit.mjs lintTarget)
    assert.equal(exports, { clean: 0, unknown: 0, drift: 1, 'export throws': 2 }[mode]);
    assert.equal(t.dir, mode === 'drift' ? snapshot : cwd);
    if (mode === 'clean') assert.equal(t.line, null);
    else if (mode === 'drift') assert.ok(t.line.includes(snapshot));
    else {
      assert.match(t.line, /working tree/i);
      assert.match(t.line, /not .*commit/i);
      assert.equal(t.line.includes(snapshot), false);
    }
    t.cleanup();
    assert.deepEqual(removed, mode === 'drift' ? [snapshot] : []);
  });
}

for (const mode of ['clean', 'drift', 'unknown', 'export throws']) {
  test(`main preserves lint cwd, environment, exit status and cleanup when target is ${mode}`, () => {
    const saved = process.env.GIT_BREAK_SENTINEL;
    const savedLower = process.env.git_break_lower_sentinel;
    process.env.GIT_BREAK_SENTINEL = 'must not reach an export';
    process.env.git_break_lower_sentinel = 'mixed case must also be stripped';
    try {
      for (const result of [{ status: 0 }, { status: 23 }, { status: null, signal: 'SIGTERM' }]) {
        let calls = 0;
        const removed = [];
        const cwd = '/fake/tree';
        const snapshot = '/fake/snapshot';
        const code = main({
          cwd, git: fakeGit(mode === 'clean' ? '' : 'x.gd\0', mode === 'unknown'), err: () => {},
          exporter: mode === 'clean' || mode === 'unknown' ? forbidden : () => {
            if (mode === 'export throws') throw new Error('export failed');
            return { dir: snapshot, count: 1 };
          },
          remover: (dir) => { removed.push(dir); throw new Error('cleanup failed'); },
          lint: (cmd, args, options) => {
            calls += 1;
            const expected = mode === 'drift' ? snapshot : cwd;
            assert.equal(cmd, process.execPath);
            assert.equal(args[0], join(expected, 'tools', 'lint', 'lint.mjs'));
            assert.ok(args.length <= 2 && args.slice(1).every((a) => a.startsWith('--scope=')), 'only the staged-list scope is added');
            assert.equal(options.cwd, expected);
            if (mode === 'drift') {
              assert.equal(Object.keys(options.env).some((k) => /^GIT_/i.test(k)), false);
              assert.deepEqual(options.env, withoutGitEnv());
            } else assert.equal(options.env, process.env);
            return result;
          },
        });
        assert.equal(calls, 1);
        assert.equal(code, result.status ?? 1);
        assert.deepEqual(removed, mode === 'drift' ? [snapshot] : []);
      }
    } finally {
      if (saved === undefined) delete process.env.GIT_BREAK_SENTINEL;
      else process.env.GIT_BREAK_SENTINEL = saved;
      if (savedLower === undefined) delete process.env.git_break_lower_sentinel;
      else process.env.git_break_lower_sentinel = savedLower;
    }
  });
}

for (const cleanupThrows of [false, true]) {
  test(`main always cleans up after lint throws and preserves its exception when cleanupThrows=${cleanupThrows}`, () => {
    const lintError = new Error('lint crashed');
    const removed = [];
    assert.throws(() => main({
      cwd: '/fake/tree', git: fakeGit('x.gd\0'), err: () => {},
      exporter: () => ({ dir: '/fake/snapshot', count: 1 }),
      remover: (dir) => {
        removed.push(dir);
        if (cleanupThrows) throw new Error('cleanup crashed');
      },
      lint: () => { throw lintError; },
    }), (e) => e === lintError);
    assert.deepEqual(removed, ['/fake/snapshot']);
  });
}

// 09 (2026-12-02): the hook trap. A pathspec commit beside other staged paths linted an export without its
// PNGs (08's textures check and the props audit failed on a correct tree). The export now carries them.
const PNG = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a, 0, 0, 0, 13, 0x49, 0x48, 0x44, 0x52]);

test('exportIndex carries a binary\'s staged bytes: copied when the tree matches, checked out when it differs', () => {
  inRepo(({ dir, run, adapter }) => {
    put(dir, 'project/art/same.png', PNG);
    put(dir, 'project/art/edited.png', PNG);
    run('add', '--', 'project/art/same.png', 'project/art/edited.png');
    put(dir, 'project/art/edited.png', Buffer.from('an unstaged edit'));
    let out;
    try {
      out = exportIndex(dir, adapter());
      assert.deepEqual(readFileSync(join(out.dir, 'project/art/same.png')), PNG);
      assert.deepEqual(readFileSync(join(out.dir, 'project/art/edited.png')), PNG, 'the staged bytes, not the tree\'s');
    } finally { if (out) erase(out.dir); }
  });
});

test('the hook lints a snapshot that holds a staged PNG when an unrelated path differs from the index', () => {
  inRepo(({ dir, run, adapter }) => {
    put(dir, 'project/art/cell.png', PNG);
    put(dir, 'project/a.gd', 'extends Node\n');
    put(dir, 'tools/other.mjs', 'export const x = 1;\n');
    run('add', '--', 'project/art/cell.png', 'project/a.gd', 'tools/other.mjs');
    put(dir, 'tools/other.mjs', 'export const x = 2; // unstaged\n');
    let seen = null;
    const code = main({
      cwd: dir, git: adapter(), err: () => {}, clash: () => [],
      lint: (cmd, args, options) => {
        assert.notEqual(options.cwd, dir, 'a snapshot, not the tree');
        seen = {
          png: readFileSync(join(options.cwd, 'project/art/cell.png')),
          other: readFileSync(join(options.cwd, 'tools/other.mjs'), 'utf8'),
        };
        return { status: 0 };
      },
    });
    assert.equal(code, 0);
    assert.deepEqual(seen.png, PNG, 'the staged PNG is real bytes in the snapshot');
    assert.equal(seen.other, 'export const x = 1;\n', 'the staged copy of the unrelated path');
  });
});

// n39 round 2: the export costs less (parallel checkout, a link for an unchanged binary, a detached remover).
test('exportIndex links an unchanged binary to the tree\'s file instead of copying it, and checks text out on git\'s parallel workers', () => {
  inRepo(({ dir, run, adapter }) => {
    put(dir, 'project/art/same.png', PNG);
    put(dir, 'project/a.gd', 'extends Node\n');
    run('add', '--', 'project/art/same.png', 'project/a.gd');
    put(dir, 'project/a.gd', 'extends Node\n# an unstaged edit\n');
    const calls = [];
    const real = adapter();
    const spy = (cmd, args, options) => { calls.push(args); return real(cmd, args, options); };
    let out;
    try {
      out = exportIndex(dir, spy);
      assert.equal(statSync(join(out.dir, 'project/art/same.png')).nlink, 2, 'a hard link: the tree\'s file has a second name, no bytes were copied');
      assert.deepEqual(readFileSync(join(out.dir, 'project/art/same.png')), PNG);
      assert.equal(readFileSync(join(out.dir, 'project/a.gd'), 'utf8'), 'extends Node\n', 'text is the staged bytes, never a link to the edited tree file');
      assert.equal(statSync(join(out.dir, 'project/a.gd')).nlink, 1);
      const checkout = calls.find((a) => a.includes('checkout-index'));
      assert.deepEqual(checkout.slice(0, PARALLEL.length), PARALLEL);
      assert.ok(PARALLEL.includes('checkout.workers=4'));
    } finally { if (out) erase(out.dir); }
    assert.deepEqual(readFileSync(join(dir, 'project/art/same.png')), PNG, 'removing the export leaves the tree\'s file');
    assert.equal(statSync(join(dir, 'project/art/same.png')).nlink, 1);
  });
});

test('discardExport moves the export out of the way at once and a detached process removes it; a foreign path is refused untouched', async () => {
  const dir = mkdtempSync(join(tmpdir(), PREFIX));
  put(dir, 'project/a.gd');
  assert.equal(discardExport(dir), 'detached');
  assert.equal(existsSync(dir), false, 'gone for the caller the moment it returns');
  for (let i = 0; i < 100 && existsSync(`${dir}.gone`); i++) await new Promise((r) => setTimeout(r, 100));
  assert.equal(existsSync(`${dir}.gone`), false, 'the detached remover finished');
  const other = mkdtempSync(join(tmpdir(), 'gtai-break-other-'));
  try {
    assert.throws(() => discardExport(other), /refuses to remove/);
    assert.throws(() => discardExport(join(other, `${PREFIX}x`)), /refuses to remove/);
    assert.equal(existsSync(other), true);
  } finally { erase(other); }
});

test('discardExport removes the export itself when the rename or the launch fails', () => {
  for (const broken of ['rename', 'launch']) {
    const dir = mkdtempSync(join(tmpdir(), PREFIX));
    put(dir, 'project/a.gd');
    const opts = broken === 'rename' ? { rename: () => { throw new Error('EPERM'); } } : { launch: () => { throw new Error('ENOENT'); } };
    assert.equal(discardExport(dir, tmpdir(), opts), 'removed', broken);
    assert.equal(existsSync(dir) || existsSync(`${dir}.gone`), false, broken);
  }
});

test('a write through a linked binary of the snapshot is named and refuses the commit; an untouched snapshot refuses nothing', () => {
  inRepo(({ dir, run, adapter }) => {
    put(dir, 'project/art/same.png', PNG);
    put(dir, 'project/art/other.png', PNG);
    put(dir, 'project/a.gd', 'extends Node\n');
    run('add', '--', 'project/art/same.png', 'project/art/other.png', 'project/a.gd');
    put(dir, 'project/a.gd', 'extends Node\n# an unstaged edit\n');
    const out = exportIndex(dir, adapter());
    try {
      assert.deepEqual(out.linked.map((l) => l.path).sort(), ['project/art/other.png', 'project/art/same.png']);
      assert.deepEqual(changedLinks(dir, out.linked), []);
      writeFileSync(join(out.dir, 'project/art/same.png'), Buffer.concat([PNG, Buffer.from('a check "fixed" the snapshot')]));
      assert.deepEqual(changedLinks(dir, out.linked), ['project/art/same.png'], 'the tree file changed with it: that is what is caught');
    } finally { erase(out.dir); }
    // the hook: lint writes through the snapshot -> exit 1 with the file named, whatever lint itself said
    const said = [];
    const code = main({ cwd: dir, git: adapter(), err: (l) => said.push(l), clash: () => [],
      lint: (cmd, args, options) => { writeFileSync(join(options.cwd, 'project/art/other.png'), 'overwritten'); return { status: 0 }; } });
    assert.equal(code, 1);
    assert.ok(said.some((l) => /^pre-commit: a lint check or tool test WROTE 1 binary file\(s\) of the staged snapshot, and the snapshot shares them with your tree: project\/art\/other\.png\./.test(l)), said.join('\n'));
    const quiet = [];
    put(dir, 'project/art/other.png', PNG);
    assert.equal(main({ cwd: dir, git: adapter(), err: (l) => quiet.push(l), clash: () => [], lint: () => ({ status: 0 }) }), 0, quiet.join('\n'));
  });
});
