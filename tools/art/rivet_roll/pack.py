"""Cut the generated roll sheets (chroma green, 4 x 2 poses a direction) into rivet_roll.png.

usage: python tools/art/rivet_roll/pack.py <dir of generated sheets> [--proof=<png>]
       (reads <dir>/<way>_<pitch>.png, ways right fright front bright back, pitches 70 55; writes
        project/features/characters/art/view/p70|p55/rivet_roll.png)

Every sheet was painted over the dummy's pose guide (guide.py), so each figure is laid back over the
dummy's own silhouette (the shift with the best overlap; one size for the whole sheet) and takes the
dummy's ground point: the spot under his centre of mass at road level. That point is the cell's
bottom middle, FOOT px above its edge (rivet_dodge.json foot_px). Rows front, front right, right,
back right, back; columns the poses in order. Each sheet's size
is brought to the dummy's and its bronze to the run's.
"""
import os
import sys
import numpy as np
from math import pi
from PIL import Image
from scipy import ndimage

sys.path.insert(0, os.path.dirname(__file__))
from dummy import ART, PX, body, render  # noqa: E402
from poses import P  # noqa: E402

WAYS = [('front', 2), ('fright', 1), ('right', 0), ('bright', 7), ('back', 6)]
FOOT = 76
CELL = (260, 276)
SCALE = 0.5  # generated px to sheet px (the run's 165 px standing height)
W, H = 384, 512
INK = 1.035  # the brush outline round a figure of the dummy's exact size
METAL = {'70': (160, 105, 77), '55': (125, 88, 64)}  # the run's bronze by metal(), as the game draws it
OUT = os.path.join(os.path.dirname(__file__), '../../../project/features/characters/art/view/p%s/rivet_roll.png')


def key(path):
    im = np.asarray(Image.open(path).convert('RGB').resize((W * 4, H * 2), Image.LANCZOS)).astype(np.float32)
    r, g, b = im[..., 0], im[..., 1], im[..., 2]
    green = g - np.maximum(r, b)
    alpha = np.clip(1.0 - (green - 20.0) / 50.0, 0.0, 1.0)
    g2 = np.where(alpha < 1.0, np.minimum(g, np.maximum(r, b)), np.minimum(g, np.maximum(r, b) + 8.0))
    return np.dstack([r, g2, b, alpha * 255.0])


def best_shift(a, b):
    """The (dx, dy) that lays mask a over mask b, and their overlap (intersection over union)."""
    n = (1024, 1024)
    c = np.fft.irfft2(np.fft.rfft2(b.astype(np.float32), n) * np.conj(np.fft.rfft2(a.astype(np.float32), n)), n)
    y, x = np.unravel_index(np.argmax(c), n)
    inter = c[y, x]
    y, x = (y - n[0] if y > n[0] // 2 else y), (x - n[1] if x > n[1] // 2 else x)
    return int(x), int(y), float(inter / (a.sum() + b.sum() - inter))


def figures(path, pitch, octant):
    """One (rgba crop, ground point in it, overlap) a pose, and the factor to the dummy's size."""
    im = key(path)
    solid = ndimage.binary_opening(im[..., 3] > 128, iterations=1)
    labels, n = ndimage.label(solid)
    mid = ndimage.center_of_mass(solid, labels, range(1, n + 1))
    area = ndimage.sum(solid, labels, range(1, n + 1))
    out, sizes = [], []
    for i, p in enumerate(P):
        own = [k + 1 for k in range(n) if area[k] > 150 and int(mid[k][0] // H) * 4 + int(mid[k][1] // W) == i]
        mask = np.isin(labels, own)
        near = ndimage.binary_dilation(mask, iterations=3)
        fig = im.copy()
        fig[..., 3] = np.where(near, fig[..., 3], 0)
        ys, xs = np.where(near)
        y0, x0 = ys.min(), xs.min()
        fig, mask = fig[y0:ys.max() + 1, x0:xs.max() + 1], mask[y0:ys.max() + 1, x0:xs.max() + 1]
        spheres, _ = body(p, 'p' + pitch)
        guide = np.asarray(render(spheres, octant * pi / 4, ART['p' + pitch], PX['p' + pitch], (700, 700), (350, 420)))[..., 3] > 0
        dx, dy, over = best_shift(mask, guide)
        sizes.append(float(np.sqrt(mask.sum() / guide.sum())))
        out.append((fig, (350 - dx, 420 - dy), over))
    return out, INK / float(np.median(sizes))


def metal(fig):
    """The figure's lit bronze: the median of its mid-bright, warm, not orange pixels."""
    rgb = fig[fig[..., 3] > 250][:, :3]
    v = rgb.max(axis=1)
    sat = 1 - rgb.min(axis=1) / np.maximum(v, 1)
    return rgb[(v > 95) & (v < 215) & (sat > .25) & (sat < .62)]


def pack(src, pitch):
    cw, ch = CELL
    sheet = Image.new('RGBA', (cw * len(P), ch * len(WAYS)), (0, 0, 0, 0))
    for row, (way, octant) in enumerate(WAYS):
        figs, fit = figures(os.path.join(src, '%s_%s.png' % (way, pitch)), pitch, octant)
        tone = np.median(np.concatenate([metal(f) for f, _, _ in figs]), axis=0)
        k = np.clip(np.array(METAL[pitch]) / tone, .75, 1.3)
        print(way, pitch, 'overlap', [round(o, 2) for _, _, o in figs], 'metal', tone.round(), 'k', k.round(2), 'size', round(fit, 3))
        size = SCALE * fit
        for col, (fig, at, _) in enumerate(figs):
            fig = fig.copy()
            fig[..., :3] = np.clip(fig[..., :3] * k, 0, 255)
            pre = fig.copy()
            pre[..., :3] *= pre[..., 3:] / 255.0
            img = Image.fromarray(pre.astype(np.uint8), 'RGBA')
            w, h = round(img.width * size), round(img.height * size)
            a = np.asarray(img.resize((w, h), Image.LANCZOS)).astype(np.float32)
            a[..., :3] = np.where(a[..., 3:] > 0, a[..., :3] * 255.0 / np.maximum(a[..., 3:], 1), 0)
            small = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')
            x = round(cw / 2 - at[0] * size)
            y = round(ch - FOOT - at[1] * size)
            assert x >= 0 and y >= 0 and x + w <= cw and y + h <= ch, (way, pitch, col, x, y, w, h)
            sheet.paste(small, (col * cw + x, row * ch + y))
    sheet.save(OUT % pitch)
    return sheet


if __name__ == '__main__':
    pitches = [p for p in ('70', '55') if all(os.path.exists(os.path.join(sys.argv[1], '%s_%s.png' % (w, p))) for w, _ in WAYS)]
    for pitch in pitches:
        pack(sys.argv[1], pitch)
