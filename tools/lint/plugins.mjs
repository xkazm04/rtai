// Lint plug-ins (09 CH-05): every tools/lint/checks/<name>.mjs (not *.test.mjs) is one more lint check,
// so an area adds a check as a file instead of a registration line in lint.mjs (a merge hotspot).
// Contract (tools/lint/checks/README.md): the module exports `name` (string) and a synchronous
// `check({scope, root})` returning `{name, ok, issues, warnings?}`. A plug-in that fails to import,
// throws, or returns a malformed result becomes a FAILING check named after its file, never a crash.
import { readdirSync } from 'node:fs';
import { basename, join } from 'node:path';
import { pathToFileURL } from 'node:url';

export const CHECKS_DIR = join(import.meta.dirname, 'checks');

/** The plug-in files of `dir`, sorted, so the check order is stable across machines. */
export function pluginFiles(dir = CHECKS_DIR) {
  let names;
  try {
    names = readdirSync(dir);
  } catch {
    return [];
  }
  return names.filter((n) => n.endsWith('.mjs') && !n.endsWith('.test.mjs')).sort().map((n) => join(dir, n));
}

const failing = (name, issue) => ({ name, ok: false, issues: [issue] });

/** Imports every plug-in of `dir`: [{file, name, check} | {file, name, error}]. */
export async function loadPlugins(dir = CHECKS_DIR) {
  const out = [];
  for (const file of pluginFiles(dir)) {
    const stem = `plugin:${basename(file, '.mjs')}`;
    try {
      const mod = await import(pathToFileURL(file).href);
      if (typeof mod.check !== 'function') out.push({ file, name: stem, error: 'exports no check() function' });
      else out.push({ file, name: typeof mod.name === 'string' && mod.name ? mod.name : stem, check: mod.check });
    } catch (e) {
      out.push({ file, name: stem, error: `import failed: ${e?.message ?? e}` });
    }
  }
  return out;
}

/** One plug-in's result, normalised: a throw, a promise or a malformed value is a failing check. */
export function runPlugin(plugin, ctx) {
  if (plugin.error) return failing(plugin.name, `${basename(plugin.file)}: ${plugin.error}`);
  let res;
  try {
    res = plugin.check(ctx);
  } catch (e) {
    return failing(plugin.name, `${basename(plugin.file)} threw: ${e?.stack?.split('\n')[0] ?? e}`);
  }
  if (res && typeof res.then === 'function') {
    res.catch(() => {});
    return failing(plugin.name, `${basename(plugin.file)}: check() returned a promise; plug-in checks are synchronous`);
  }
  if (!res || typeof res.ok !== 'boolean' || !Array.isArray(res.issues)) {
    return failing(plugin.name, `${basename(plugin.file)}: check() must return {name, ok, issues}`);
  }
  const issues = res.issues.map(String);
  if (!res.ok && !issues.length) issues.push(`${basename(plugin.file)}: failed with no issue line`);
  return { ...res, name: plugin.name, issues };
}

export const runPlugins = (plugins, ctx) => plugins.map((p) => runPlugin(p, ctx));
