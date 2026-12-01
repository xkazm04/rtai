import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import test from 'node:test';
import { runFiles, split, toolTests } from './run_tools.mjs';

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
