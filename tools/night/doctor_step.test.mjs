import { test } from 'node:test';
import assert from 'node:assert/strict';
import { mkdirSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { doctorArgs, doctorStep } from './doctor_step.mjs';

const put = (file, text) => { mkdirSync(dirname(file), { recursive: true }); writeFileSync(file, text); };
const found = (bad, still = 's.jpg') => ({ rule: 'pops', what: `p${bad}`, bad, still });

test('the night\'s flag is set only when the tree has one', () => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-doc-'));
  try {
    put(join(dir, 'project', 'data', 'tables', 'launch_flags.json'), JSON.stringify({ flags: { n9: { flag: '--n9' } } }));
    assert.deepEqual(doctorArgs(dir, 'n9', 'o').slice(-2), ['--', '--n9=on']);
    assert.ok(!doctorArgs(dir, 'n8', 'o').includes('--'));
  } finally { rmSync(dir, { recursive: true, force: true }); }
});

test('the count and the three worst stills are told; findings and dead scenes are never red', () => {
  const dir = mkdtempSync(join(tmpdir(), 'gtai-doc-'));
  try {
    put(join(dir, 'tools', 'doctor', 'doctor.mjs'), '');
    const out = join(dir, 'out');
    const exec = () => {
      put(join(out, 'a', 'findings.json'), JSON.stringify({ findings: [found(10), found(90)] }));
      put(join(out, 'b', 'findings.json'), JSON.stringify({ findings: [found(50), found(70)] }));
      return { status: 1, out: 'doctor: c FAILED: boom' };
    };
    const r = doctorStep({ tree: dir, night: 'n9', out, exec });
    assert.equal(r.ok, true);
    assert.match(r.verdict, /^doctor: 4 finding\(s\) in 2 scene\(s\), 1 did not run; worst: pops in a, pops in b, pops in b$/);
    assert.deepEqual([...r.text.matchAll(/\*\*(\d+)\*\*/g)].map((m) => m[1]), ['90', '70', '50']);
    assert.match(r.text, /did not run: c FAILED: boom/);
    const none = doctorStep({ tree: dir, night: 'n9', out: join(dir, 'empty'), exec: () => ({ status: 1, out: '' }) });
    assert.equal(none.ok, true);
    assert.match(none.verdict, /no scene ran/);
    assert.equal(doctorStep({ tree: join(dir, 'x'), night: 'n9', out, exec }).verdict, 'doctor: not in this tree');
  } finally { rmSync(dir, { recursive: true, force: true }); }
});
