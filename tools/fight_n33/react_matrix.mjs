import { execFileSync, spawnSync } from 'node:child_process';
import { cp, mkdir, mkdtemp, open, readFile, unlink, writeFile } from 'node:fs/promises';
import { dirname, join, relative, resolve, sep } from 'node:path';
import { pathToFileURL } from 'node:url';
import { setTimeout as delay } from 'node:timers/promises';
import { ROOT } from '../lib/repo.mjs';
import { runGodot, SCRIPT_ERROR } from '../lib/godot.mjs';

const evidence = join(ROOT, 'evidence/n33-fight/03-matrix');
const scratch = join(ROOT, 'build/fight_n33');
const hitOffsets = [0, 2, 6, 12, 24];
const deathOffsets = [0, 6, 15, 30, 50, 70, 90];
const json = async (file) => JSON.parse(await readFile(file, 'utf8'));
const save = (file, doc) => writeFile(file, JSON.stringify(doc, null, 2) + '\n');
const git = (...args) => execFileSync('git', args, { cwd: ROOT, encoding: 'utf8' }).trim();

// A private index exports only the named commit's project. Reuse local import artifacts
// and the installed extension; the source tree and the shared worktree index stay separate.
async function pinnedProject(work, rev) {
  const cwd = join(work, 'revision');
  await mkdir(cwd);
  const env = { ...process.env, GIT_INDEX_FILE: join(work, 'capture.index') };
  const options = { cwd: ROOT, env, maxBuffer: 32 * 1024 * 1024 };
  execFileSync('git', ['read-tree', rev], options);
  const files = execFileSync('git', ['ls-files', '-z', '--', 'project'], options);
  execFileSync('git', ['checkout-index', '-z', '--stdin', '--prefix=' + cwd.replaceAll('\\', '/') + '/'],
    { ...options, input: files });
  for (const name of ['.godot', 'native/bin', 'dev/fight_n33/matrix']) {
    await cp(join(ROOT, 'project', name), join(cwd, 'project', name), { recursive: true });
  }
  return cwd;
}

export async function roster(rev) {
  const table = (name) => {
    const path = 'project/data/tables/' + name + '.json';
    return rev ? JSON.parse(git('show', rev + ':' + path)) : json(join(ROOT, path));
  };
  const [bonuses, rules, enemies, guns] = await Promise.all([
    table('gauntlet_bonuses'), table('gauntlet'), table('enemies'), table('weapons'),
  ]);
  const grants = bonuses.rows.filter(r => r.kind === 'weapon' && r.enabled !== false).map(r => r.ref);
  const kinds = enemies.archetypes.filter(r => !rules.roster_exclude.includes(r.id) &&
    (r.tier ?? rules.tier_map[r.id]) >= 1 && (r.tier ?? rules.tier_map[r.id]) <= rules.tier_unlock_wave.length);
  const weapons = [...new Set(['claw', ...grants, 'assault-rifle'])];
  const melee = new Set(['claw', 'katana', 'plasma_sword', 'chainsaw', 'electro_baton']);
  for (const id of grants) {
    if (!melee.has(id) && !guns.weapons.some(r => r.id === id)) throw Error('Unresolved grant ' + id);
  }
  // The default run is the gauntlet roster; --kinds= may name any enemies.json kind (an
  // in_pipeline kind held in roster_exclude, or one only a stage spawns; n35 coverage V4).
  return { weapons, kinds: kinds.map(r => r.id), known: enemies.archetypes.map(r => r.id),
    groups: Object.fromEntries(enemies.archetypes.map(r => [r.id, r.body])) };
}

