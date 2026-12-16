import assert from 'node:assert/strict';
import test from 'node:test';
import { KINDS, MODES, score } from './score.mjs';

function fixtures(n) {
  const items = {};
  const decks = [0, 1].map(form => KINDS.flatMap(kind => MODES.map(mode => {
    const id = form + '-' + mode + '-' + kind;
    items[id] = { mode, kind };
    return id;
  })));
  const key = { schema: 'rtai.cast-key/1', panel: 'test', items, decks };
  const sessions = Array.from({ length: n }, (_, i) => ({
    schema: 'rtai.cast-review/1', session: String(i).padStart(24, '0'), panel: 'test',
    replies: decks[i % 2].map(id => ({ id, plays: 1, answer: items[id].kind, scale: 100 })),
  }));
  return { key, sessions };
}

test('small panels and unreviewed cells stay pending', () => {
  const { key, sessions } = fixtures(19);
  assert(score(key, []).rows.every(row => row.percent === null && row.target === 'pending'));
  assert(score(key, sessions).rows.every(row => row.percent === 100 && row.target === 'pending'));
});

test('each role and format has its own threshold and confusion counts', () => {
  const { key, sessions } = fixtures(20);
  for (const [i, response] of sessions.entries()) {
    if (i < 4) response.replies[0].answer = KINDS[1];
    if (i < 5) response.replies[1].answer = 'unsure';
    if (i < 2) response.replies[1].scale = 64;
  }
  const { rows } = score(key, sessions);
  assert.equal(rows[0].percent, 80);
  assert.equal(rows[0].target, 'met');
  assert.equal(rows[0].confusion.contractor, 4);
  assert.equal(rows[1].target, 'missed');
  assert.equal(rows[1].confusion.unsure, 5);
  assert.deepEqual(rows[1].display, { native: 18, reduced: 2 });
  assert.equal(rows[2].percent, 100);
});

test('reject incomplete, replayed or foreign submissions', () => {
  const { key, sessions } = fixtures(2);
  const a = sessions[0];
  assert.throws(() => score(key, [a, a]), /duplicate/);
  assert.throws(() => score(key, [{ ...a, panel: 'other' }]), /panel/);
  assert.throws(() => score(key, [{ ...a, replies: a.replies.slice(1) }]), /Incomplete/);
  a.replies[0] = a.replies[1];
  assert.throws(() => score(key, [a]), /Repeated/);
  a.replies[0] = sessions[1].replies[0];
  assert.throws(() => score(key, [a]), /Mixed/);
});

test('native and reduced confusion cannot conceal each other', () => {
  const { key, sessions } = fixtures(40);
  for (const [i, response] of sessions.entries()) {
    if (i < 20) response.replies[0].scale = 80;
    if (i < 6) response.replies[0].answer = KINDS[1];
    if (i < 2) response.replies[1].scale = 50;
  }
  const { rows } = score(key, sessions);
  assert.equal(rows[0].percent, 85);
  assert.equal(rows[0].target, 'met');
  assert.equal(rows[0].byScale.native.percent, 100);
  assert.equal(rows[0].byScale.native.confusion.contractor, 0);
  assert.equal(rows[0].byScale.reduced.percent, 70);
  assert.equal(rows[0].byScale.reduced.target, 'missed');
  assert.equal(rows[0].byScale.reduced.confusion.contractor, 6);
  assert.equal(rows[1].byScale.reduced.target, 'pending');
  assert.equal(rows[2].byScale.reduced.percent, null);
});
