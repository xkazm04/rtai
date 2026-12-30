#!/usr/bin/env node
// Which scenarios a change reaches (09 CH-08): the unit test map's one-hop reach index (reach_index.mjs)
// with the scenario files as targets, plus every changed scenario itself. FULL (all scenarios) for the
// same reasons as the unit map: autoloads, tests/support, other schemas, project.godot, addons.
// A scenario can also name what it watches, for files it reaches only through the game it plays: lines
// `## Watches: features/gauntlet/ data/tables/gauntlet.json ...`, path beginnings under project/.
//   node tools/tests/scenario_map.mjs [<paths>] [--history[=200]]
import { readFileSync, readdirSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { PROJECT } from '../lib/repo.mjs';
import { reachOf, realReachIndex } from './reach_index.mjs';
import { changedFiles, gitHistory } from './test_map.mjs';

const SCENARIO = /^project\/tests\/scenarios\/(scenario_[^/]+)\.gd$/;
/** What an unreached change runs instead of every scenario: the three replay digests (SIM-05), the
 *  gunfight and the reaction line: the broad sim paths, about 10 s together. */
export const SMOKE = ['city_replay', 'gunplay_fight', 'moves_replay', 'react_line', 'replay_60s'];
const UNREACHED = /no test (mentions|reaches|reached)/;
export const shortName = (local) => local.replace(/^.*\/scenario_/, '').replace(/\.gd$/, '');

/** The path beginnings (under project/) a scenario's `## Watches:` lines name. */
export const watchesOf = (text) => [...text.matchAll(/^## Watches: (.+)$/gm)].flatMap((m) => m[1].trim().split(/\s+/));

/** The scenarios whose `## Watches:` lines cover one of the changed paths. */
function watchers(changed, tests) {
  const paths = changed.map((p) => p.replace(/\\/g, '/')).filter((p) => p.startsWith('project/') && !/\.(uid|import|md)$/.test(p))
    .map((p) => p.slice('project/'.length));
  return Object.keys(tests).filter((t) => watchesOf(tests[t]).some((w) => paths.some((p) => p.startsWith(w))));
}

/** {tests: {tests/scenarios/scenario_x.gd: text}, classNames, reach} */
export function scenarioIndex() {
  const dir = join(PROJECT, 'tests', 'scenarios');
  const tests = Object.fromEntries(readdirSync(dir).filter((n) => /^scenario_.*\.gd$/.test(n))
    .map((n) => [`tests/scenarios/${n}`, readFileSync(join(dir, n), 'utf8')]));
  const classNames = (local) => {
    try { return [...readFileSync(join(PROJECT, local), 'utf8').matchAll(/^class_name\s+(\w+)/gm)].map((m) => m[1]); } catch { return []; }
  };
  let reach = null;
  return { tests, classNames, get reach() { return (reach ??= realReachIndex()); } };
}

/** Pure given `index`. {full: reason|null, names: [short scenario names], notes} */
export function mapScenarios(changed, index) {
  const own = changed.map((p) => SCENARIO.exec(p.replace(/\\/g, '/'))).filter(Boolean).map((m) => `tests/scenarios/${m[1]}.gd`);
  const rest = changed.filter((p) => !SCENARIO.test(p.replace(/\\/g, '/')));
  const r = reachOf(rest, index);
  const notes = r.notes.filter((n) => !/scenario code: run_scenarios covers it/.test(n));
  const hit = [...new Set([...own.filter((t) => t in index.tests), ...Object.keys(r.reached).filter((t) => t in index.tests),
    ...watchers(changed, index.tests)])].sort();
  if (r.full && UNREACHED.test(r.full)) {
    // the unit map's 'no test mentions it' is FULL for units; for scenarios it is the smoke set
    notes.push(`${r.full}: the smoke set runs (${SMOKE.join(' ')})`);
    return { full: null, names: [...new Set([...hit.map(shortName), ...SMOKE])].sort(), notes };
  }
  return { full: r.full, names: hit.map(shortName), notes };
}

function cliHistory(n, index) {
  const sizes = [];
  let full = 0;
  const total = Object.keys(index.tests).length;
  for (const c of gitHistory(n)) {
    if (!c.files.some((p) => p.startsWith('project/') && !/\.(uid|import|md)$/.test(p))) continue;
    const r = mapScenarios(c.files, index);
    if (r.full) full++;
    sizes.push(r.full ? total : r.names.length);
  }
  sizes.sort((a, b) => a - b);
  const median = sizes.length ? sizes[Math.floor(sizes.length / 2)] : 0;
  console.log(`last ${n} non-merge commits; commits touching project/: ${sizes.length}`);
  console.log(`FULL: ${full} (${sizes.length ? Math.round((100 * full) / sizes.length) : 0}%); median scenarios selected: ${median} of ${total}`);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const args = process.argv.slice(2);
  const index = scenarioIndex();
  const hist = args.find((a) => a === '--history' || a.startsWith('--history='));
  if (hist) {
    cliHistory(Number(hist.split('=')[1] ?? 200) || 200, index);
    process.exit(0);
  }
  const paths = args.filter((a) => !a.startsWith('--'));
  const r = mapScenarios(paths.length ? paths : changedFiles(), index);
  r.notes.forEach((x) => console.log(`note: ${x}`));
  console.log(r.full ? `FULL: ${r.full}` : `${r.names.length} scenario(s): ${r.names.join(' ')}`);
}
