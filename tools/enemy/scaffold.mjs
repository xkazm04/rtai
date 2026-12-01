// Starting a new kind and reading one kind's pipeline: `register.mjs --new=<id> [--art=<prefix>]`
// adds an in_pipeline row with every stage `fail` ("not started"); `--kind=<id>` prints that
// kind's stages, each open one with the stage's `how` (its command and bar).
import { STAGE_IDS } from './merge.mjs';

/** The register with a new in_pipeline row for `id` (rows stay in enemies.json order when known). */
export function addKind(register, id, art = id, order = []) {
  if (!/^[a-z][a-z0-9_]*$/.test(id)) throw new Error(`kind id ${id}: snake_case only`);
  if (register.kinds.some((k) => k.id === id)) throw new Error(`kind ${id} already has a register row`);
  const stages = Object.fromEntries(STAGE_IDS.map((s) => [s, { note: 'not started', state: 'fail' }]));
  const kinds = [...register.kinds, { art, id, stages, status: 'in_pipeline' }];
  const rank = (k) => (order.includes(k.id) ? order.indexOf(k.id) : order.length);
  kinds.sort((a, b) => rank(a) - rank(b));
  return { ...register, kinds };
}

/** One kind's pipeline as text lines: a header, then every stage; open stages carry their `how`. */
export function kindLines(register, result, id) {
  const row = result.rows.find((r) => r.kind === id);
  if (!row) return [`no register row for ${id}: node tools/enemy/register.mjs --new=${id}`];
  const how = Object.fromEntries(register.stages.map((s) => [s.id, s.how]));
  const open = STAGE_IDS.filter((s) => row.stages[s].effective !== 'pass');
  const out = [`${id} (${row.status}): ${STAGE_IDS.length - open.length} of ${STAGE_IDS.length} stages pass`];
  for (const s of STAGE_IDS) {
    const c = row.stages[s];
    const why = c.reason || c.detail;
    out.push(`  ${c.effective.padEnd(6)} ${s}${why ? `: ${why}` : ''}`);
    if (c.effective !== 'pass') out.push(`         how: ${how[s]}`);
  }
  if (row.failing.length) out.push(...row.failing.map((f) => `  ISSUE ${f}`));
  return out;
}
