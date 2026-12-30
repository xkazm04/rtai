// night close's `doctor` step: the scene doctor over the merged night, its switches on, so the director reads how
// many faults the picture has and sees the three worst. It only tells: a scene that does not run, or no window,
// is said and the close goes on. Alone: node tools/night/doctor_step.mjs --tree=<worktree> --night=<name> --out=<dir>
//   [--cases=a,b]   only these cases of tools/doctor/cases.json (a short pass on a shared computer)
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';

export const DOCTOR_SECONDS = 20;
const WORST = 3;

/** The doctor's command in the merged tree; the night's opt-in flag when the tree's registry has one. */
export function doctorArgs(tree, night, out, cases = ['all']) {
  let flags = {};
  try { flags = JSON.parse(readFileSync(join(tree, 'project', 'data', 'tables', 'launch_flags.json'), 'utf8')).flags ?? {}; } catch { /* no registry: no flag */ }
  const own = Object.values(flags).some((r) => r.flag === `--${night}`);
  return [join(tree, 'tools', 'doctor', 'doctor.mjs'), ...cases, `--seconds=${DOCTOR_SECONDS}`, `--out=${out}`, ...(own ? ['--', `--${night}=on`] : [])];
}

/** What the runs under `out` found: {scenes, count, worst: [{id, rule, what, bad, still}]}. */
export function read(out) {
  const scenes = existsSync(out) ? readdirSync(out, { withFileTypes: true }).filter((d) => d.isDirectory() && existsSync(join(out, d.name, 'findings.json'))).map((d) => d.name) : [];
  const all = scenes.flatMap((id) => JSON.parse(readFileSync(join(out, id, 'findings.json'), 'utf8')).findings
    .map((f) => ({ id, rule: f.rule, what: f.what, bad: f.bad, still: f.still ? join(out, id, f.still) : '' })));
  return { scenes: scenes.length, count: all.length, worst: all.sort((a, b) => b.bad - a.bad).slice(0, WORST) };
}

/** The lines the close's report gets: the count, then the worst with their stills. */
export function report(found, out, flagged, failed) {
  const lines = ['## Scene doctor', '', `${found.count} finding(s) in ${found.scenes} scene(s), the night's switches ${flagged ? 'on' : 'NOT set (no flag for this night)'}. Told only, never a gate.`];
  if (failed.length) lines.push('', ...failed.map((l) => `- did not run: ${l}`));
  for (const f of found.worst) lines.push('', `**${f.bad}** ${f.rule}, ${f.id}: ${f.what}`, ...(f.still ? ['', `![${f.id}](${f.still.replace(/\\/g, '/')})`] : []));
  if (found.count) lines.push('', `All of them: ${join(out, 'index.html').replace(/\\/g, '/')}`);
  return `${lines.join('\n')}\n`;
}

/** Runs it through `exec(name, cmd, args, minutes)` and returns the step's verdict and report; never red. */
export function doctorStep({ tree, night, out, exec, cases, minutes = 30 }) {
  if (!existsSync(join(tree, 'tools', 'doctor', 'doctor.mjs'))) return { ok: true, verdict: 'doctor: not in this tree', text: '' };
  const args = doctorArgs(tree, night, out, cases);
  const r = exec('doctor', 'node', args, minutes);
  const failed = String(r.out ?? '').split(/\r?\n/).filter((l) => / FAILED: /.test(l)).map((l) => l.replace(/^doctor: /, ''));
  const found = read(out);
  const verdict = found.scenes
    ? `doctor: ${found.count} finding(s) in ${found.scenes} scene(s)${failed.length ? `, ${failed.length} did not run` : ''}${found.worst[0] ? `; worst: ${found.worst.map((f) => `${f.rule} in ${f.id}`).join(', ')}` : ''}`
    : `doctor: no scene ran (exit ${r.status}); not a gate, the close goes on`;
  return { ok: true, verdict, log: r.log, text: report(found, out, args.includes('--'), failed) };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const flag = (name) => process.argv.find((a) => a.startsWith(`--${name}=`))?.slice(name.length + 3);
  const [tree, night, out, cases] = [flag('tree'), flag('night'), flag('out'), flag('cases')?.split(',')];
  if (!tree || !night || !out) { console.log('usage: node tools/night/doctor_step.mjs --tree=<worktree> --night=<name> --out=<dir> [--cases=a,b]'); process.exit(2); }
  const { spawnSync } = await import('node:child_process');
  const exec = (_name, _cmd, args, minutes) => {
    const r = spawnSync(process.execPath, args, { encoding: 'utf8', timeout: minutes * 60000, maxBuffer: 1 << 26 });
    return { status: r.status, out: `${r.stdout}${r.stderr}` };
  };
  const done = doctorStep({ tree: resolve(tree), night, out: resolve(out), exec, cases });
  console.log(`${done.text}${done.verdict}`);
}
