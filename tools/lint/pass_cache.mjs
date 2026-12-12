// A per-file pass cache for lint checks whose verdict on a file depends on that file alone (gdformat
// --check, gdlint). Measured 2026-12-12 on 3330 .gd files under night load: gdformat 82 s + gdlint 93 s
// of every full lint, to re-judge files nobody touched (n39 inner loop).
//   key of a file  sha1(repo-relative path + NUL + bytes): a renamed or edited file is judged again
//   key of a check sha1(tool version + flags + the rc files' bytes): a new gdtoolkit or rule set starts empty
// Only a file from a batch that exited 0 is recorded; a red batch records nothing, so a failure is never
// cached and is reported again by the next run. The cache is one JSON file per check in
// `build/lint-cache/` (git-ignored, per worktree); GTAI_LINT_CACHE_DIR points the pre-commit hook's
// index export at its worktree's cache. Delete the folder, or pass `--no-cache`, to judge everything.
import { createHash } from 'node:crypto';
import { copyFileSync, existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const sha1 = (...parts) => { const h = createHash('sha1'); for (const p of parts) h.update(p); return h.digest('hex'); };

export const cacheDir = (root, env = process.env) => env.GTAI_LINT_CACHE_DIR || join(root, 'build', 'lint-cache');
export const fileKey = (relPath, bytes) => sha1(relPath.split('\\').join('/'), '\0', bytes);
/** The key of a check's configuration: any change (version, flags, an rc file) empties its cache. */
export const configKey = (parts) => sha1(JSON.stringify(parts));

/** The keys that passed under `config`, or an empty set (no file, another config, unreadable). */
export function load(dir, name, config) {
  try {
    const c = JSON.parse(readFileSync(join(dir, `${name}.json`), 'utf8'));
    return c.config === config && Array.isArray(c.pass) ? new Set(c.pass) : new Set();
  } catch { return new Set(); }
}

/** Writes the cache (temp file + rename: a killed lint never leaves half a JSON). Never throws. */
export function save(dir, name, config, pass) {
  try {
    mkdirSync(dir, { recursive: true });
    const file = join(dir, `${name}.json`);
    writeFileSync(`${file}.${process.pid}.tmp`, JSON.stringify({ schema: 'gtai.lint-pass-cache/1', config, pass: [...pass] }));
    renameSync(`${file}.${process.pid}.tmp`, file);
  } catch { /* a cache that cannot be written only costs the next run its speed */ }
}

/** Splits `files` (repo-relative) into those to judge and those that passed before: {todo, keys: Map(file -> key)}.
 *  A file that cannot be read is judged (the tool reports it). */
export function partition(files, passed, root, read = readFileSync) {
  const keys = new Map();
  const todo = [];
  for (const f of files) {
    let key = null;
    try { key = fileKey(f, read(join(root, f))); } catch { /* judged below */ }
    if (key) keys.set(f, key);
    if (!key || !passed.has(key)) todo.push(f);
  }
  return { todo, keys };
}

/** The bytes of the rc files a check reads, '' for one that is not there. */
export const rcBytes = (root, names) => names.map((n) => (existsSync(join(root, n)) ? readFileSync(join(root, n), 'utf8') : ''));

/** Gives the checkout at `toRoot` the gdformat/gdlint pass caches of `fromRoot` where it has none. A cache
 *  is keyed by file bytes, tool version and rc bytes, so it is as true in another checkout of the repo:
 *  a new lane, or the integration worktree at merge time, does not re-judge 3330 files on its first lint
 *  (about 3 min). Never the tool-test record (that one is about a tree). Returns the names copied. */
export function copyPassCache(fromRoot, toRoot) {
  const [from, to] = [cacheDir(fromRoot, {}), cacheDir(toRoot, {})];
  const copied = [];
  for (const name of ['gdformat.json', 'gdlint.json']) {
    if (!existsSync(join(from, name)) || existsSync(join(to, name))) continue;
    try { mkdirSync(to, { recursive: true }); copyFileSync(join(from, name), join(to, name)); copied.push(name); } catch { /* the first lint there then starts cold */ }
  }
  return copied;
}
