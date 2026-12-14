// The pure half of tools/night/play_pass.mjs: one run's anomalies from its judged log, hitch summary and play-watch
// episodes (dev/play_watch), the lane each anomaly goes to, and the report: a table a player's eye would make,
// then one line per lane. No Godot, no clock: play_pass.test.mjs pins it on planted runs.
const EXIT_NOISE = /still in use at exit|Pages in use exist at exit|were leaked at exit|was leaked\./;
const TICK_S = 1 / 60;
/** A stutter a player notices: this many frames over 25 ms after the warm-up, or one this long. Fewer and shorter
 *  ones (a shader compiled on first use, a neighbour's burst on a shared machine) stay in the table only. */
export const SPIKE = { frames: 20, ms: 100 };

/** The first lane of `[[regex, lane]...]` whose pattern matches `text`, else null. */
export const laneOf = (rows, text) => rows.find(([re]) => new RegExp(re).test(text ?? ''))?.[1] ?? null;

const secs = (ticks) => Math.round(ticks * TICK_S * 10) / 10;

/** The nodes behind a run's worst frames (NodeSpans `worst_frames`: per frame the cost of each node): per node that
 *  was the costliest of a worst frame, how many such frames and its worst ms, costliest first. */
export function spansTop(doc, max = 3) {
  const by = new Map();
  for (const w of doc?.worst_frames ?? []) {
    const [label, ms] = Object.entries(w.top ?? {}).sort((a, b) => b[1] - a[1])[0] ?? [];
    if (!label || ms < 10) continue;
    const name = label.replace(/^draw: /, '');
    // `Node2D in gauntlet_floor.gd`: a plain node drawn by a script's child: the script names its owner
    const row = by.get(label) ?? { label: name, file: / in (\S+\.gd)$/.exec(name)?.[1] ?? name, n: 0, ms: 0 };
    row.n += 1;
    row.ms = Math.max(row.ms, ms);
    by.set(label, row);
  }
  return [...by.values()].sort((a, b) => b.ms - a.ms).slice(0, max);
}

/** One run as anomalies: [{kind, lane, text}]. `owner(at)` names a failing line's lane (ownerOf); `nodeLane(file)`
 *  the lane of a script by its folder, for a stutter that `--spans` traced to a node. */
export function anomalies(r, watch, { foeLanes = [], modeLanes = [], owner = () => null, spans = null, nodeLane = () => null } = {}) {
  const out = [];
  const modeLane = laneOf(modeLanes, r.id);
  const first = r.first?.startsWith(r.state) ? r.first.slice(r.state.length).replace(/^:\s*/, '') : r.first;
  if (r.state !== 'ok') out.push({ kind: 'run', lane: owner(r.at)?.lane ?? modeLane, text: `${r.state}${first ? `: ${first.slice(0, 120)}` : ''}${r.at ? ` at ${r.at}` : ''}` });
  const errors = [...new Set((r.errors ?? []).filter((l) => !EXIT_NOISE.test(l)))];
  for (const line of errors.slice(0, 3)) {
    const at = r.errorAt?.[line] ?? null;
    const o = owner(at);
    out.push({ kind: 'error', lane: o?.older ? 'base' : (o?.lane ?? modeLane), text: `error line \`${line.slice(0, 110)}\`${at ? ` at ${at}` : ''}${o?.older ? ' (older than the night)' : ''}` });
  }
  if (errors.length > 3) out.push({ kind: 'error', lane: modeLane, text: `${errors.length - 3} more error line(s)` });
  const h = r.hitches;
  if (h?.settled && (h.settled >= SPIKE.frames || h.worst.ms >= SPIKE.ms)) {
    const top = spansTop(spans);
    const by = top.length ? `; the worst frames' costliest node: ${top.map((t) => `${t.label} ${Math.round(t.ms)} ms${t.n > 1 ? ` (x${t.n})` : ''}`).join(', ')}` : '';
    out.push({ kind: 'spike', lane: (top[0] && nodeLane(top[0].file)) || modeLane, text: `${h.settled} frame(s) over 25 ms after the warm-up, worst ${Math.round(h.worst.ms)} ms (${h.worst.cause}, tick ${h.worst.tick})${by}` });
  }
  if (!watch) return out;
  const by = new Map();
  for (const e of watch.episodes ?? []) {
    const lane = e.kind === 'quiet' ? modeLane : laneOf(foeLanes, e.foe) ?? modeLane;
    const foe = e.kind === 'quiet' ? (e.foes ? 'alive' : 'none') : e.foe ?? null;
    const key = `${e.kind}|${foe ?? ''}|${lane}`;
    const row = by.get(key) ?? { kind: e.kind, foe, lane, n: 0, longest: 0, first: e.tick, wall: 0 };
    row.n += 1;
    row.longest = Math.max(row.longest, e.ticks);
    if (e.at_wall) row.wall += 1;
    by.set(key, row);
  }
  for (const row of by.values()) out.push({ kind: row.kind, lane: row.lane, text: say(row) });
  if (watch.dropped) out.push({ kind: 'note', lane: modeLane, text: `${watch.dropped} more episode(s) past the cap` });
  return out;
}

