#!/usr/bin/env node
// The night run's front door: what the director did by hand around ten lanes, as ten commands.
//   node tools/night/night.mjs setup  --night=n40 --lanes=a,b,c [--base=main] [--int] [--reuse=<worktree,...>] [--donor=<worktree>] [--dry-run]
//   node tools/night/night.mjs status --night=n40 [--base=main] [--since=13:05] [--json]
//   node tools/night/night.mjs collect --night=n40 [--masters=<dir>] [--out=<file.md>] [--json]
//   node tools/night/night.mjs rehearse --night=n40 --lanes=a,b,c [--lint=scoped|full|off] [--keep]
//   node tools/night/night.mjs merge  --night=n40 --lanes=a,b,c [--int=<worktree>] [--lint=scoped|full|off] [--debt-reason="<why>"] [--resume] [--dry-run]
//   node tools/night/night.mjs clean  --night=n40 [--older=<minutes>] [--apply]
//   node tools/night/night.mjs smoke  [--tree=<worktree>|--rev=<ref>] [--only=<id,...>] [--windowed] [--report=<file.md>]
//   node tools/night/night.mjs page   --night=n40 --out=<dir>   (then --from=<dir>/lanes.json --out=<dir>)
//   node tools/night/night.mjs close  --night=n40 --since=<HH:MM> [--lanes=a,b,c] [--wait=<min>] [--smoke=headless|both|soak|all|off] [--resume] [--dry-run]
//   node tools/night/night.mjs verdict --night=n40 [--page=<dir>] [--date=<yyyy-mm-dd>] [--partial] [--force] [--dry-run]
// Each prints one verdict line last and has its own header (tools/night/<command>.mjs). Exit 2 is usage.
import { pathToFileURL } from 'node:url';

export const COMMANDS = ['setup', 'status', 'collect', 'rehearse', 'merge', 'clean', 'smoke', 'page', 'close', 'verdict'];
const ABOUT = {
  setup: '--lanes=<a,b,c> [--base=main] [--int] [--reuse=<worktree,...>] [--dry-run]   lane worktrees from a base, able to run the game',
  status: '[--base=<ref>] [--since=<HH:MM>] [--json]                                per lane: ahead, last commit, dirty, REPORT, DLLs, live runs, conflicts; finished since a time',
  collect: '[--masters=<dir>] [--out=<file.md>] [--json]                              what each lane left: REPORT, flags, takes; missing ones named',
  rehearse: '[--lanes=<a,b,c>] [--lint=scoped|full|off] [--keep]                       the merge on a throwaway worktree: every stop it would hit',
  merge: '--lanes=<a,b,c> [--debt-reason="<why>"] [--dry-run] [--resume]             lanes into int: lint per lane, gates once, debt fold',
  clean: '[--older=<minutes>] [--lanes] [--apply]                                    runs left behind, Temp leftovers, raw avi, expired build/ and evidence media',
  smoke: '[--tree=<worktree>|--rev=<ref>] [--only=<ids>] [--windowed] [--report=<md>]  every mode, the night off and on: errors, crashes, slow frames',
  page: '--out=<dir> [--from=<dir>/lanes.json] [--max=3] [--cap-mb=40]                the owner\'s morning page from the reports and the masters',
  verdict: '[--page=<dir>] [--date=<yyyy-mm-dd>] [--partial] [--force] [--dry-run]      the owner\'s answers from PoF (verdicts.json) as docs/night/<date>/VERDICT.md',
  close: '--since=<HH:MM> [--lanes=<a,b,c>] [--wait=<min>] [--resume] [--dry-run]      after a round: wait for the lanes, merge, gates, debt, smoke, page; stops at the first red',
};
const USAGE = ['usage: node tools/night/night.mjs <command> --night=<name> ... (smoke takes no --night)', ...COMMANDS.map((c) => `  ${c.padEnd(9)}${ABOUT[c]}`),
  'Each command ends with one verdict line; its header (tools/night/<command>.mjs) has every flag.'].join('\n');

export async function main(argv, deps = {}) {
  const [cmd, ...rest] = argv;
  if (cmd === 'help' || cmd === '--help') { (deps.out ?? console.log)(USAGE); return 0; }
  if (!COMMANDS.includes(cmd)) { (deps.err ?? console.error)(`night: ${cmd ? `unknown command ${cmd}` : 'a command is required'}\n${USAGE}`); return 2; }
  const mod = await import(`./${cmd}.mjs`);
  return mod.main(rest, deps);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
