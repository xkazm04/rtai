import { execFileSync } from 'node:child_process';
import { copyFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

// Keep the encoded video. Decode each chapter's AAC separately so its encoder priming
// and padded final packet cannot overlap the first packet of the next chapter.
export function assemble(scratch, clips, frames, dest) {
  if (clips.length === 1) {
    copyFileSync(join(scratch, clips[0]), dest);
    return;
  }
  const list = 'chapters.txt';
  writeFileSync(join(scratch, list), clips.map((f) => "file '" + f + "'").join('\n') + '\n');
  const samples = frames * 48000 / 60;
  const filters = clips.map((_, i) => `[${i + 1}:a]atrim=end_sample=${samples},asetpts=N/SR/TB[a${i}]`);
  filters.push(clips.map((_, i) => `[a${i}]`).join('') + `concat=n=${clips.length}:v=0:a=1[audio]`);
  execFileSync('ffmpeg', ['-nostdin', '-v', 'error', '-y', '-copyts', '-f', 'concat', '-safe', '0', '-i', list,
    ...clips.flatMap((f) => ['-i', f]), '-filter_complex', filters.join(';'), '-map', '0:v:0', '-map', '[audio]',
    '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-movflags', '+faststart', dest], { cwd: scratch, stdio: 'inherit' });
}
