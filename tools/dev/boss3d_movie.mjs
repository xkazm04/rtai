import { execFileSync } from 'node:child_process';
import { renameSync } from 'node:fs';

// Keep the master even on machines without FFmpeg. Publish an MP4 only after a complete encode.
export function encode(master, hardware = false) {
  const run = (tool, args) => execFileSync(tool, args, { windowsHide: true, encoding: 'utf8' });
  let duration;
  try {
    duration = Number(run('ffprobe', ['-v', 'error', '-show_entries', 'format=duration',
      '-of', 'csv=p=0', master]).trim());
    if (!Number.isFinite(duration) || duration <= 0) throw Error('Empty movie');
    run('ffmpeg', ['-version']);
  } catch (error) {
    if (error.code !== 'ENOENT') throw error;
    console.warn('Install ffmpeg and ffprobe for automatic MP4 export. The AVI is playable.');
    return;
  }
  const file = master.replace(/\.avi$/, '.mp4');
  const temp = file + '.' + process.pid + '.mp4';
  const transcode = codec => run('ffmpeg', ['-v', 'error', '-y', '-i', master, ...codec, '-pix_fmt', 'yuv420p', '-threads', '8', '-movflags', '+faststart',
    '-af', 'afade=t=out:st=' + Math.max(0, duration - .52) + ':d=0.46', '-c:a', 'aac', '-b:a', '192k', temp]);
  const cpu = ['-c:v', 'libx264', '-preset', 'fast', '-crf', '17'];
  if (hardware) {
    try {
      transcode(['-c:v', 'h264_nvenc', '-preset', 'p4', '-cq', '18', '-b:v', '0']);
    } catch {
      console.warn('Hardware encoder unavailable, falling back to x264.');
      transcode(cpu);
    }
  } else transcode(cpu);
  const seconds = Number(run('ffprobe', ['-v', 'error', '-show_entries', 'format=duration',
    '-of', 'csv=p=0', temp]).trim());
  if (!Number.isFinite(seconds) || Math.abs(seconds - duration) > .15) throw Error('Truncated MP4');
  renameSync(temp, file);
  console.log(file);
}
