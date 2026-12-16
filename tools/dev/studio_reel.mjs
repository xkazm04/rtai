#!/usr/bin/env node
// One uninterrupted select per run, plus a native-size one-minute montage.
// No retiming, simulated frames, overlays or music replacing game audio.
import { execFileSync } from 'node:child_process';
import { existsSync, renameSync, statSync } from 'node:fs';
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

function probe(file) {
  const text = execFileSync('ffprobe', ['-v', 'error', '-show_streams', '-of', 'json', file],
    { encoding: 'utf8', windowsHide: true });
  const streams = JSON.parse(text).streams;
  const video = streams.find(s => s.codec_type === 'video');
  const audio = streams.find(s => s.codec_type === 'audio');
  if (video?.r_frame_rate !== '60/1' || video.width !== 1280 || video.height !== 800 ||
      audio?.sample_rate !== '48000' || audio.channels !== 2) throw Error('Check stream format in ' + file);
  return video;
}

export function filters(parts) {
  const chains = [];
  const pads = [];
  for (const [i, { length }] of parts.entries()) {
    const n = Math.round(length * 60);
    chains.push('[' + i + ':v]trim=end_frame=' + n + ',settb=expr=1/60,setpts=N[v' + i + ']');
    chains.push('[' + i + ':a]atrim=end_sample=' + n * 800 + ',asetpts=N/SR/TB,' +
      'afade=t=in:st=0:d=0.018,afade=t=out:st=' + (length - .047) + ':d=0.04[a' + i + ']');
    pads.push('[v' + i + '][a' + i + ']');
  }
  chains.push(pads.join('') + 'concat=n=' + parts.length + ':v=1:a=1[out][mix]');
  return chains.join(';');
}

function render(parts, output) {
  const args = ['-v', 'error', '-y'];
  for (const { film, at, length } of parts) {
    args.push('-threads', '1', '-ss', (Math.round(at * 60) / 60).toFixed(7),
      '-t', String(length + .25), '-i', join(home, film));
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
  const expected = parts.reduce((sum, p) => sum + p.length * 60, 0);
  if (Number(probe(temp).nb_frames) !== expected) throw Error('Unexpected duration in ' + temp);
  renameSync(temp, output);
  console.log(output, expected + ' frames');
}

function main(phase) {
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
  render(shots, join(dir, 'showreel.mp4'));
  console.log(publish(phase));
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) main(process.argv[2]);
