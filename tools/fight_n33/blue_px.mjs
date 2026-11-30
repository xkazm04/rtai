// n34 react: count cop-uniform blue pixels in a crop of a take, per frame (the share of victims the blast leaves visible).
//   node tools/fight_n33/blue_px.mjs <take.mp4> --crop=W:H:X:Y --from=<frame> --to=<frame>
import { spawn } from 'node:child_process';
const [file, ...rest] = process.argv.slice(2);
const opt = (k) => (rest.find((a) => a.startsWith(`--${k}=`)) ?? '').split('=')[1];
const [W, H, X, Y] = opt('crop').split(':').map(Number);
const from = Number(opt('from')), to = Number(opt('to'));
const ff = spawn('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-i', file, '-vf', `select='between(n,${from},${to})',crop=${W}:${H}:${X}:${Y}`, '-vsync', '0', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], { stdio: ['ignore', 'pipe', 'inherit'] });
const size = W * H * 3;
let buf = Buffer.alloc(0), n = from;
const out = [];
ff.stdout.on('data', (d) => {
  buf = Buffer.concat([buf, d]);
  while (buf.length >= size) {
    let c = 0;
    for (let i = 0; i < size; i += 3) { const r = buf[i], g = buf[i + 1], b = buf[i + 2]; if (b > 70 && b > r + 28 && b > g + 12 && r < 100) c++; }
    out.push(c);
    buf = buf.subarray(size);
    n++;
  }
});
ff.on('close', () => console.log(JSON.stringify({ from, blue: out })));
