import assert from 'node:assert/strict';
import { mkdtempSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { after, test } from 'node:test';
import { main, parseLog, summarize } from './hitches.mjs';

const H = (id) => JSON.stringify({ kind: 'session', session: id, exe: true, main_scene: 'res://x.tscn', driver: 'd3d12', device: 'desktop', window: '(1280, 800)' });
const R = (id, frame, wall, cause, extra = {}) => JSON.stringify({ session: id, frame, tick: frame * 2, wall_ms: wall, cause, script_ms: 1, pump_ms: 2, ...extra });

test('sessions split by header, records keep their session, torn lines are counted', () => {
  const text = [H('a'), R('a', 1, 30, 'script'), R('a', 2, 90, 'unexplained'), '{"torn', H('b'), R('b', 5, 40, 'pump')].join('\n');
  const { sessions, state } = parseLog(text);
  assert.deepEqual([...sessions.keys()], ['a', 'b']);
  assert.equal(state.torn, 1);
  const a = summarize(sessions.get('a'));
  assert.equal(a.frames, 2);
  assert.equal(a.named, 0.5);
  assert.deepEqual(a.causes, { script: 1, unexplained: 1 });
  assert.equal(a.worst[0].wall_ms, 90);
  assert.equal(a.worst[0].tick, 4);
  assert.equal(a.means.pump_ms, 2);
});

test('the legacy shared file groups by frame-counter resets', () => {
  const legacy = [5, 9, 2, 3, 1].map((f) => JSON.stringify({ frame: f, tick: 0, wall_ms: 30, cause: 'unexplained' })).join('\n');
  const { sessions } = parseLog(legacy);
  assert.deepEqual([...sessions.keys()], ['legacy#0', 'legacy#1', 'legacy#2']);
});

test('the CLI reads a folder and prints one block per session', () => {
  const dir = mkdtempSync(join(tmpdir(), 'hitches-'));
  after(() => rmSync(dir, { recursive: true, force: true }));
  writeFileSync(join(dir, '2026-12-02T000000-1.jsonl'), [H('s1'), R('s1', 3, 55, 'flush')].join('\n'));
  const out = [];
  assert.equal(main([dir], (l) => out.push(l)), 0);
  assert.match(out[0], /1 file\(s\), 1 session\(s\), 0 torn/);
  assert.ok(out.some((l) => l.includes('flush 1')));
  assert.equal(main([join(dir, 'missing')], () => {}), 2);
});
