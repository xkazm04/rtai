import assert from 'node:assert/strict';
import test from 'node:test';
import { ROOT } from '../../lib/repo.mjs';
import { check, name } from './po-lint.mjs';

test('po-lint plug-in: named, and the real tree is clean', () => {
  assert.equal(name, 'po-lint');
  const r = check({ scope: null, root: ROOT });
  assert.equal(r.name, 'po-lint');
  assert.deepEqual(r.issues, []);
  assert.equal(r.ok, true);
});
