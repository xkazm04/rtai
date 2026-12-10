// n37 torque: the grounding numbers of a filmed boss take (project/dev/n37_torque/torque_take.gd,
// probe.json gtai.boss-take/1). A boss "flies over the floor" when his body travels and no drawn foot
// holds the ground. Three numbers, all from what the card drew each tick:
//   slide_k        ground the planted sole slid / ground the body covered, over the walking ticks whose
//                  support foot did not change (0 = planted, 1 = the sole moves with the body)
//   no_step_share  share of moving ticks with no stepping pose: off the walk or run sheet and no move pose
//                  of his own (`moves.pose`), or a walk cell frozen for HOLD ticks
//   m_per_cycle    metres covered per walk cycle (8 drawings), to hold against the drawn stride
// node tools/bosses/ground.mjs <take dir>... [--json]
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';

export const MOVING_MPS = 1.5;
export const HOLD = 12;
const TICK = 1 / 60;
const STEP_SHEET = /walk|run/;
const dist = (a, b) => Math.hypot(a[0] - b[0], a[1] - b[1]);
const round = (v, n = 3) => (Number.isFinite(v) ? +v.toFixed(n) : null);

/** The numbers of one take's rows. */
export function ground(rows) {
  let moving = 0; let noStep = 0; let slid = 0; let covered = 0; let walked = 0; let cells = 0; let posed = 0; let sinceCell = HOLD;
  const by = {};
  for (let i = 1; i < rows.length; i++) {
    const a = rows[i - 1]; const b = rows[i];
    if (b.tick !== a.tick + 1) { sinceCell = HOLD; continue; }
    const d = dist(a.pos, b.pos);
    const sheet = b.card?.sheet ?? '';
    const stepSheet = STEP_SHEET.test(sheet);
    const sameSheet = a.card?.sheet === sheet;
    const changed = stepSheet && sameSheet && a.card.cell[1] !== b.card.cell[1];
    sinceCell = changed ? 0 : sinceCell + 1;
    if (d / TICK < MOVING_MPS) continue;
    moving++;
    const pose = b.moves?.pose ?? '';
    const what = pose || (b.dash ? 'dash' : b.attack || 'walk');
    by[what] ??= { ticks: 0, no_step: 0, m: 0 };
    by[what].ticks++; by[what].m += d;
    if (pose) { posed++; continue; }
    if (!stepSheet || sinceCell >= HOLD) { noStep++; by[what].no_step++; continue; }
    walked += d; cells += changed ? 1 : 0;
    const sameFoot = sameSheet && a.card.cell[0] === b.card.cell[0] && a.card.flip === b.card.flip
      && (a.card.cell[1] >> 2) === (b.card.cell[1] >> 2) && a.card.sole?.length && b.card.sole?.length;
    if (sameFoot) { slid += dist(a.card.sole, b.card.sole); covered += d; }
  }
  for (const k of Object.keys(by)) by[k].m = round(by[k].m, 1);
  return { ticks: rows.length, moving, posed, no_step: noStep, no_step_share: round(moving ? noStep / moving : 0),
    slide_k: round(covered ? slid / covered : NaN), m_per_cycle: round(cells ? (walked / cells) * 8 : NaN, 2), by };
}

export function readTake(dir) {
  const file = join(dir, 'probe.json');
  if (!existsSync(file)) throw new Error(`ground: no probe.json in ${dir}`);
  const probe = JSON.parse(readFileSync(file, 'utf8'));
  if (probe.schema !== 'gtai.boss-take/1' || !Array.isArray(probe.rows)) throw new Error(`ground: ${file} is not gtai.boss-take/1`);
  return probe.rows;
}

if (import.meta.url === pathToFileURL(process.argv[1] ?? '').href) {
  const dirs = process.argv.slice(2).filter((a) => !a.startsWith('--'));
  if (!dirs.length) { console.error('usage: node tools/bosses/ground.mjs <take dir>... [--json]'); process.exit(2); }
  for (const dir of dirs) {
    const g = ground(readTake(dir));
    if (process.argv.includes('--json')) console.log(JSON.stringify({ dir, ...g }));
    else console.log(`${dir}: moving ${g.moving}/${g.ticks} ticks, no stepping pose ${(g.no_step_share * 100).toFixed(1)} %, sole slide ${g.slide_k} of the ground covered, ${g.m_per_cycle} m per walk cycle, own poses ${g.posed}; by move ${JSON.stringify(g.by)}`);
  }
}
