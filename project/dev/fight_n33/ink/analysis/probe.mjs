// node project/dev/fight_n33/ink/analysis/probe.mjs OUT WEAPONS KINDS
import { mkdirSync, writeFileSync } from 'node:fs';
import { resolve, join } from 'node:path';
import { runGodot, SCRIPT_ERROR } from '../../../../../tools/lib/godot.mjs';
import { withLaneLock } from '../../../../../tools/fight_n33/react_matrix.mjs';

const [target, weapons, kinds] = process.argv.slice(2);
if (!target || !weapons || !kinds) throw Error('expected output directory, weapons CSV, kinds CSV');
for (const weapon of weapons.split(',')) {
  const samples = [];
  for (const arm of ['shown', 'zero', 'mask', 'tag_shown', 'tag_zero']) {
    const out = resolve(target, weapon, arm);
    mkdirSync(out, { recursive: true });
    const args = ['--rendering-driver', 'd3d12', '--windowed', '--position', '0,1440',
      '--resolution', '800x480', '--fixed-fps', '60', '--disable-vsync',
      'res://dev/fight_n33/ink/ink_probe.tscn', '--', '--ppm=64', '--out=' + out,
      '--weapon=' + weapon, '--kinds=' + kinds];
    const result = await withLaneLock(() => runGodot(args, {
      name: 'ink-probe', headless: false, timeoutMs: 5 * 60000, stopOn: SCRIPT_ERROR,
      env: { ...process.env, GTAI_INK_ARM: arm },
    }));
    writeFileSync(join(out, 'capture.log'), result.out);
    if (result.status !== 0 || SCRIPT_ERROR.test(result.out)) throw Error(result.out.slice(-4000));
    if (!['shown', 'zero'].includes(arm)) continue;
    const marker = '[INFO] ink: ';
    const rows = result.out.split('\n').filter(line => line.includes(marker));
    if (rows.length !== 3 * kinds.split(',').length) throw Error('incomplete readings in ' + out);
    for (const line of rows) {
      const [kind, age, contact, atlas, frame, [hit_edge, flash], basis] =
        JSON.parse(line.split(marker)[1]);
      samples.push({ weapon, kind, arm, age, contact, atlas, frame, hit_edge, flash, basis });
    }
  }
  writeFileSync(resolve(target, weapon + '.json'), JSON.stringify(samples, null, 2) + '\n');
}
