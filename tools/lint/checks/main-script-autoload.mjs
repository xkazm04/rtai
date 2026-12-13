// Lint plug-in (09 CH-05 contract): an `-s` main script (`extends SceneTree` / `MainLoop`) may not name an
// autoload. Godot compiles the -s script before it registers the autoloads, so `LaunchArgs.is_known(...)` in
// one is "Identifier not found" and the tool that launches it dies on its first line. That is how
// `node tools/film/film.mjs quest1` broke for a month (dev/frames/quest1_clip.gd, since wk 09 CH-01b): the
// gates run scenes, nobody ran that script, and lint could not see it. The way out is in that file's header:
// read the table yourself (DevFlagRows.is_known()), or load the working script once the tree is up.
import { existsSync, readFileSync } from 'node:fs';
import { join, relative, sep } from 'node:path';
import { walk } from '../../lib/repo.mjs';

export const name = 'main-script-autoload';
const MAIN = /^extends\s+(SceneTree|MainLoop)\b/m;

/** The autoload names of a project.godot text. */
export function autoloads(projectGodot) {
  const block = /^\[autoload\]\s*$([\s\S]*?)(?=^\[|(?![\s\S]))/m.exec(String(projectGodot).replace(/\r\n/g, '\n'))?.[1] ?? '';
  return [...block.matchAll(/^([A-Za-z_]\w*)\s*=/gm)].map((m) => m[1]);
}

/** A line without its comment and string contents (quotes kept), so names inside them do not count. */
export function codeOf(line) {
  let out = '';
  let quote = null;
  for (let i = 0; i < line.length; i++) {
    const c = line[i];
    if (quote) { if (c === '\\') i++; else if (c === quote) { quote = null; out += c; } continue; }
    if (c === '#') break;
    if (c === '"' || c === "'") quote = c;
    out += c;
  }
  return out;
}

/** [{line, name}] for every autoload a main script's code names (`Name.` or a bare `Name` passed along). */
export function named(text, names) {
  if (!MAIN.test(text) || !names.length) return [];
  const re = new RegExp(`(?<![\\w.])(${names.join('|')})(?!\\w)(?!\\s*[:=](?!=))`, 'g');
  const out = [];
  String(text).replace(/\r\n/g, '\n').split('\n').forEach((raw, i) => {
    if (/^\s*(class_name|extends)\b/.test(raw)) return;
    for (const m of codeOf(raw).matchAll(re)) out.push({ line: i + 1, name: m[1] });
  });
  return out;
}

export function check({ root }) {
  const godot = join(root, 'project', 'project.godot');
  if (!existsSync(godot)) return { name, ok: true, issues: [], warnings: [] };
  const names = autoloads(readFileSync(godot, 'utf8'));
  const issues = [];
  const files = [...walk(join(root, 'project'), (n) => n.endsWith('.gd'), ['.godot', 'addons']), ...walk(join(root, 'tools'), (n) => n.endsWith('.gd'), ['node_modules', 'godot'])];
  for (const abs of files) {
    const text = readFileSync(abs, 'utf8');
    for (const hit of named(text, names)) {
      issues.push(`${relative(root, abs).split(sep).join('/')}:${hit.line}: an -s main script names the autoload ${hit.name}: it compiles before the autoloads exist ("Identifier not found"); `
        + 'read the table (DevFlagRows.is_known()) or load the working script from _initialize (project/dev/frames/quest1_clip.gd)');
    }
  }
  return { name, ok: !issues.length, issues, warnings: [] };
}
