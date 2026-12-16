// The study page runs locally, including from file://. Never load external scripts or data.
import { readFileSync, writeFileSync, existsSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { execFileSync } from 'node:child_process';
import { readJson } from '../lib/repo.mjs';

const profiles = ['still', 'chase', 'strike', 'circle', 'retreat', 'pilot'];

export function validateStudy(log, bosses) {
  if (log.schema !== 'gtai.boss3d_study/1' || log.rows.length !== bosses.length * profiles.length) {
    throw Error('Incomplete study');
  }
  for (const { id, steps } of bosses) {
    for (const profile of profiles) {
      const row = log.rows.find(r => r.boss === id && r.profile === profile);
      const invalid = () => Error('Missing or inconsistent study data for ' + id + '/' + profile);
      if (!row?.moves.length || row.at.length !== row.moves.length || row.why.length !== row.at.length ||
          !row.samples?.length || row.samples.at(-1)[0] !== row.steps) throw invalid();
      let previous = 0;
      for (const [i, move] of row.moves.entries()) {
        if (!steps.some(s => s.id === move) || !(row.at[i] > previous && row.at[i] <= row.steps)) throw invalid();
        previous = row.at[i];
      }
      previous = 0;
      for (const sample of row.samples) {
        if (sample.length !== 11 || !Array.isArray(sample[9]) || !(sample[0] > previous)) throw invalid();
        previous = sample[0];
      }
    }
  }
}

function matchesFilm(path, finish, reviewTime) {
  // Identical pilot duration alone cannot identify an older animation pass.
  if (!existsSync(path) || statSync(path).mtimeMs < reviewTime) return false;
  try {
    const n = execFileSync('ffprobe', ['-v', 'error', '-select_streams', 'v:0',
      '-show_entries', 'stream=nb_frames', '-of', 'csv=p=0', path], { windowsHide: true });
    return Number(n) === finish + 319;
  } catch {
    return false;
  }
}

export function writeStudy(folder, log, bosses) {
  validateStudy(log, bosses);
  const optional = file => existsSync(join(folder, file));
  const review = optional('review/runs.json') ? readJson(join(folder, 'review/runs.json')) : {};
  const runs = [];
  if (review.schema === 'gtai.boss3d_review/1') {
    const reviewTime = statSync(join(folder, 'review/runs.json')).mtimeMs;
    for (const r of review.runs) {
      const pilot = log.rows.find(row => row.boss === r.boss && row.profile === 'pilot');
      if (pilot?.steps !== r.finish || pilot.hull !== 0 || !/^[a-z_]+$/.test(r.art)) continue;
      const path = 'review/' + r.boss + '/' + r.art + '/';
      const frames = Object.fromEntries(Object.entries(r.frames).filter(([key]) =>
        /^[a-z_]+$/.test(key) && optional(path + key + '.png')));
      if (!frames.reveal) continue;
      const file = r.boss + '-' + r.art + '.mp4';
      runs.push({ ...r, frames, path, film: matchesFilm(join(folder, file), r.finish, reviewTime) ? file : '' });
    }
  }
  const links = [
    ['Compare styles', 'review/index.html'], ['Training aids', 'training/index.html'],
    ['Side missions', '../field/index.html'], ['10 campaign modes', '../genres/index.html'],
    ['Earlier fights', '../servo3d/cycle3.html'], ['Style library', '../../docs/bosses/styles/README.md'],
    ['Combat guide', '../../docs/bosses/combat3d.md'],
  ].filter(([, file]) => optional(file));
  const data = { rows: log.rows, runs, links, bosses: bosses.map(({ id, style }) => [id, style]) };
  const page = readFileSync(new URL('./boss3d_study.html', import.meta.url), 'utf8');
  const html = page.replace('/*DATA*/', () => JSON.stringify(data).replaceAll('<', '\\u003c'));
  const output = join(folder, 'index.html');
  writeFileSync(output, html);
  return output;
}
