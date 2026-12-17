#!/usr/bin/env node
// Run with three roots (working trees or extracted archives) in Relay,
// Cloudbreak, Servo order. Only the small distribution files are copied.
import { execFileSync } from 'node:child_process';
import { copyFileSync, existsSync, mkdirSync, renameSync, readdirSync } from 'node:fs';
import { resolve, join, dirname } from 'node:path';
import { pathToFileURL } from 'node:url';
import { ROOT } from '../lib/repo.mjs';
import { publish, kits } from './after_play.mjs';

const out = join(ROOT, 'build/after/takes');
function copy(src, dest, required = true) {
  if (!required && !existsSync(src)) return;
  const target = join(out, dest);
  mkdirSync(dirname(target), { recursive: true });
  if (resolve(src) !== target) copyFileSync(src, target);
}
function pad(root, draft) {
  const dst = join(out, 'relay');
  for (const [label, start, end, still] of [['rewind', 66, 208, 153], ['gold', 447, 521, 485]]) {
    if (draft && !existsSync(join(root, end + '.png'))) continue;
    for (let n = start; n <= end; n++) {
      if (!existsSync(join(root, n + '.png'))) throw Error('Missing controller step ' + n);
    }
    const tmp = join(dst, label + '.' + process.pid + '.mp4');
    execFileSync('ffmpeg', ['-v', 'error', '-nostdin', '-y', '-framerate', '60', '-start_number', String(start),
      '-i', join(root, '%d.png'), '-frames:v', String(end - start + 1), '-vcodec', 'libx264', '-preset', 'fast',
      '-crf', '13', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', tmp], { windowsHide: true });
    renameSync(tmp, join(dst, label + '.mp4'));
    copy(join(root, still + '.png'), 'relay/pad-' + still + '.png');
  }
}
function mission(root, name, id, draft) {
  const base = join(root, 'build/field', id);
  for (const f of readdirSync(base).filter(s => /^\d+\.png$/.test(s))) copy(join(base, f), name + '/' + f);
  for (const file of ['review.json', 'bench.json', 'film.json', 'play.mp4']) {
    copy(join(base, file), name + '/' + file, !draft || file === 'review.json');
  }
}

export function gather(paths, draft) {
  if (paths.length !== 3) throw Error('Expected three roots in relay, cloud, servo order');
  const [relay, cloud, servo] = paths;
  mission(relay, 'relay', '02', draft);
  mission(cloud, 'cloud', '03', draft);
  for (const n of [14, 24, 27, 31, 527, 4096]) {
    copy(join(relay, 'build/studio/baseline/' + n + '.png'), 'relay/old-' + n + '.png', !draft);
  }
  pad(join(relay, 'build/studio/gallery/pad'), draft);
  const alt = join(cloud, 'build/studio/alternate/03');
  for (const f of ['receipt.json', 'device-743.png', 'alternate.mp4']) copy(join(alt, f), 'cloud/' + f, !draft);
  const boss = join(servo, 'build/after/servo');
  for (const file of ['index.json', 'workshop.png', 'pacing.json', 'bench.json']) {
    copy(join(boss, file), 'servo/' + file, !draft || ['index.json', 'workshop.png'].includes(file));
  }
  for (const id of kits) {
    const dir = join(boss, id);
    for (const file of readdirSync(dir).filter(s => /^\d+\.png$/.test(s))) copy(join(dir, file), 'servo/' + id + '/' + file);
    copy(join(dir, 'play.mp4'), 'servo/' + id + '/play.mp4', !draft);
  }
  publish(draft ? '--draft' : '');
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const args = process.argv.slice(2);
  gather(args.filter(a => a !== '--draft'), args.includes('--draft'));
}
