// n34 react: area of the blast's cream spikes and grey slabs in a crop of a take, per frame (what the ring/shards paint).
//   node tools/fight_n33/ring_px.mjs <take.mp4> --crop=W:H:X:Y --from=<frame> --to=<frame>
import { spawn } from 'node:child_process';
const [file, ...rest] = process.argv.slice(2);
const opt = (k) => (rest.find((a) => a.startsWith(`--${k}=`)) ?? '').split('=')[1];
const [W, H, X, Y] = opt('crop').split(':').map(Number);
const from = Number(opt('from')), to = Number(opt('to'));
const ff = spawn('ffmpeg', ['-hide_banner', '-loglevel', 'error', '-i', file, '-vf', `select='between(n,${from},${to})',crop=${W}:${H}:${X}:${Y}`, '-vsync', '0', '-f', 'rawvideo', '-pix_fmt', 'rgb24', '-'], { stdio: ['ignore', 'pipe', 'inherit'] });
const size = W * H * 3;
let buf = Buffer.alloc(0);
const out = [];
ff.stdout.on('data', (d) => {
  buf = Buffer.concat([buf, d]);
  while (buf.length >= size) {
    let c = 0;
    for (let i = 0; i < size; i += 3) {
      const r = buf[i], g = buf[i + 1], b = buf[i + 2];
      const cream = r > 235 && g > 225 && b > 185;
      const grey = Math.abs(r - g) < 8 && Math.abs(g - b) < 10 && r > 135 && r < 185; // the slab fill
      if (cream || grey) c++;
    }
    out.push(c);
    buf = buf.subarray(size);
  }
});
ff.on('close', () => console.log(JSON.stringify({ from, px: out })));
