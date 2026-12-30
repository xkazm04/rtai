// "Is this killed process gone?" for the tests of the tree kill.
//
// MEASURED (2026-12-30, node:24 in Docker, 4 cores with 8 busy loops, 100 stops): SIGKILL returns before its
// target has died. A grandchild looked at the moment runProcess resolved was still `R` in 23 of 100, each
// time with the SIGKILL pending on it, and was dead within 17 ms; none outlived the kill. One look at once
// is therefore too early, and this waits. Give the process under test a life far longer than the wait, or
// its own natural exit reads as a kill.
import { readFileSync } from 'node:fs';

/** A SIGKILLed orphan stays a zombie until init reaps it, and kill(pid, 0) succeeds on a zombie: on Linux
 *  a killed grandchild read as alive 1 run in 4 (n15, WSL Ubuntu). A zombie runs no code: dead. */
const zombie = (pid) => {
  if (process.platform !== 'linux') return false;
  try { return /^\d+ \(.*\) Z/s.test(readFileSync(`/proc/${pid}/stat`, 'utf8')); } catch { return false; }
};

/** True while `pid` runs code. */
export const alive = (pid) => { try { process.kill(pid, 0); } catch { return false; } return !zombie(pid); };

/** True as soon as `pid` runs no more code, false when it still does after `ms`. */
export async function goneWithin(pid, ms = 10_000) {
  const end = performance.now() + ms;
  while (alive(pid)) {
    if (performance.now() > end) return false;
    await new Promise((res) => { setTimeout(res, 10); });
  }
  return true;
}
