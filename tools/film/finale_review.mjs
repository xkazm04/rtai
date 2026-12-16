// node tools/film/finale_review.mjs build/isolated build/composite build/reactions
// The CSV retains relative links to the original films. The viewer itself is portable.
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import { basename, join } from 'node:path';
import { pathToFileURL } from 'node:url';
import { audit } from './finale_audit.mjs';

export function render(rows) {
  const template = readFileSync(new URL('./finale_review.html', import.meta.url), 'utf8');
  // Keep the entire data set in the HTML. Local file URLs need no server or fetch.
  const data = rows.map(r => {
    const file = basename(r.isolated);
    if (!/^[a-z]+-(moving|committed|interrupted)-(55|70)\.mp4$/.test(file)
        || basename(r.composite) !== file) throw Error('unpaired take ' + file);
    if (!Number.isInteger(r.anchor_x_px) || !Number.isInteger(r.anchor_y_px)
        || r.anchor_x_px < 112 || r.anchor_x_px > 1168 || r.anchor_y_px < 94 || r.anchor_y_px > 678)
      throw Error('crop outside film ' + r.case_id);
    return { ...r, movie: 'films/' + file };
  });
  return template.replace('<!--RECORDS-->', () => JSON.stringify(data).replaceAll('<', '\\u003c'));
}

function encode(args) {
  execFileSync('ffmpeg', ['-nostdin', '-loglevel', 'error', '-y', ...args], {
    windowsHide: true, timeout: 180000, stdio: ['ignore', 'ignore', 'pipe'],
  });
}

export function build(left, right, out) {
  if (!left || !right || !out) throw Error('pass <isolated> <composite> <page directory>');
  const dest = join(out, 'films');
  mkdirSync(dest, { recursive: true });
  const rows = audit(left, right, join(out, 'coverage.csv'));
  const html = render(rows);
  for (const file of new Set(rows.map(r => basename(r.isolated)))) {
    const clip = join(dest, file);
    // One encoded track gives a single seek and a single presentation clock.
    encode(['-threads', '2', '-i', join(left, file), '-threads', '2', '-i', join(right, file),
      '-filter_complex', '[0:v][1:v]vstack=inputs=2:shortest=1', '-an', '-c:v', 'libx264',
      '-pix_fmt', 'yuv420p', '-preset', 'veryfast', '-g', '24', '-threads', '3', '-crf', '15',
      '-movflags', '+faststart', clip]);
    encode(['-i', join(left, file), '-vf', 'select=eq(n\\,54)', '-frames:v', '1',
      '-q:v', '2', clip.replace(/\.mp4$/, '.jpg')]);
    console.log('paired', file);
  }
  writeFileSync(join(out, 'index.html'), html);
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href)
  build(...process.argv.slice(2));
