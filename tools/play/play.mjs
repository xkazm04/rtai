#!/usr/bin/env node
// "How to play this build": ready-to-paste launch lines for every playable mode and every dev entry,
// generated from the tree so the page cannot go stale (n39; the owner's morning starts with it).
//   node tools/play/play.mjs [--out=<file.md>] [--shell=powershell|bash] [--with=<flag,flag>] [--all] [--check] [--dry-run]
// Sources: tools/play/modes.json (which scenes are modes, and the flags a mode needs), the flag
// registry (project/data/tables/launch_flags.json: tonight's switches are the rows added on its newest
// date; an umbrella row, e.g. --n39, turns the night on in one flag), the bosses table, and every
// project/dev script that declares KNOWN_FLAGS (tools/dev/entries.mjs, the list dev/run.mjs checks against).
// It prints the modes and writes the whole page (modes, switches, every dev entry) to --out, default
// build/play/PLAY.md. --all prints the dev entries too. --check only validates modes.json against the
// tree. --dry-run prints and writes nothing. Lines are for PowerShell by default (absolute paths, the owner's second screen: --position 0,1440).
// Exit: 0 written, 1 modes.json names a scene or flag the tree does not have (each named), 2 usage.
import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join, resolve as resolvePath } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { readSpec, resolve as resolveEntry } from '../dev/entries.mjs';
import { filmedRoot } from '../film/side.mjs';
import { resolveGodot } from '../lib/godot.mjs';
import { walk } from '../lib/repo.mjs';

const USAGE = 'usage: node tools/play/play.mjs [--out=<file.md>] [--shell=powershell|bash] [--with=<flag,flag>] [--all] [--check] [--dry-run]';
const MODES = fileURLToPath(new URL('./modes.json', import.meta.url));
const SCREEN = ['--position', '0,1440'];

export function parseArgs(argv) {
  const o = { out: null, shell: 'powershell', with: [], all: false, check: false, dryRun: false };
  for (const a of argv) {
    const m = /^--([a-z-]+)(?:=(.*))?$/.exec(a);
    if (m?.[1] === 'out' && m[2]) o.out = m[2];
    else if (m?.[1] === 'shell' && ['powershell', 'bash'].includes(m[2])) o.shell = m[2];
    else if (m?.[1] === 'with' && m[2]) o.with = m[2].split(',').filter(Boolean);
    else if (a === '--all') o.all = true;
    else if (a === '--check') o.check = true;
    else if (a === '--dry-run') o.dryRun = true;
    else return { error: `play: bad argument ${a}` };
  }
  return o;
}

/** Live registry rows as [{flag, default, values, lane, added, note, kind}]. */
export function registry(tree) {
  const t = JSON.parse(readFileSync(join(tree, 'project/data/tables/launch_flags.json'), 'utf8'));
  return Object.values(t.flags ?? {}).filter((r) => r.status === 'live');
}

/** Tonight's switches: the off/on rows added on the registry's newest date. `on` is what one line
 *  needs to turn the night on: the umbrella row(s) when there is one, else every such row. */
export function tonight(rows) {
  const date = rows.map((r) => r.added ?? '').sort().at(-1) ?? '';
  const added = rows.filter((r) => r.added === date && r.default === 'off' && (r.values ?? []).includes('on'));
  // A row of the same night that is a choice, not a switch (`--sky-n39=day|dusk|rain`): on no line by itself
  // and under no umbrella, so the page has to say it exists.
  const choices = rows.filter((r) => r.added === date && !added.includes(r) && (r.values ?? []).length > 1 && !(r.values ?? []).includes('on'));
  // An umbrella row SAYS it is one ("night n39 umbrella: on = ..."); a lane's note that only mentions the
  // umbrella ("an explicit off wins over the umbrella") is a lane row, and its flag is not on every line.
  const umbrella = added.filter((r) => /\bumbrella\s*:/i.test(r.note ?? ''));
  return { date, rows: added, choices, on: (umbrella.length ? umbrella : added).map((r) => `${r.flag}=on`) };
}

