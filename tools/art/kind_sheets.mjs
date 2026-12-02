// Sheet census (05 GA-11): every PNG the game draws for a kind, with its role and selector.
// usage: node tools/art/kind_sheets.mjs <kind> [--pitch=70|55] [--json] [--unreached] [--match=<text>]
// Sources: shipped scripts and data tables under project/ (tests/, dev/, addons/ excluded), with
// string constants resolved (`ARMED + "%s.png"`). `--unreached` lists the kind's dead art only.
import { readFileSync, readdirSync } from 'node:fs';
import { join, relative, resolve, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';
import { KINDS, census, constTable, kindOf, scriptRefs, tableRefs } from './kind_sheets_lib.mjs';

const ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '../..');
const PROJECT = join(ROOT, 'project');
const SKIP = new Set(['.godot', 'tests', 'dev', 'addons', 'build']);

function walk(dir, out = []) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    if (SKIP.has(e.name)) continue;
    const p = join(dir, e.name);
    if (e.isDirectory()) walk(p, out);
    else out.push(relative(PROJECT, p).replaceAll('\\', '/'));
  }
  return out;
}

function parseArgs(argv) {
  const opts = { kind: null, pitch: null, json: false, unreached: false, match: '' };
  for (const a of argv) {
    if (a === '--json') opts.json = true;
    else if (a === '--unreached') opts.unreached = true;
    else if (a.startsWith('--pitch=')) opts.pitch = a.slice(8);
    else if (a.startsWith('--match=')) opts.match = a.slice(8);
    else if (!a.startsWith('--') && !opts.kind) opts.kind = a;
    else return null;
  }
  return opts.kind && (!opts.pitch || ['70', '55'].includes(opts.pitch)) ? opts : null;
}

function collectRefs(files) {
  const texts = {};
  for (const f of files.filter((f) => f.endsWith('.gd'))) texts[f] = readFileSync(join(PROJECT, f), 'utf8');
  const consts = constTable(texts);
  const refs = Object.entries(texts).flatMap(([f, t]) => scriptRefs(f, t, consts));
  for (const f of files.filter((f) => /\.(tscn|tres)$/.test(f))) {
    refs.push(...scriptRefs(f, readFileSync(join(PROJECT, f), 'utf8'), consts));
  }
  for (const f of files.filter((f) => /^data\/(?!schemas\/).+\.json$/.test(f))) {
    refs.push(...tableRefs(f, JSON.parse(readFileSync(join(PROJECT, f), 'utf8'))));
  }
  return refs;
}

const opts = parseArgs(process.argv.slice(2));
const kind = opts && kindOf(opts.kind);
if (!kind) {
  console.error('usage: node tools/art/kind_sheets.mjs <kind> [--pitch=70|55] [--json] [--unreached] '
    + `[--match=<text>]\nkinds: ${Object.keys(KINDS).join(', ')}`);
  process.exit(2);
}
const files = walk(PROJECT);
let rows = census(kind, files.filter((f) => f.endsWith('.png')), collectRefs(files), opts.pitch);
if (opts.match) rows = rows.filter((r) => r.file.includes(opts.match));
const dead = rows.filter((r) => !r.reached).length;
const total = rows.length;
if (opts.unreached) rows = rows.filter((r) => !r.reached);
if (opts.json) {
  console.log(JSON.stringify({ schema: 'gtai.kind-sheets/1', kind, pitch: opts.pitch, rows }, null, 2));
} else {
  for (const r of rows) {
    const first = r.by[0];
    const how = first ? `${first.how} ${first.role} (${first.src})${r.by.length > 1 ? ` +${r.by.length - 1}` : ''}`
      : 'UNREACHED';
    console.log(`${r.pitch.padEnd(4)} ${r.file}  ${how}`);
  }
  console.log(`${kind}: ${total} sheets, ${total - dead} reached, ${dead} unreached`);
}
