// The load gate with real waiting processes and a fake status file (no engine, never the live status).
import { after, afterEach, test } from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { existsSync, mkdirSync, mkdtempSync, readFileSync, renameSync, rmSync, utimesSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { waitForBudget } from './mem_budget.mjs';
import { gateDir, joinQueue, lastPass, STUCK_MS, takePass } from './mem_ticket.mjs';

const SETTLE = 300;
const GAP = 400;
const FULL = 8000;
const OPEN = 1000;
const root = mkdtempSync(join(tmpdir(), 'memgate-'));
const kids = [];
afterEach(() => { for (const k of kids.splice(0)) k.proc.kill(); });
after(() => rmSync(root, { recursive: true, force: true, maxRetries: 5, retryDelay: 100 }));

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function until(ok, what, ms = 60_000) {
  const end = Date.now() + ms;
  while (!ok()) {
    assert.ok(Date.now() < end, `never happened: ${what}`);
    await sleep(20);
  }
}

let files = 0;
/** A fake governor: put(usedMB, ageMs) replaces the status as the real one does. */
function fake(used) {
  const file = join(root, `status-${++files}.json`);
  const put = (usedMB, ageMs = 0) => {
    const ts = new Date(Date.now() - ageMs).toISOString();
    writeFileSync(`${file}.tmp`, JSON.stringify({ usedMB, capMB: 8192, ts, done: false }));
    for (let i = 0; ; i++) {
      try { renameSync(`${file}.tmp`, file); return; } catch (e) { if (i > 200) throw e; }
    }
  };
  put(used);
  return { file, put };
}

function waiter(file, { launches = 1, env = {} } = {}) {
  const gate = new URL('./mem_budget.mjs', import.meta.url).href;
  const proc = spawn(process.execPath, [join(import.meta.dirname, 'mem_ticket_waiter.mjs'), gate, String(launches)], {
    env: { ...process.env, GTAI_WAIT_LOG: '', GTAI_WIN_STATUS: '', GTAI_CAP_STATUS: file, GTAI_MEM_BUDGET_MB: '6000', GTAI_MEM_WAIT_MAX_S: '1800',
      GTAI_GATE_SETTLE_MS: String(SETTLE), GTAI_GATE_GAP_MS: String(GAP), ...env },
  });
  const kid = { proc, waiting: false, passed: [] };
  proc.stdout.on('data', (d) => {
    for (const [event, at] of String(d).trim().split('\n').map((l) => l.split(' '))) {
      if (event === 'waiting') kid.waiting = true;
      else kid.passed.push(Number(at));
    }
  });
  kids.push(kid);
  return kid;
}
const passes = () => kids.flatMap((k) => k.passed).sort((a, b) => a - b);
const allWaiting = () => until(() => kids.every((k) => k.waiting), 'all waiting');

/** Writes the status once and says how many runs that let through. */
async function opening(gov) {
  const before = passes().length;
  await sleep(SETTLE + 50);
  gov.put(OPEN);
  await until(() => passes().length > before, 'a pass at the opening');
  await sleep(SETTLE);
  return passes().length - before;
}

test('twelve waiting processes: every opening lets in exactly one', async () => {
  const gov = fake(FULL);
  for (let i = 0; i < 12; i++) waiter(gov.file);
  await allWaiting();
  const perOpening = [];
  while (passes().length < 12) perOpening.push(await opening(gov));
  assert.deepEqual(perOpening, Array(12).fill(1));
});

test('first come, first served', async () => {
  const gov = fake(FULL);
  for (let i = 0; i < 4; i++) {
    waiter(gov.file);
    await allWaiting();
  }
  const order = [];
  while (passes().length < 4) {
    await opening(gov);
    order.push(kids.findIndex((k, i) => k.passed.length && !order.includes(i)));
  }
  assert.deepEqual(order, [0, 1, 2, 3]);
});

test('a killed holder and a killed next-in-line block nobody', async () => {
  const gov = fake(FULL);
  const slow = { env: { GTAI_GATE_SETTLE_MS: '600000' } }; // only a death can free these
  waiter(gov.file, slow);
  await allWaiting();
  gov.put(OPEN);
  await until(() => passes().length === 1, 'the first passes');
  const second = waiter(gov.file, slow);
  await until(() => second.waiting, 'second waits');
  const third = waiter(gov.file, slow);
  await until(() => third.waiting, 'third waits');
  await sleep(500);
  assert.equal(passes().length, 1, 'a living holder keeps the opening');
  second.proc.kill();
  kids[0].proc.kill();
  await until(() => third.passed.length === 1, 'third passes on the same status');
});

test('status goes stale mid-wait: one by one; a newcomer waits for nothing, as before', async () => {
  const gov = fake(FULL);
  for (let i = 0; i < 4; i++) waiter(gov.file);
  await allWaiting();
  gov.put(FULL, 61_000);
  await until(() => passes().length === 4, 'all pass without a governor');
  const at = passes();
  assert.ok(at[3] - at[0] >= 3 * GAP * 0.75, `not all at once: ${at.map((t) => t - at[0])}`);
  const late = waiter(gov.file);
  await until(() => late.passed.length === 1, 'the newcomer passes');
  assert.equal(late.waiting, false);
});

test('given up after the longest wait: still one by one', async () => {
  const gov = fake(FULL);
  for (let i = 0; i < 4; i++) waiter(gov.file, { env: { GTAI_MEM_WAIT_MAX_S: '1' } });
  await until(() => passes().length === 4, 'all give up and start');
  const at = passes();
  assert.ok(at[3] - at[0] >= 3 * GAP * 0.75, `not all at once: ${at.map((t) => t - at[0])}`);
});

test('a second launch of one run (--import, then the run) and a run beside a holder both get in', async () => {
  const gov = fake(OPEN);
  const run = waiter(gov.file, { launches: 2 });
  await until(() => run.passed.length === 1 && run.waiting, 'import passed, the run waits for a new status');
  await opening(gov);
  assert.equal(run.passed.length, 2);
  const nested = waiter(gov.file);
  await opening(gov);
  assert.equal(nested.passed.length, 1, 'while the holder is still alive');
});

test('a pass is taken once, also by a run that read an old stamp', () => {
  const dir = join(root, 'cas.gate');
  mkdirSync(dir);
  const none = lastPass(dir);
  assert.equal(takePass(dir, none, 1), true);
  assert.equal(takePass(dir, none, 2), false);
  const one = lastPass(dir);
  assert.equal(takePass(dir, one, 3), true);
  assert.equal(takePass(dir, none, 4), false, 'number 1 is free again, but 2 is above it');
  assert.equal(lastPass(dir).seq, 2);
});

test('a waiting ticket that is no longer touched is stepped over', () => {
  const dir = join(root, 'stuck.gate');
  const ahead = joinQueue(dir, 1);
  const behind = joinQueue(dir, 2);
  assert.equal(behind.isNext(), false);
  const old = (Date.now() - STUCK_MS - 1000) / 1000;
  utimesSync(join(dir, `w-1-${process.pid}-1`), old, old);
  assert.equal(behind.isNext(), true);
  ahead.leave();
  behind.leave();
});

test('no status file: no gate is made; a gate that cannot be made stops nobody', async () => {
  const none = join(root, 'none.json');
  await waitForBudget({ estMB: 1200, env: { GTAI_CAP_STATUS: none } });
  assert.equal(existsSync(gateDir(none)), false);
  const gov = fake(OPEN);
  writeFileSync(gateDir(gov.file), 'a file where the folder should be');
  const lines = [];
  await waitForBudget({ estMB: 1200, env: { GTAI_CAP_STATUS: gov.file }, log: (l) => lines.push(l) });
  assert.match(lines[0], /^mem-budget: no gate beside the status file \(EEXIST\), starting$/);
});

test('ten launches at once: ten whole lines in the wait log', async () => {
  const gov = fake(FULL);
  const log = join(root, 'waits.jsonl');
  for (let i = 0; i < 10; i++) waiter(gov.file, { env: { GTAI_WAIT_LOG: log } });
  await allWaiting();
  while (passes().length < 10) await opening(gov);
  const read = () => (existsSync(log) ? readFileSync(log, 'utf8').trim().split('\n') : []);
  await until(() => read().length >= 10, 'ten lines');
  const rows = read().map((l) => JSON.parse(l));
  assert.equal(rows.length, 10);
  assert.ok(rows.every((r) => r.schema === 'gtai.wait/1' && r.s > 0 && r.why && r.tree));
  const secs = rows.map((r) => r.s);
  assert.ok(Math.max(...secs) > Math.min(...secs) + 2, `the last waited longer than the first: ${secs}`);
});
