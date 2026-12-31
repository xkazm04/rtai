"""How far a drawn round stands off what lies behind it (n45 rounds-seen).

    python tools/rounds/rounds_step.py <folder>... [--sheet=<dir>] [--zoom=5]

Reads the pictures of project/dev/rounds_seen (tick off / on / none) and rounds.json. A round's pixels are
those near it that differ from the picture without rounds. Printed per side, weapon and ground:
  px    screen pixels that differ by more than 6 L* or 12 of colour
  step  the forty strongest of those pixels: mean lightness step |L* - L* behind|
  far   share of the rounds with fewer than 12 pixels of 25 L* or more: hardly seen
--sheet writes one picture a stop: each round off above on, enlarged.
"""
import json
import sys
from collections import defaultdict
from pathlib import Path

import numpy as np
from PIL import Image

PALE_L = 60.0
HALF = 44
STRONG = 40


def lab(rgb):
    c = rgb.astype(np.float64) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
    xyz = c @ m.T / np.array([0.9505, 1.0, 1.089])
    f = np.where(xyz > 0.008856, np.cbrt(xyz), 7.787 * xyz + 16 / 116)
    return np.stack([116 * f[..., 1] - 16, 500 * (f[..., 0] - f[..., 1]), 200 * (f[..., 1] - f[..., 2])], -1)


def box(r, shape):
    """Screen box round a round and its tail (the head is at x, y)."""
    back = 1.3 * r['px_per_m']
    xs = sorted([r['x'], r['x'] - r['dx'] * back])
    ys = sorted([r['y'], r['y'] - r['dy'] * back])
    x0, x1 = max(int(xs[0]) - 12, 0), min(int(xs[1]) + 12, shape[1])
    y0, y1 = max(int(ys[0]) - 12, 0), min(int(ys[1]) + 12, shape[0])
    return x0, y0, x1, y1


def measure(pic, bare):
    a, b = lab(pic), lab(bare)
    dl = np.abs(a[..., 0] - b[..., 0])
    dc = np.hypot(a[..., 1] - b[..., 1], a[..., 2] - b[..., 2])
    hit = (dl > 6) | (dc > 12)
    if not hit.any():
        return 0, 0.0, 0, None
    top = np.sort(dl[hit])[::-1]
    return int(hit.sum()), float(top[:STRONG].mean()), int((dl >= 25).sum()), float(b[..., 0][hit].mean())


def main(argv):
    folders = [Path(a) for a in argv if not a.startswith('--')]
    opt = dict(a[2:].split('=', 1) for a in argv if a.startswith('--'))
    table, lives, stops = defaultdict(list), defaultdict(list), 0
    for folder in folders:
        doc = json.loads((folder / 'rounds.json').read_text())
        for life in doc['lives']:
            lives[('his' if life['rivet'] else 'theirs', life['weapon'])].append(life['ticks'])
        for stop in doc['stops']:
            stops += 1
            name = f"t{int(stop['tick']):05d}"
            pic = {k: np.array(Image.open(folder / f'{name}_{k}.png').convert('RGB')) for k in ('off', 'on', 'none')}
            cells = []
            for r in stop['rounds']:
                x0, y0, x1, y1 = box(r, pic['off'].shape)
                if x1 - x0 < 8 or y1 - y0 < 8:
                    continue
                cut = {k: v[y0:y1, x0:x1] for k, v in pic.items()}
                off, on = measure(cut['off'], cut['none']), measure(cut['on'], cut['none'])
                behind = on[3] if on[3] is not None else off[3]
                if behind is None:
                    continue
                side = 'his' if r['rivet'] else 'theirs'
                table[(side, r['weapon'], 'pale' if behind >= PALE_L else 'dark')].append((off, on))
                cx, cy = int((x0 + x1) / 2), int((y0 + y1) / 2)
                cx = min(max(cx, HALF), pic['off'].shape[1] - HALF)
                cy = min(max(cy, HALF), pic['off'].shape[0] - HALF)
                cells.append([pic[k][cy - HALF:cy + HALF, cx - HALF:cx + HALF] for k in ('off', 'on')])
            if cells and 'sheet' in opt:
                sheet = np.concatenate([np.concatenate(c, 0) for c in cells[:8]], 1)
                z = int(opt.get('zoom', '4'))
                out = Path(opt['sheet'])
                out.mkdir(parents=True, exist_ok=True)
                img = Image.fromarray(sheet)
                img.resize((img.width * z, img.height * z), Image.NEAREST).save(out / f'{folder.name}_{name}.png')
    print(f'{stops} stops')
    print(f"{'side':7}{'weapon':15}{'ground':7}{'n':>4}   {'px':>11}   {'step L*':>13}   {'hardly seen':>13}")
    for key in sorted(table):
        rows = table[key]
        m = [[np.mean([x[s][i] for x in rows]) for i in (0, 1)] for s in (0, 1)]
        far = [100 * np.mean([x[s][2] < 12 for x in rows]) for s in (0, 1)]
        print(f'{key[0]:7}{key[1]:15}{key[2]:7}{len(rows):4}   {m[0][0]:4.0f} > {m[1][0]:4.0f}   {m[0][1]:5.1f} > {m[1][1]:5.1f}   {far[0]:4.0f} > {far[1]:3.0f} %')
    for key in sorted(lives):
        t = np.array(lives[key]) / 60
        print(f'in the picture: {key[0]:7}{key[1]:15} n {len(t):4}  median {np.median(t):.2f} s  longest {t.max():.2f} s')
    return 0


if __name__ == '__main__':
    sys.exit(main(sys.argv[1:]))
