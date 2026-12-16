// Run privately after collection. Do not copy the key alongside the review page.
import { readFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';

export const KINDS = ['patrol_cop', 'contractor', 'robot_thug', 'robot_gunner'];
export const MODES = ['path', 'shape', 'scene'];
const ANSWERS = [...KINDS, 'unsure'];
const load = path => JSON.parse(readFileSync(path, 'utf8'));

function counts() {
  return {
    responses: 0, correct: 0, percent: null, target: 'pending',
    confusion: Object.fromEntries(ANSWERS.map(name => [name, 0])),
  };
}

function tally(row, correct, guess) {
  row.responses++;
  row.confusion[guess]++;
  if (guess === correct) row.correct++;
}

function summarize(row) {
  if (row.responses) row.percent = Math.round(1000 * row.correct / row.responses) / 10;
  if (row.responses >= 20) row.target = row.correct * 5 >= row.responses * 4 ? 'met' : 'missed';
}

export function score(key, sessions) {
  if (key.schema !== 'rtai.cast-key/1') throw Error('Wrong answer key');
  const seen = new Set();
  const groups = new Map();
  for (const kind of KINDS) {
    for (const mode of MODES) {
      groups.set(kind + '/' + mode, {
        kind, mode, ...counts(),
        display: { native: 0, reduced: 0 },
        byScale: { native: counts(), reduced: counts() },
      });
    }
  }
  for (const { schema, session, panel, replies } of sessions) {
    if (schema !== 'rtai.cast-review/1' || key.panel !== panel) throw Error('Wrong panel');
    if (!/^[0-9a-f]{24}$/.test(session) || seen.has(session)) throw Error('Invalid or duplicate session');
    seen.add(session);
    const assigned = new Set();
    if (replies.length !== groups.size) throw Error('Incomplete review');
    if (!key.decks.some(deck => deck.length === replies.length && replies.every(r => deck.includes(r.id)))) {
      throw Error('Mixed decks');
    }
    for (const { id, answer, plays, scale } of replies) {
      const row = key.items[id];
      if (!row || !ANSWERS.includes(answer) || !Number.isInteger(plays) || plays < 1) {
        throw Error('Bad answer or skipped clip');
      }
      if (!Number.isInteger(scale) || scale < 1 || scale > 100) throw Error('Invalid playback scale');
      const claim = row.kind + '/' + row.mode;
      const group = groups.get(claim);
      if (!group || assigned.has(claim)) throw Error('Repeated or unknown role');
      assigned.add(claim);
      const size = scale === 100 ? 'native' : 'reduced';
      group.display[size]++;
      tally(group, row.kind, answer);
      tally(group.byScale[size], row.kind, answer);
    }
  }
  for (const row of groups.values()) {
    summarize(row);
    summarize(row.byScale.native);
    summarize(row.byScale.reduced);
  }
  return {
    panel: key.panel, sessions: seen.size,
    caution: 'Confirm one independent person per session. Scores do not update any waiver.',
    rows: [...groups.values()],
  };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const [, , path, ...responses] = process.argv;
  if (!path) throw Error('Use node score.mjs path/to/private-key.json [response.json ...]');
  console.log(JSON.stringify(score(load(path), responses.map(load)), null, 2));
}
