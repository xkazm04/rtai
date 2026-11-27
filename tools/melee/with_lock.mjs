// n33 02a: run one command under the lane Godot lock (build/n31/godot.lock), the way blade_volume.mjs holds
// it: exclusive create `<tag> <pid> <HH:MM>`, poll every 2 s while another lane holds it, delete only our own.
// Usage: node tools/melee/with_lock.mjs --tag=02a -- <command> [args...]
import { spawnSync } from 'node:child_process';
import { mkdirSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = resolve(fileURLToPath(new URL('../..', import.meta.url)));
const LOCK = join(ROOT, 'build/n31/godot.lock');
const sep = process.argv.indexOf('--');
const tag = process.argv.find((a) => a.startsWith('--tag='))?.slice(6) ?? '02a';
if (sep < 0 || sep === process.argv.length - 1) {
  console.error('usage: node tools/melee/with_lock.mjs --tag=<tag> -- <command> [args...]');
  process.exit(2);
}
const mine = `${tag} ${process.pid} ${new Date().toTimeString().slice(0, 5)}\n`;
mkdirSync(join(ROOT, 'build/n31'), { recursive: true });
let last = '';
for (;;) {
  try {
    writeFileSync(LOCK, mine, { flag: 'wx' });
    break;
  } catch {
    let busy = '';
    try { busy = readFileSync(LOCK, 'utf8').trim(); } catch { continue; }
    if (busy !== last) console.log(`lock busy: ${busy}; polling every 2 s`);
    last = busy;
    await new Promise((r) => setTimeout(r, 2000));
  }
}
let status = 1;
try {
  const [cmd, ...args] = process.argv.slice(sep + 1);
  status = spawnSync(cmd, args, { stdio: 'inherit', cwd: ROOT, shell: false }).status ?? 1;
} finally {
  try { if (readFileSync(LOCK, 'utf8') === mine) rmSync(LOCK); } catch { /* already gone */ }
}
process.exit(status);
