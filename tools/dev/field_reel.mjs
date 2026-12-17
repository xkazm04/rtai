#!/usr/bin/env node
// Two 200-frame shots per mission at the original rate. Keep the labels
// outside the 1280 × 800 picture so every game's own controls stay visible.
import { execFileSync } from 'node:child_process';
import { existsSync, renameSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { isDeepStrictEqual } from 'node:util';
import { firstBoard as jobs, valid } from './field.mjs';
import { ROOT, readJson } from '../lib/repo.mjs';

const cuts = {
  '01': [1, 2376], '02': [1, 1320], '03': [1, 3060],
  '04': [956, 1540], '05': [192, 648], '06': [1, 1570],
  '07': [1, 2890], '09': [1, 804], '10': [30, 3370],
};
const dir = join(ROOT, 'build/field');

function type(label, size, x, y, color, bold = false) {
  if (!/^[A-Za-z0-9 .\-/]+$/.test(label)) throw Error('Unsupported caption ' + label);
  const family = bold ? 'segoeuib.ttf' : 'segoeui.ttf';
  const file = process.env.WINDIR && join(process.env.WINDIR, 'Fonts', family);
  const name = file && existsSync(file)
    ? "fontfile='" + file.replaceAll('\\', '/').replace(':', '\\:') + "'"
    : "font='Sans'";
  return "drawtext=" + name + ":text='" + label + "':fontsize=" + size +
    ':fontcolor=' + color + ':x=' + x + ':y=' + y;
}

export function clipPlan(entries) {
  const inputs = [];
  const streams = [];
  const ports = [];
  for (const [index, row] of entries.entries()) {
    const { id, title, genre, ticks, source } = row;
    const marks = cuts[id];
    if (!marks || marks.some(t => t < 1 || t + 199 > ticks)) throw Error('Review cuts for ' + id);
    const legend = ['pad=iw:ih+84:0:0:0x0b2142',
      'drawbox=x=0:y=800:w=' + Math.round(1280 * (index + 1) / entries.length) + ':h=4:c=0xffbf26:t=fill',
      'drawbox=x=24:y=820:w=56:h=46:c=0xffbf26:t=fill',
      type(id, 24, 38, 833, '0x0b2142', true),
      type(title, 30, 101, 829, 'white', true),
      type(genre.toUpperCase(), 20, 455, 834, '0xafcffc', true),
      type('FULL RUN   ' + (ticks / 60).toFixed(2) + ' s', 18, 'w-tw-169', 836, 'white'),
      type('RTAI.', 29, 'w-tw-32', 830, '0xffbf26', true)].join(',');
    for (const tick of marks) {
      const n = ports.length;
      inputs.push('-threads', '1', '-ss', String((tick - 1) / 60), '-t', '3.45', '-i', source);
      streams.push('[' + n + ':v]trim=end_frame=200,settb=expr=1/60,setpts=N,' + legend + '[v' + n + ']');
      streams.push('[' + n + ':a]atrim=end_sample=160000,asetpts=N/SR/TB,' +
        'afade=t=in:st=0:d=0.035,afade=t=out:st=3.24:d=0.09[a' + n + ']');
      ports.push('[v' + n + '][a' + n + ']');
    }
  }
  streams.push(ports.join('') + 'concat=n=' + ports.length + ':v=1:a=1[outv][outa]');
  return { inputs, graph: streams.join(';\n'), frames: ports.length * 200 };
}

function recording([id, , title, genre]) {
  const folder = join(dir, id);
  const movie = readJson(join(folder, 'film.json'));
  const pilot = readJson(join(folder, 'review.json'));
  const source = join(folder, 'play.mp4');
  if (!valid(pilot) || !valid(movie) || movie.ticks !== pilot.ticks ||
      movie.px !== pilot.px || !isDeepStrictEqual(movie.mission, pilot.mission) ||
      statSync(source).mtimeMs <= statSync(join(folder, 'film.json')).mtimeMs) {
    throw Error('Capture a matching movie for ' + id);
  }
  return { id, title, genre, ticks: movie.ticks, source };
}

function make() {
  const { inputs, graph, frames } = clipPlan(jobs.map(recording));
  const options = { windowsHide: true, encoding: 'utf8' };
  const path = join(dir, 'reel-' + process.pid + '.mp4');
  const encode = codec => execFileSync('ffmpeg', ['-v', 'error', '-y', ...inputs,
    '-filter_complex_threads', '4', '-filter_complex', graph, '-map', '[outv]', '-map', '[outa]',
    '-r', '60', ...codec, '-g', '60', '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '192k',
    '-movflags', '+faststart', path], options);
  try {
    encode(['-c:v', 'h264_nvenc', '-preset', 'p4', '-cq', '18', '-b:v', '0']);
  } catch {
    encode(['-c:v', 'libx264', '-threads', '8', '-preset', 'fast', '-crf', '17']);
  }
  const info = JSON.parse(execFileSync('ffprobe', ['-v', 'error', '-show_streams', '-of', 'json', path], options));
  const audio = info.streams.find(s => s.codec_type === 'audio');
  const picture = info.streams.find(s => s.codec_type === 'video');
  if (!audio || !picture || Number(picture.nb_frames) !== frames || picture.r_frame_rate !== '60/1' ||
      Math.abs(Number(audio.duration) - frames / 60) > .04) throw Error('Unexpected chapter timing');
  const output = join(dir, 'reel.mp4');
  renameSync(path, output);
  console.log(output);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) make();
