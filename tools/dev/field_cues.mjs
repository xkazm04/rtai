import { execFileSync } from 'node:child_process';
import { mkdirSync, renameSync, statSync } from 'node:fs';
import { join } from 'node:path';

// Never let a browser seek or a missed timeupdate reveal the answer. The first
// file physically ends at the recorded lock. The second includes the follow-through.
export function cuts(lock) {
  if (!Number.isInteger(lock) || lock < 48) throw Error('Bad boss wind-up');
  // Review ticks start at one. Movie presentation timestamps start at zero.
  return [{ key: 'ask', start: lock - 48, frames: 48 }, { key: 'show', start: lock - 30, frames: 138 }];
}

export function clip(dir, film, boss, move, tick) {
  if (!film) return {};
  const root = join(dir, 'drill');
  mkdirSync(root, { recursive: true });
  const input = join(dir, film);
  const files = {};
  for (const { key, start, frames } of cuts(tick)) {
    const name = [boss, move, start, frames].join('-') + '.mp4';
    const target = join(root, name);
    if ((statSync(target, { throwIfNoEntry: false })?.mtimeMs ?? 0) < statSync(input).mtimeMs) {
      const temp = target + '.' + process.pid + '.mp4';
      try {
        execFileSync('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-y',
          '-ss', (start / 60).toFixed(6), '-i', input, '-an', '-frames:v', String(frames),
          '-c:v', 'libx264', '-threads', '4', '-crf', '17', '-preset', 'veryfast',
          '-pix_fmt', 'yuv420p', '-movflags', '+faststart', temp], { windowsHide: true });
      } catch (error) {
        if (error.code === 'ENOENT') return {};
        throw error;
      }
      renameSync(temp, target);
    }
    files[key] = 'drill/' + name;
  }
  return files;
}