function say(row) {
  const many = `${row.n} time(s), the longest ${secs(row.longest)} s, first at ${secs(row.first)} s`;
  if (row.kind === 'idle_in_reach') return `a ${row.foe} stood idle in reach of Rivet (no step, tell, swing or shot, Rivet unhurt): ${many}`;
  if (row.kind === 'still_out_of_reach') return `a ${row.foe} stood still out of reach${row.wall ? ` (${row.wall} at a wall)` : ''}: ${many}`;
  if (row.kind === 'quiet') return `nothing happened (nobody hurt, no tell, swing or shot, nobody arriving)${row.foe === 'none' ? ' with no foe alive (between waves?)' : ' with foes alive'}: ${many}`;
  return `${row.kind}: ${many}`;
}

/** The case again with the night off: smoke.json's off arm in place of the on arm's flags. */
export function offCase(c, smoke) {
  const on = new Set(smoke.arms.on);
  return { ...c, arm: 'off', key: `${c.id}@off`, flags: [...c.flags.filter((f) => !on.has(f)), ...smoke.arms.off] };
}

/** Marks each anomaly of `row` that the off run shows too (`alsoOff`): the same kind and foe, the same error line,
 *  or spikes in both. */
export function markBase(row, off) {
  const head = (a) => (a.kind === 'error' || a.kind === 'run' ? a.text : a.text.split(':')[0]);
  const same = (a, b) => a.kind === b.kind && (a.kind === 'spike' || head(a) === head(b));
  for (const a of row.anomalies) a.alsoOff = off.anomalies.some((b) => same(a, b));
  row.off = { key: off.key, state: off.state, anomalies: off.anomalies.length };
}

/** The report: the verdict counts, the table (one row a run), then one line a lane. */
export function report({ rows, head, covers = [] }) {
  const all = rows.flatMap((r) => r.anomalies.map((a) => ({ ...a, run: r.key })));
  const lanes = new Map();
  for (const a of all) lanes.set(a.lane ?? 'unowned', [...(lanes.get(a.lane ?? 'unowned') ?? []), a]);
  const p = [`# Play-pass ${head.when}`, '', `\`${line(rows, all)}\``, '', `Tree \`${head.tree}\` at \`${head.sha}\`, windowed, ${head.flags}, ${head.frames} frames (${secs(head.frames)} s) a run with the bot playing, ${head.seconds} s in all.`, ''];
  for (const c of covers) p.push(`- ${c}`);
  p.push('', '## One line a lane', '');
  for (const [lane, list] of [...lanes.entries()].sort()) p.push(`- **${lane}**: ${list.map((a) => `${a.run}: ${a.text}${a.alsoOff ? ' (also with the night off: not the night\'s)' : ''}`).join('; ')}`);
  if (!all.length) p.push('Nothing a player would notice by these five checks.');
  p.push('', '## Every run', '', '| run | state | s | watched s | idle in reach | still far (at a wall) | quiet 10 s | longest s: idle, still, quiet | error lines | spikes > 25 ms |', '|---|---|---|---|---|---|---|---|---|---|');
  for (const r of rows) {
    const n = (k) => r.anomalies.filter((a) => a.kind === k).length;
    const ep = (k) => (r.watch?.episodes ?? []).filter((e) => e.kind === k);
    const far = ep('still_out_of_reach');
    p.push(`| ${r.key} | ${r.state} | ${r.seconds} | ${r.watch ? secs(r.watch.ticks) : 'no watch'} | ${ep('idle_in_reach').length} | ${far.length} (${far.filter((e) => e.at_wall).length}) | ${ep('quiet').length} | ${r.watch?.longest ? ['idle_in_reach', 'still_out_of_reach', 'quiet'].map((k) => secs(r.watch.longest[k] ?? 0)).join(', ') : '-'} | ${n('error')} | ${r.hitches?.settled ?? '-'} |`);
  }
  p.push('', `Checks: a foe idle within 1.6 m of Rivet for 3 s while he loses nothing; a foe still for 5 s out of reach, beyond 3 m or pressed to a wall (a solid within 0.35 m of its body); 10 s of no fight (nobody hurt, no tell, swing or shot, nobody arriving or falling; foes walking about and Rivet's own regen do not count); error lines (Godot's exit leak lines left out); frames over 25 ms after the warm-up of the game's own cause (a lane line from ${SPIKE.frames} such frames or one of ${SPIKE.ms} ms; fewer stay in the table). "no watch": the entry has no arena session (quest 1, the city, the lanes' own scenes): errors and spikes only.`);
  return `${p.join('\n')}\n`;
}

export function line(rows, all = rows.flatMap((r) => r.anomalies)) {
  const failed = rows.filter((r) => r.state !== 'ok').length;
  const count = (k) => all.filter((a) => a.kind === k).length;
  return `play-pass: ${failed ? 'FAIL' : 'DONE'}: ${rows.length} run(s), ${failed} failed; idle-in-reach ${count('idle_in_reach')}, still-far ${count('still_out_of_reach')}, quiet ${count('quiet')}, error lines ${count('error')}, runs with spikes ${count('spike')}`;
}
