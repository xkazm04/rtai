#!/usr/bin/env node
// Motion comparisons at original size, with audio from the current run only.
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, renameSync, statSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT, readJson } from '../lib/repo.mjs';
import { probe } from './studio_reel.mjs';

const home = join(ROOT, 'build/round');
const target = join(home, 'comparison.mp4');
const stamp = target + '.json';
const time = 5;
const cuts = [
  ['01', 2, 2, 7], ['02', 0, 0, 2], ['04', 5.45, 5.45, -1],
  ['06', 44, 30, 2], ['08', 0, 33, -8], ['09', 0, 6.75, 4], ['10', 0, 0, -8],
  ['servo', 3.2, 3.2, -2, 'Sword'], ['servo', 2.45, 2.45, -5, 'Pistol'],
  ['servo', 2.45, 2.45, -6, 'Machine gun'],
];

export function pairList(before, now) {
  function item(list, id) { return list.find(row => row.id === id); }
  return cuts.map(([id, from, at, db, kit]) => {
    const old = item(before, id), current = item(now, id);
    const left = kit ? old.runs.find(r => r.label === kit) : old.runs[0];
    const right = current.runs.find(r => r.stats && (!kit || r.label === kit));
    if (!right || at + time > right.ticks / 60 ||
        (id !== '08' && (!left || from + time > left.ticks / 60))) throw Error('Short pair ' + id);
    const title = current.badge + '    ' + current.name + (kit ? '   /   ' + kit : '');
    if (!/^[\w /-]+$/.test(title)) throw Error('Unexpected chapter label');
    return { title: title.toUpperCase(), previous: left?.video || old.concept, still: !left,
      current: right.video, from, at, db };
  });
}

function receipts(entries) {
  const prior = readJson(join(ROOT, 'build/review/index.json')).entries;
  const rows = pairList(prior, entries).map(pair => ({
    ...pair, sources: [pair.previous, pair.current].map(f => statSync(resolve(home, f)).mtimeMs),
  }));
  return { rows, text: JSON.stringify({ seconds: time, rows }, null, 2) + '\n' };
}

export function pairedMovie(entries) {
  if (!existsSync(target) && !existsSync(stamp)) return '';
  const plan = receipts(entries);
  if (!existsSync(stamp) || readFileSync(stamp, 'utf8') !== plan.text ||
      Number(probe(target, [2560, 896]).nb_frames) !== plan.rows.length * 60 * time) {
    throw Error('Rebuild motion pairs with node tools/dev/round_pairs.mjs');
  }
  return 'comparison.mp4';
}

function render(rows) {
  const font = resolve(process.env.RTAI_PAIR_FONT || join(process.env.WINDIR || 'C:/Windows', 'Fonts/segoeuib.ttf'));
  if (!existsSync(font)) throw Error('Provide a bold sans-serif font in RTAI_PAIR_FONT');
  const label = (value, x, color, size) => `drawtext=fontfile='${font.replaceAll('\\', '/').replace(':','\\:')}':text='${value}':x=${x}:y=42-text_h/2:fontsize=${size}:fontcolor=${color}`;
  const args = ['-v', 'error', '-nostdin', '-y'];
  const filters = [], sequence = [];
  const input = (f, t, still = false) => {
    args.push('-threads', '1', ...(still ? [] : ['-ss', String(t), '-t', String(time + .1)]), '-i', resolve(home, f));
  };
  rows.forEach((s, i) => {
    input(s.previous, s.from, s.still);
    input(s.current, s.at);
    for (const half of [0, 1]) {
      const rate = !half && s.still ? 'loop=loop=-1:size=1:start=0,setpts=N/(60*TB),' : '';
      filters.push(`[${2 * i + half}:v]scale=1280:800:force_original_aspect_ratio=decrease:force_divisible_by=2,pad=1280:800:(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p,${rate}fps=60,trim=end_frame=${time * 60},setpts=N/(60*TB)[s${i}_${half}]`);
    }
    const header = [label(s.still ? 'FIRST CONCEPT' : 'EARLIER BUILD', 42, '0xc2d0e0', 31),
      label(s.title, '(w-text_w)/2', 'white', 38), label('CURRENT BUILD', 'w-text_w-42', '0xffcd56', 31)];
    filters.push(`[s${i}_0][s${i}_1]hstack=inputs=2:shortest=1,pad=2560:896:0:88:color=0x0c1016,${header.join(',')},drawbox=x=0:y=82:w=1280:h=6:color=0x64778a:t=fill,drawbox=x=1280:y=82:w=1280:h=6:color=0xffcd56:t=fill[v${i}]`);
    filters.push(`[${i * 2 + 1}:a]atrim=duration=${time},asetpts=PTS-STARTPTS,volume=${s.db}dB,alimiter=limit=0.82:level=false:latency=true,afade=t=in:st=0:d=0.06,afade=t=out:st=4.88:d=0.12[a${i}]`);
    sequence.push(`[v${i}][a${i}]`);
  });
  filters.push(sequence.join('') + 'concat=n=' + rows.length + ':v=1:a=1[out][mix]');
  const file = target + '.pending.mp4';
  args.push('-filter_complex_threads', '4', '-filter_complex', filters.join(';'), '-map', '[out]', '-map', '[mix]');
  const run = codec => execFileSync('ffmpeg', [...args, ...codec, '-pix_fmt', 'yuv420p', '-c:a', 'aac',
    '-b:a', '256k', '-movflags', '+faststart', file], { windowsHide: true });
  try {
    run(['-c:v', 'h264_nvenc', '-preset', 'p5', '-cq', '16', '-b:v', '0']);
  } catch {
    run(['-c:v', 'libx264', '-threads', '8', '-preset', 'veryfast', '-crf', '16']);
  }
  if (Number(probe(file, [2560,896]).nb_frames) !== rows.length * time * 60) throw Error('Check pair length');
  renameSync(file, target);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const { entries } = readJson(join(home, 'index.json'));
  const plan = receipts(entries);
  render(plan.rows);
  writeFileSync(stamp, plan.text);
  console.log(pairedMovie(entries), plan.rows.length * time, 'seconds');
}
