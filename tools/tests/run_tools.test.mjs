import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { oneProcess, runFiles, split, timeFiles, toolTests } from './run_tools.mjs';

test('toolTests walks tools/ (fixtures and node_modules skipped); split honours slow and quarantine', (t) => {
  const root = mkdtempSync(join(tmpdir(), 'gtai-run-tools-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  for (const f of ['tools/a/x.test.mjs', 'tools/b/deep/y.test.mjs', 'tools/a/fixtures/z.test.mjs', 'tools/node_modules/q.test.mjs', 'tools/a/w.mjs']) {
    mkdirSync(dirname(join(root, f)), { recursive: true });
    writeFileSync(join(root, f), "import test from 'node:test';\ntest('t', () => {});\n");
  }
  const files = toolTests(root);
  assert.deepEqual(files, ['tools/a/x.test.mjs', 'tools/b/deep/y.test.mjs']);
  assert.deepEqual(split(files, { slow: { 'tools/b/deep/y.test.mjs': 'slow' }, quarantine: {} }), { fast: ['tools/a/x.test.mjs'], slow: ['tools/b/deep/y.test.mjs'], quarantined: [] });
  assert.equal(runFiles(files, { root, reporter: 'dot' }).status, 0);
  assert.equal(runFiles([], { root }).status, 0);
});

test('together: the fast tier in one process; a red run there is run again a process per file and that verdict counts', (t) => {
  const root = mkdtempSync(join(tmpdir(), 'gtai-run-tools-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  const put = (f, body) => { mkdirSync(dirname(join(root, f)), { recursive: true }); writeFileSync(join(root, f), `import assert from 'node:assert/strict';\nimport test from 'node:test';\n${body}\n`); };
  // b fails only when a ran before it IN THE SAME PROCESS: shared state, not a real failure
  put('tools/a/a.test.mjs', "test('a sets a global', () => { globalThis.__gtai_leak = 1; });");
  put('tools/a/b.test.mjs', "test('b wants a clean process', () => { assert.equal(globalThis.__gtai_leak, undefined); });");
  const files = ['tools/a/a.test.mjs', 'tools/a/b.test.mjs'];
  assert.deepEqual(oneProcess(new Set(['--test-isolation'])), ['--test-isolation=none']);
  assert.deepEqual(oneProcess(new Set()), [], 'a node without the flag runs a process per file as before');
  if (!oneProcess().length) return;
  // A `node --test` started inside a test inherits NODE_TEST_CONTEXT and then always exits 0: not in these runs.
  const env = Object.fromEntries(Object.entries(process.env).filter(([k]) => k !== 'NODE_TEST_CONTEXT' && !/^GIT_/i.test(k)));
  const shared = runFiles(files, { root, reporter: 'dot', together: true, env });
  assert.equal(shared.status, 0, shared.out);
  assert.match(shared.out, /run_tools: green a process per file; the one-process run was red \(shared state between files\): 2 file\(s\)/);
  put('tools/a/c.test.mjs', "test('c is really red', () => { assert.equal(1, 2); });");
  const red = runFiles([...files, 'tools/a/c.test.mjs'], { root, reporter: 'dot', together: true, env });
  assert.equal(runFiles(files, { root, reporter: 'dot', env }).status, 0, 'a process per file: the leak cannot be seen');
  assert.equal(red.status, 1);
  assert.match(red.out, /run_tools: red both in one process and a process per file: 3 file\(s\)/);
  const calls = [];
  const green = runFiles(['tools/a/a.test.mjs'], { root, together: true, spawner: (cmd, args) => { calls.push(args); return { status: 0, stdout: 'ok', stderr: '' }; } });
  assert.deepEqual([green.status, calls.length, calls[0].includes('--test-isolation=none')], [0, 1, true], 'a green one-process run is not run twice');
});

test('timeFiles: each file alone, slowest first, a red one marked', (t) => {
  const root = mkdtempSync(join(tmpdir(), 'gtai-run-tools-'));
  t.after(() => rmSync(root, { recursive: true, force: true }));
  let clock = 0;
  const spawner = (cmd, args) => { clock += args.at(-1).includes('slow') ? 900 : 100; return { status: args.at(-1).includes('red') ? 1 : 0 }; };
  assert.deepEqual(timeFiles(['tools/a/quick.test.mjs', 'tools/a/slow.test.mjs', 'tools/a/red.test.mjs'], { root, spawner, now: () => clock }),
    [{ file: 'tools/a/slow.test.mjs', ms: 900, status: 0 }, { file: 'tools/a/quick.test.mjs', ms: 100, status: 0 }, { file: 'tools/a/red.test.mjs', ms: 100, status: 1 }]);
});