export function parseArgs(argv, catalog) {
  const opts = {};
  for (const arg of argv) {
    const match = /^--(weapons|kinds|ppm|label|rev|out|game-flags)=(.+)$/.exec(arg);
    if (!match || Object.hasOwn(opts, match[1])) throw Error('Invalid or repeated option ' + arg);
    opts[match[1]] = match[2];
  }
  const label = opts.label ?? 'before';
  if (!/^[a-z0-9][\w-]*$/i.test(label)) throw Error('Invalid label ' + label);
  const ppm = opts.ppm ?? '64';
  if (!['32', '64'].includes(ppm)) throw Error('Expected --ppm=32 or 64');
  function select(key) {
    if (!opts[key]) return [...catalog[key]];
    const ids = opts[key].split(',');
    const allowed = key === 'kinds' ? catalog.known ?? catalog.kinds : catalog[key];
    if (ids.some(id => !allowed.includes(id)) || new Set(ids).size !== ids.length) {
      throw Error('Unknown or duplicate ' + key + ': ' + opts[key]);
    }
    return ids;
  }
  const out = resolve(ROOT, opts.out ?? join(evidence, label));
  if (![evidence, join(ROOT, 'build'), join(ROOT, 'evidence')].some(root => out.startsWith(root + sep))) {
    throw Error('Output must be under the worktree build/ or evidence/ directory');
  }
  return { label, ppm: Number(ppm), out, rev: opts.rev, gameFlags: (opts['game-flags'] ?? '').split(',').filter(Boolean), weapons: select('weapons'), kinds: select('kinds') };
}

export const planCells = (weapons, kinds) => weapons.flatMap(weapon => kinds.map(kind => ({ weapon, kind })));

export function mergeScores(plan, saved = {}) {
  const cells = { ...saved };
  for (const { weapon, kind } of plan) {
    const key = weapon + '/' + kind;
    cells[key] = { hit: null, reaction: null, death: null, ...cells[key] };
    for (const field of ['hit', 'reaction', 'death']) {
      const score = cells[key][field];
      if (score !== null && (!Number.isInteger(score) || score < 0 || score > 3)) throw Error('Invalid score ' + key);
    }
  }
  return cells;
}

export function sheetGroups(kinds, groups, ppm, rows = []) {
  const columns = Math.max(hitOffsets.length, deathOffsets.length);
  const widths = Object.fromEntries(kinds.map(kind => [kind, columns * 3 * ppm + 8]));
  for (const { kind, hit, death } of rows) {
    for (const take of [hit, death]) {
      if (take.tile_px) widths[kind] = Math.max(widths[kind], columns * take.tile_px[0] + 8);
    }
  }
  const limit = 8000 - 152;
  if (kinds.reduce((sum, id) => sum + widths[id], 0) <= limit) return [kinds];
  const sheets = [];
  for (const body of new Set(kinds.map(id => groups[id]))) {
    let page = [], used = 0;
    for (const id of kinds.filter(id => groups[id] === body)) {
      if (page.length && used + widths[id] > limit) {
        sheets.push(page);
        page = [];
        used = 0;
      }
      page.push(id);
      used += widths[id];
    }
    sheets.push(page);
  }
  return sheets;
}

export async function withLaneLock(work) {
  const path = join(ROOT, 'build/n31/godot.lock');
  await mkdir(dirname(path), { recursive: true });
  const stamp = new Date().toTimeString().slice(0, 5);
  const owner = '03a ' + process.pid + ' ' + stamp;
  let lock;
  while (!lock) {
    try { lock = await open(path, 'wx'); }
    catch (err) { if (err.code !== 'EEXIST') throw err; await delay(1500); }
  }
  try {
    await lock.writeFile(owner);
    return await work();
  } finally {
    await lock.close();
    if ((await readFile(path, 'utf8')) === owner) await unlink(path);
  }
}

function compose(...args) {
  const r = spawnSync('python', [join(ROOT, 'tools/fight_n33/react_matrix_sheet.py'), ...args], {
    cwd: ROOT, stdio: 'inherit',
  });
  if (r.error || r.status !== 0) throw Error('Compositor failed: ' + (r.error?.message ?? r.status));
}

