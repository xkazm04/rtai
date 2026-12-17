#!/usr/bin/env node
// One uninterrupted select per run, plus a native-size one-minute montage.
// No retiming, simulated frames, overlays or music replacing game audio.
import { execFileSync } from 'node:child_process';
import { existsSync, renameSync, statSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { publish } from './studio.mjs';

const home = join(ROOT, 'build/studio');
const alternates = { '02': 8.45, '04': 22.4, servo: 0, kiln: 16.3, '01': 0, '05': 69.25 };

export function plan(phase, rows) {
  const parts = [];
  for (const { id, film, time, start } of rows) {
    if (!film || !Number.isFinite(start) || start < 0 || start + 6 > time) {
      throw Error('Six-second shot falls outside gameplay for ' + id);
    }
    const add = (at, length) => parts.push({ id, film, at, length });
    if (phase === '01') {
      if (!(alternates[id] >= 0 && alternates[id] + 4 <= time)) throw Error('Missing second shot for ' + id);
      if (id === '01' || id === 'servo') add(alternates[id], 4);
      add(start, 6);
      if (id !== '01' && id !== 'servo') add(alternates[id], 4);
    } else {
      add(start, id === 'servo' || id === 'kiln' ? 3 : 6);
    }
  }
  if (parts.reduce((sum, p) => sum + p.length, 0) !== 60) throw Error('One-minute reel needs every run');
  return parts;
}

export function probe(file, dimensions) {
  const text = execFileSync('ffprobe', ['-v', 'error', '-show_streams', '-of', 'json', file],
    { encoding: 'utf8', windowsHide: true });
  return checkStreams(JSON.parse(text).streams, file, dimensions);
}

export function checkStreams(streams, file, [width, height] = [1280, 800]) {
  const video = streams.find(s => s.codec_type === 'video');
  const audio = streams.find(s => s.codec_type === 'audio');
  if (video?.r_frame_rate !== '60/1' || video.width !== width || video.height !== height ||
      audio?.sample_rate !== '48000' || audio.channels !== 2) throw Error('Check stream format in ' + file);
  const frames = Number(video.nb_frames);
  const duration = Number(video.duration);
  if (!Number.isInteger(frames) || frames < 1 || !(Math.abs(duration * 60 - frames) <= .1) ||
      !(Math.abs(duration - Number(audio.duration)) <= .045)) throw Error('Check stream duration in ' + file);
  return video;
}

// The quiet office ambience and harbour beds disappeared between two combat
// shots. Fixed trims for this edit keep each sound's dynamics and leave the
// raw recordings alone. Remeasure the peaks after a new capture or in-point.
export function gain(film) {
  const match = /^cuts\/02\/(\w+)\/(play|alternate|servo-express|kiln-express)\.mp4$/.exec(film);
  if (!match) return 0;
  if (match[2] === 'alternate') return match[1] === '03' ? -4 : 0;
  return { '05': 12, '06': 4, '07': 6, '10': 5, servo: -3, kiln: -2 }[match[1]] ?? 0;
}

export function filters(parts) {
  const chains = [];
  const pads = [];
  for (const [i, { length }] of parts.entries()) {
    const n = Math.round(length * 60);
    const db = parts[i].db ?? gain(parts[i].film);
    if (!Number.isFinite(db) || Math.abs(db) > 24) throw Error('Invalid audio trim');
    chains.push('[' + i + ':v]trim=end_frame=' + n + ',settb=expr=1/60,setpts=N[v' + i + ']');
    chains.push('[' + i + ':a]atrim=end_sample=' + n * 800 + ',asetpts=N/SR/TB,' +
      'volume=' + db + 'dB,afade=t=in:st=0:d=0.018,afade=t=out:st=' + (length - .047) + ':d=0.04[a' + i + ']');
    pads.push('[v' + i + '][a' + i + ']');
  }
  chains.push(pads.join('') + 'concat=n=' + parts.length + ':v=1:a=1[out][mix]');
  return chains.join(';');
}

export function render(parts, output, folder = home, dimensions) {
  const args = ['-v', 'error', '-y'];
  for (const { film, at, length } of parts) {
    args.push('-threads', '1', '-ss', (Math.round(at * 60) / 60).toFixed(7),
      '-t', String(length + .25), '-i', join(folder, film));
  }
  const temp = output + '.' + process.pid + '.mp4';
  args.push('-filter_complex_threads', '4', '-filter_complex', filters(parts), '-map', '[out]', '-map', '[mix]');
  const run = codec => execFileSync('ffmpeg', [...args, ...codec, '-pix_fmt', 'yuv420p',
    '-c:a', 'aac', '-b:a', '256k', '-movflags', '+faststart', temp], { windowsHide: true });
  try {
    run(['-c:v', 'h264_nvenc', '-preset', 'p5', '-cq', '15', '-b:v', '0']);
  } catch {
    run(['-c:v', 'libx264', '-threads', '8', '-preset', 'fast', '-crf', '15']);
  }
  const expected = parts.reduce((sum, p) => sum + Math.round(p.length * 60), 0);
  if (Number(probe(temp, dimensions).nb_frames) !== expected) throw Error('Unexpected duration in ' + temp);
  renameSync(temp, output);
  console.log(output, expected + ' frames');
}

// The style switches within a continuous beat use the same clock on both
// sides of a cut. One break in Servo's pursuit keeps each boss at 30 s.
export function bossPlan() {
  const edit = (id, beats) => beats.map(([art, first, end]) => ({
    id, film: '../boss3d/' + id + '-' + art + '.mp4', at: first / 60, length: (end - first) / 60,
  }));
  return [...edit('servo', [
    ['express', 96, 237], ['edition', 237, 375], ['carbon', 375, 586], ['night', 586, 795],
    ['express', 924, 1280], ['edition', 1280, 1584], ['carbon', 1584, 1830], ['night', 1830, 2025],
  ]), ...edit('kiln', [
    ['night', 59, 227], ['carbon', 227, 362], ['express', 362, 492], ['edition', 492, 762],
    ['night', 762, 1126], ['carbon', 1126, 1449], ['edition', 1449, 1637], ['express', 1637, 1859],
  ])];
}

function workshop() {
  const parts = bossPlan();
  const sources = [...new Set(parts.map(p => p.film))];
  const proof = readJson(join(home, '../boss3d/review/runs.json')).runs;
  for (const film of sources) {
    const file = join(home, film);
    const video = probe(file);
    const take = proof.find(r => film.endsWith('/' + r.boss + '-' + r.art + '.mp4'));
    const times = parts.filter(p => p.film === film).map(p => Math.round((p.at + p.length) * 60));
    if (!take || Number(video.nb_frames) < Math.max(...times, take.finish) ||
        proof.some(r => r.boss === take.boss && JSON.stringify(r.frames) !== JSON.stringify(take.frames))) {
      throw Error('Confirm synchronized capture of ' + film);
    }
  }
  render(parts, join(home, 'workshop.mp4'));
}

export function alternatePlan(rows) {
  return rows.filter(r => r.alternateFilm && Number.isFinite(r.alternateStart)).map(row => {
    const { id, alternateStart: at, alternateFilm: film } = row;
    if (at < 0 || !row.alternate.some(step => step.tick > at * 60 && step.tick <= (at + 6) * 60)) {
      throw Error('Alternate cut misses its marked action for ' + id);
    }
    return { id, film, at, length: 6 };
  });
}

// All file names are relative to the sheet. Use integer frames so a downstream
// editor never loses a frame to decimal rounding or one-based review ticks.
export function timelines(phase, rows, montage, branches, combat) {
  const root = 'cuts/' + phase + '/';
  const edits = [[root + 'showreel.mp4', montage]];
  if (combat.length) edits.push(['workshop.mp4', combat]);
  for (const row of rows) {
    edits.push([root + row.id + '/select.mp4', [{ ...row, at: row.start, length: 6 }]]);
  }
  for (const shot of branches) edits.push([root + shot.id + '/alternate-select.mp4', [shot]]);
  return edits;
}

export function editList(phase, rows, montage, branches, combat) {
  const title = new Map(rows.map(row => [row.id, row.name]));
  const lines = ['Output,Run,Source,Source In,Source Out Exclusive,Edit In,Edit Out Exclusive,Frames,FPS'];
  for (const [file, parts] of timelines(phase, rows, montage, branches, combat)) {
    let cursor = 0;
    for (const { id, film, at, length } of parts) {
      const first = Math.round(at * 60);
      const n = Math.round(length * 60);
      if (!title.has(id) || !film || !Number.isInteger(first) || first < 0 || !Number.isInteger(n) || n < 1) {
        throw Error('Invalid edit for ' + id);
      }
      const path = [file, title.get(id), film].map(cell => '"' + cell.replaceAll('"', '""') + '"');
      lines.push([...path, first, first + n, cursor, cursor + n, n, 60].join(','));
      cursor += n;
    }
  }
  return lines.join('\r\n') + '\r\n';
}

function main(phase) {
  if (phase === 'boss') return workshop();
  if (!['01', '02'].includes(phase)) throw Error('Select hour 01 or 02');
  const rows = readJson(join(home, 'hour-' + phase + '.json')).rows;
  const shots = plan(phase, rows);
  const dir = join(home, 'cuts', phase);
  for (const { id, film, time, start } of rows) {
    const source = join(home, film);
    const video = probe(source);
    if (Number(video.duration) + .1 < time || Number(video.duration) > time + 7) {
      throw Error('Recording and run differ for ' + id);
    }
    const output = join(dir, id, 'select.mp4');
    if (!existsSync(output) || statSync(output).mtimeMs < statSync(source).mtimeMs || process.argv.includes('--refresh')) {
      render([{ film, at: start, length: 6 }], output);
    }
  }
  const branches = alternatePlan(rows);
  for (const cut of branches) {
    const source = probe(join(home, cut.film));
    if (Number(source.nb_frames) < Math.round(60 * (cut.at + cut.length))) throw Error('Alternate too short');
    render([cut], join(dir, cut.id, 'alternate-select.mp4'));
  }
  render(shots, join(dir, 'showreel.mp4'));
  const combat = existsSync(join(home, 'workshop.mp4')) ? bossPlan() : [];
  writeFileSync(join(home, 'edits-' + phase + '.csv'), editList(phase, rows, shots, branches, combat));
  console.log(publish(phase));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) main(process.argv[2]);
