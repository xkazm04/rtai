// Play Last Delivery or reproduce a fixed-input take. Run from the checkout root.
import { mkdirSync } from 'node:fs';
import { resolve } from 'node:path';
import { runGodot } from '../lib/godot.mjs';

const scenes = new Map([
  ['play', 'last_delivery'], ['duel', 'proof'], ['night', 'night_proof'],
  ['express', 'express_proof'], ['edition', 'edition_proof'], ['compare', 'comparison'],
]);
const [mode = 'play', output, ...rest] = process.argv.slice(2);
if (!scenes.has(mode) || (output && (mode === 'play' || !/^[\w-]+\.avi$/i.test(output))) || rest.length) {
  console.error('Usage: node tools/dev/servo3d.mjs [play | duel [take.avi] | night [take.avi] | express [take.avi] | edition [take.avi] | compare [take.avi]]');
  process.exit(2);
}
// Present one frame per simulation step. The rigs and the camera both update at 60 Hz.
const args = mode === 'play' ? ['--max-fps', '60'] : [];
if (mode !== 'play') {
  mkdirSync(resolve('build/servo3d'), { recursive: true });
  if (output) args.push('--write-movie', resolve('build/servo3d', output));
  args.push('--fixed-fps', '60', '--quit-after', '4700');
}
args.push(`res://dev/servo3d/${scenes.get(mode)}.tscn`);
const result = await runGodot(args, {
  headless: false, name: 'last-delivery', place: mode !== 'play', timeoutMs: 86400000,
  onLine: line => console.log(line),
});
if (result.status !== 0 || /^(?:SCRIPT )?ERROR:/m.test(result.out)) {
  console.error(result.out.slice(-1800));
  process.exitCode = 1;
}