/** The values a mode is listed for (one line each), e.g. the boss ids: [] when the mode has no `each`. */
export function eachValues(tree, each) {
  if (!each) return [];
  const rows = JSON.parse(readFileSync(join(tree, each.table), 'utf8'))[each.key] ?? {};
  return Object.keys(rows).filter((id) => !each.has || rows[id]?.[each.has] !== undefined).sort();
}

/** Why modes.json is stale against `tree`: [] when every scene exists and every flag is known there. */
export function problems(modes, tree) {
  const out = [];
  const projectDir = join(tree, 'project');
  for (const m of modes) {
    if (!m.scene?.startsWith('res://') || !existsSync(join(projectDir, m.scene.slice(6)))) { out.push(`${m.id}: no scene ${m.scene}`); continue; }
    const flags = [...(m.flags ?? []), ...(m.each ? [`${m.each.flag}=x`] : [])];
    const r = resolveEntry(m.scene, flags, { projectDir });
    if (!r.ok) { out.push(`${m.id}: ${r.error}`); continue; }
    for (const p of r.problems.filter((x) => !(m.each && x.flag === m.each.flag && x.values))) out.push(`${m.id}: ${p.arg} is not a flag ${m.scene} or the registry knows${p.suggestion ? ` (did you mean ${p.suggestion}?)` : ''}`);
    if (m.each && (!existsSync(join(tree, m.each.table)) || !eachValues(tree, m.each).length)) out.push(`${m.id}: ${m.each.table} has no ${m.each.key} row with ${m.each.has ?? 'an id'}`);
  }
  return out;
}

/** Every project/dev script with a declared flag list, as [{entry, flags, needsWindow, kind}], by path. */
export function devEntries(tree) {
  const projectDir = join(tree, 'project');
  const out = [];
  for (const abs of walk(join(projectDir, 'dev'), (n) => n.endsWith('.gd')).sort()) {
    if (!readSpec(readFileSync(abs, 'utf8'))) continue;
    const r = resolveEntry(abs, [], { projectDir, literals: false });
    if (r.ok) out.push({ entry: r.path, flags: r.spec ?? [], needsWindow: r.needsWindow, kind: r.kind });
  }
  return out;
}

/** One launch line for a shell. `exe` and `project` are absolute. */
export function launchLine({ exe, project, scene, flags, shell }) {
  const q = (s) => (/[\s&()]/.test(s) ? `"${s}"` : s);
  const args = ['--path', q(project), ...SCREEN, scene, ...(flags.length ? ['--', ...flags] : [])].join(' ');
  return shell === 'bash' ? `"${exe.replace(/\\/g, '/')}" ${args}` : `& "${exe}" ${args}`;
}

/** The Godot a person plays with: the windowed exe beside the console one when it is there. */
export function playExe(found, exists = existsSync) {
  const gui = found.replace(/_console(\.exe)$/i, '$1');
  return gui !== found && exists(gui) ? gui : found;
}