async function main() {
  const argv = process.argv.slice(2);
  const pin = argv.find(arg => arg.startsWith('--rev='))?.slice('--rev='.length);
  const rev = git('rev-parse', '--verify', '--end-of-options', (pin ?? 'HEAD') + '^{commit}');
  const catalog = await roster(pin ? rev : undefined);
  const opts = parseArgs(argv, catalog);
  process.env.APPDATA = 'C:/Users/kazda/kiro/gtai-n33/appdata/fight';
  process.env.GODOT_BIN = 'C:/Users/kazda/kiro/gtai-spike/tools/godot/Godot_v4.7.2-stable_win64_console.exe';
  await mkdir(scratch, { recursive: true });
  const work = await mkdtemp(join(scratch, opts.label + '-'));
  const started = Date.now();
  const cwd = opts.rev ? await pinnedProject(work, rev) : ROOT;
  if (opts.rev && rev !== git('rev-parse', 'HEAD')) {
    const result = await withLaneLock(() => runGodot(['--import'], { cwd, name: 'react-matrix-import' }));
    if (result.status !== 0 || SCRIPT_ERROR.test(result.out)) throw Error(result.out);
  }
  const rows = [];
  const timings = {};
  for (const weapon of opts.weapons) {
    const res = await withLaneLock(() => runGodot([
      '--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440', '--resolution', '800x480',
      '--fixed-fps', '60', '--disable-vsync', 'res://dev/fight_n33/matrix/react_matrix.tscn', '--',
      '--weapon=' + weapon, '--kinds=' + opts.kinds.join(','), '--ppm=' + opts.ppm, '--out=' + work, ...opts.gameFlags,
    ], { cwd, name: 'react-matrix-' + weapon, headless: false, timeoutMs: 12 * 60000, stopOn: SCRIPT_ERROR }));
    await writeFile(join(work, weapon + '.log'), res.out);
    if (res.status !== 0 || SCRIPT_ERROR.test(res.out)) {
      throw Error(weapon + ' capture failed: ' + work + '\n' + res.out.split('\n').slice(-35).join('\n'));
    }
    const captured = await json(join(work, weapon + '.json'));
    if (captured.length !== opts.kinds.length || captured.some((r, i) =>
      r.weapon !== weapon || r.kind !== opts.kinds[i] || !r.hit || !r.death ||
      r.hit.contact_tick < 0 || r.hit.last_frame_tick !== r.hit.contact_tick + hitOffsets.at(-1) ||
      r.death.death_tick < 0 || r.death.last_frame_tick !== r.death.death_tick + deathOffsets.at(-1) ||
      r.death.hp_final !== 0)) {
      throw Error('Incomplete capture ' + weapon);
    }
    timings[weapon] = res.durationMs / 1000;
    rows.push(...captured);
    console.log(weapon + ': ' + captured.length + ' cells in ' + timings[weapon].toFixed(1) + ' s');
  }
  const scoreDir = opts.out.startsWith(evidence + sep) ? evidence : dirname(opts.out);
  const scoresPath = join(scoreDir, 'scores_' + opts.label + '.json');
  let saved = {};
  try { saved = await json(scoresPath); } catch (err) { if (err.code !== 'ENOENT') throw err; }
  const cells = mergeScores(rows, saved);
  await mkdir(opts.out, { recursive: true });
  await save(scoresPath, cells);
  const doc = { schema: 'gtai.react-matrix/1', label: opts.label, rev, ppm: opts.ppm, tilt: 70,
    seed: 1, weapons: opts.weapons, kinds: opts.kinds, sheets: sheetGroups(opts.kinds, catalog.groups, opts.ppm, rows),
    hit_offsets: hitOffsets, death_offsets: deathOffsets, weapon_seconds: timings, cells: rows };
  await save(join(opts.out, 'cells.json'), doc);
  compose(opts.out, scoresPath, work);
  doc.total_seconds = (Date.now() - started) / 1000;
  await save(join(opts.out, 'cells.json'), doc);
  console.log(relative(ROOT, opts.out) + ': ' + rows.length + ' cells in ' + doc.total_seconds + ' s');
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  main().catch(err => { console.error(err.message); process.exitCode = 1; });
}
