// Build an offline blind panel. Only review.html goes to a participant.
import { createHash } from 'node:crypto';
import { spawnSync } from 'node:child_process';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { choose, pathClip } from './paths.mjs';
import { KINDS, score } from './score.mjs';

const [, , studio, out, ...tracks] = process.argv;
if (!tracks.length) throw Error('Use node assemble.mjs STUDIO OUT TRACKS.json [...]');
const read = file => readFileSync(join(import.meta.dirname, file), 'utf8');
const digest = data => createHash('sha256').update(data).digest('hex').slice(0, 20);
const media = {}, items = {}, decks = [[], []];
const shelf = join(out, 'private');
const paths = choose(tracks);
mkdirSync(shelf, { recursive: true });

function run(name, args, input) {
  const cmd = spawnSync(name, args, { input, windowsHide: true, maxBuffer: 8 << 20 });
  if (cmd.status !== 0) throw Error(String(cmd.error ?? cmd.stderr));
  return cmd.stdout;
}

function encode(kind, deck, mode, source, options, frames, bytes) {
  const path = join(shelf, kind + '-' + mode + '-' + deck + '.mp4');
  run('ffmpeg', ['-loglevel', 'error', '-nostdin', '-y', ...options,
    '-map_metadata', '-1', '-an', '-vcodec', 'libx264', '-threads', '2',
    '-crf', '12', '-pix_fmt', 'yuv420p', '-movflags', '+faststart', path], bytes);
  const probe = run('ffprobe', ['-v', 'error', '-select_streams', 'v:0',
    '-count_frames', '-show_entries', 'stream=nb_read_frames,avg_frame_rate,pix_fmt,codec_name',
    '-of', 'json', path]);
  const [stream] = JSON.parse(probe).streams;
  if (stream.codec_name !== 'h264' || stream.pix_fmt !== 'yuv420p') {
    throw Error('Expected H.264 with 4:2:0 sampling: ' + path);
  }
  const expectedRate = (mode === 'path' ? 10 : 60) + '/1';
  if (+stream.nb_read_frames !== frames || stream.avg_frame_rate !== expectedRate) {
    throw Error('Clip changed cadence or length: ' + path);
  }
  const video = readFileSync(path);
  const id = digest(video);
  if (media[id]) throw Error('Duplicate clip: ' + path);
  items[id] = { kind, mode, source };
  media[id] = { mode, video: video.toString('base64') };
  decks[deck].push(id);
}

function raw(format, size, rate) {
  return ['-f', 'rawvideo', '-pix_fmt', format, '-s', size, '-r', String(rate), '-i', '-'];
}

function profile(kind, deck, trace) {
  // Use a different heading from the corresponding color clip.
  const start = deck ? 360 : 540;
  const bits = run('python', ['-I', '-B', join(import.meta.dirname, 'shape.py'),
    trace, kind, String(start)]);
  if (bits.length * 8 !== 352 * 240 * 180) throw Error('Incomplete geometry');
  const gray = Buffer.alloc(bits.length * 8);
  for (let n = 0; n < gray.length; ++n) {
    gray[n] = (bits[n >> 3] & (128 >> (n & 7))) ? 0 : 255;
  }
  encode(kind, deck, 'shape', { trace, start }, raw('gray', '352x240', 60), 180, gray);
}

for (const deck of [0, 1]) {
  const source = join(studio, deck ? 'four70' : 'four55');
  for (const [i, kind] of KINDS.entries()) {
    const { bytes, source: meta, fps } = pathClip(paths[2 * i + deck]);
    encode(kind, deck, 'path', meta, raw('rgb24', '640x400', fps), 80, bytes);
    profile(kind, deck, source + '.jsonl');
    const start = deck * 180;
    const rect = [256, 200, 128 + i * 256, deck ? 92 : 108];
    encode(kind, deck, 'scene', { film: source + '.mp4', start, rect },
      ['-ss', String(start / 60), '-i', source + '.mp4',
        '-vf', 'crop=' + rect.join(':') + ',scale=out_range=tv,format=yuv420p',
        '-frames:v', '180'], 180);
  }
}

// Scramble the storage order too. No answer key, path or source actor ID in the page.
for (const deck of decks) deck.sort();
const panel = digest(JSON.stringify(decks));
const clips = Object.fromEntries(Object.keys(media).sort().map(id => [id, media[id]]));
const pack = { panel, decks, media: clips };
const key = { schema: 'rtai.cast-key/1', panel, decks, items };
const page = read('review.html')
  .replace('/*THEME*/', () => read('review.css'))
  .replace('/*PACK*/', () => JSON.stringify(pack))
  .replace('/*PLAYER*/', () => read('review.js'));
const json = (file, value) => writeFileSync(join(shelf, file), JSON.stringify(value, null, 2) + '\n');
json('key.json', key);
json('pending.json', score(key, []));
writeFileSync(join(out, 'review.html'), page);
console.log('panel', panel, Object.keys(items).length, 'clips,', page.length, 'bytes');