/** The page: {modes: lines for the terminal, page: the whole markdown}. Pure over its inputs. */
export function render({ tree, exe, shell, modes, rows, entries, extra = [], head = '' }) {
  const night = tonight(rows);
  const project = join(tree, 'project');
  const line = (scene, flags) => launchLine({ exe, project, scene, flags, shell });
  const fence = shell === 'bash' ? 'bash' : 'powershell';
  const m = [`# How to play this build`, '', head, '',
    `Every line is ready to paste into ${shell === 'bash' ? 'Git Bash' : 'PowerShell'}; windows open on the second screen (\`--position 0,1440\`).`,
    night.on.length || extra.length ? `Each line carries \`${[...night.on, ...extra].join(' ')}\` (${night.on.length ? `the night's switch, added ${night.date}` : '--with'}): delete it from a line to play the base game.`
      : 'No switch was added on the registry\'s newest date: the lines below are the base game.', '',
    '## Game modes', ''];
  for (const mode of modes) {
    const values = eachValues(tree, mode.each);
    m.push(`### ${mode.title}`, '', `\`\`\`${fence}`);
    for (const v of values.length ? values : [null]) {
      const own = [...(v ? [`${mode.each.flag}=${v}`] : []), ...(mode.flags ?? [])];
      m.push(line(mode.scene, [...own, ...night.on, ...extra]));
    }
    m.push('```', '');
  }
  const modeLines = [...m];
  const p = [...m, `## Tonight's switches (added ${night.date || 'never'})`, ''];
  if (night.rows.length) {
    p.push('| flag | lane | what it does |', '|---|---|---|');
    for (const r of night.rows) p.push(`| \`${r.flag}=on\` | ${r.lane ?? ''} | ${(r.note ?? '').replace(/\|/g, '/')} |`);
  } else p.push('None.');
  if (night.choices?.length) {
    p.push('', 'Not switched on by any line above: add one to a line to try it.', '', '| flag | lane | what it does |', '|---|---|---|');
    for (const r of night.choices) p.push(`| \`${r.flag}=${r.values.filter((v) => v !== r.default).join(' / ')}\` (default \`${r.default}\`) | ${r.lane ?? ''} | ${(r.note ?? '').replace(/\|/g, '/')} |`);
  }
  p.push('', `## Dev entries (${entries.length})`, '', 'Through the front door, which checks the flags before launch: `node tools/dev/run.mjs <entry> [--windowed] [flags]` (`--dry-run` shows the command).', '');
  let folder = null;
  for (const e of entries) {
    const dir = dirname(e.entry.slice('res://dev/'.length));
    if (dir !== folder) { folder = dir; p.push('', `**${dir === '.' ? 'dev' : dir}**`, ''); }
    p.push(`- \`node tools/dev/run.mjs ${e.entry}${e.needsWindow ? ' --windowed' : ''}\`${e.flags.length ? ` flags: \`${e.flags.join(' ')}\`` : ''}`);
  }
  return { modes: modeLines, page: `${p.join('\n')}\n` };
}

const gitLine = (tree, args) => { try { return execFileSync('git', ['-C', tree, ...args], { encoding: 'utf8', windowsHide: true, stdio: ['ignore', 'pipe', 'ignore'] }).trim(); } catch { return '?'; } };

export function main(argv, { out = console.log, err = console.error, tree = filmedRoot(), godot = resolveGodot, now = new Date() } = {}) {
  const o = parseArgs(argv);
  if (o.error) { err(`${o.error}\n${USAGE}`); return 2; }
  const { modes } = JSON.parse(readFileSync(MODES, 'utf8'));
  const stale = problems(modes, tree);
  if (stale.length) { for (const s of stale) err(`play: STALE tools/play/modes.json: ${s}`); err(`play: FAIL: ${stale.length} line(s) of modes.json do not match this tree; fix the table, nothing was written`); return 1; }
  if (o.check) { out(`play: OK: ${modes.length} modes of tools/play/modes.json match this tree (scenes exist, flags are known)`); return 0; }
  let exe = 'godot';
  try { const g = godot(); exe = playExe(typeof g === 'string' ? g : g?.bin ?? g?.path ?? 'godot'); } catch { /* the lines then say `godot`: put it on PATH */ }
  const rows = registry(tree);
  const entries = devEntries(tree);
  const head = `Branch \`${gitLine(tree, ['rev-parse', '--abbrev-ref', 'HEAD'])}\` at \`${gitLine(tree, ['rev-parse', '--short', 'HEAD'])}\`, generated ${now.toISOString().slice(0, 16).replace('T', ' ')} UTC by \`node tools/play/play.mjs\` from ${tree}.`;
  const r = render({ tree, exe, shell: o.shell, modes, rows, entries, extra: o.with, head });
  const file = resolvePath(o.out ?? join(tree, 'build', 'play', 'PLAY.md'));
  if (!o.dryRun) {
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, r.page);
  }
  for (const l of o.all ? r.page.trimEnd().split('\n') : r.modes) out(l);
  out(`play: OK: ${modes.length} modes, ${tonight(rows).rows.length} switch(es) added ${tonight(rows).date}, ${entries.length} dev entries; ${o.dryRun ? `DRY RUN, the page would be ${file}` : `the page is ${file}`}`);
  return 0;
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  process.exit(main(process.argv.slice(2)));
}
