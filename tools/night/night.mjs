#!/usr/bin/env node
// The night run's front door: what the director did by hand around ten lanes, as six commands.
//   node tools/night/night.mjs setup  --night=n40 --lanes=a,b,c [--base=main] [--int] [--reuse=<worktree,...>] [--donor=<worktree>] [--dry-run]
//   node tools/night/night.mjs status --night=n40 [--base=main] [--json]
//   node tools/night/night.mjs collect --night=n40 [--masters=<dir>] [--out=<file.md>] [--json]
//   node tools/night/night.mjs rehearse --night=n40 --lanes=a,b,c [--lint=scoped|full|off] [--keep]
//   node tools/night/night.mjs merge  --night=n40 --lanes=a,b,c [--int=<worktree>] [--lint=scoped|full|off] [--debt-reason="<why>"] [--resume] [--dry-run]
//   node tools/night/night.mjs clean  --night=n40 [--older=<minutes>] [--apply]
// Each prints one verdict line last and has its own header (tools/night/<command>.mjs). Exit 2 is usage.
import { pathToFileURL } from 'node:url';

export const COMMANDS = ['setup', 'status', 'collect', 'rehearse', 'merge', 'clean'];
const USAGE = `usage: node tools/night/night.mjs <${COMMANDS.join('|')}> --night=<name> ... (each command's header lists its flags)`;

export async function main(argv, deps = {}) {
  const [cmd, ...rest] = argv;
  if (!COMMANDS.includes(cmd)) { (deps.err ?? console.error)(`night: ${cmd ? `unknown command ${cmd}` : 'a command is required'}\n${USAGE}`); return 2; }
  const mod = await import(`./${cmd}.mjs`);
  return mod.main(rest, deps);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(await main(process.argv.slice(2)));
}
