"""Cut the generated roll sheets (chroma green, a grid of poses) into rivet_roll.png.

usage: python tools/art/rivet_roll/pack.py <dir of generated sheets> [70] [55]
       (reads <dir>/<way>_<pitch>.png, ways right fright front bright back left redraw, pitches 70 55; writes
        project/features/characters/art/view/p70|p55/rivet_roll.png)

Every sheet was painted over the dummy's pose guide (guide.py), so each figure is laid back over the dummy's own
silhouette (the shift with the best overlap; one size for the whole sheet) and takes the dummy's ground point: the
spot under his centre of mass at road level. That point is the cell's bottom middle, FOOT px above its edge
(rivet_dodge.json foot_px). `redraw` holds the second round's cells (poses.REDRAWN). Each sheet's bronze is brought to
the walk's and run's of the same facing, dark, middle and light alike, each row's helmet to the run's (AS_RUN), and his collar is repainted as the run's flat band (collar.py).
Rows as in the run grid (RivetFrames.BASE_OCT); down-left and up-left are the right-hand sheets mirrored.
"""
import os
import sys
import numpy as np
from math import pi
from PIL import Image
from scipy import ndimage

sys.path.insert(0, os.path.dirname(__file__))
from dummy import ART, PX, body, render  # noqa: E402
from collar import harden, repaint  # noqa: E402
from poses import REDRAWN, of  # noqa: E402

WAYS = [('front', 2), ('fright', 1), ('right', 0), ('bright', 7), ('back', 6), (None, 3), ('left', 4), (None, 5)]
MIRROR = {5: 1, 7: 3}  # row: the row it mirrors
COLS = 8
FLAT = ('left', 'redraw')  # the second round's sheets: their collar was painted flat
FOOT = 76
CELL = (260, 276)
SCALE = 0.5  # generated px to sheet px (the run's 165 px standing height)
W, H = 1536, 1024
PAD = 44
STEPS = (2, 10, 25, 50, 75, 90, 98)
# Each row's size, his helmet against the run's of that facing (tools/art/rivet_hips.py girth()): the run grids are not
# painted at one size, and a dodge that starts and ends in them must not swell.
AS_RUN = {'70': (.97, .92, .97, .90, .95, .88, .96, .89), '55': (.90, .99, 1.0, .90, .90, .95, .95, .87)}
INK = 1.035  # the brush outline round a figure of the dummy's exact size
VIEW = os.path.join(os.path.dirname(__file__), '../../../project/features/characters/art/view')
# The grids whose bronze he wears, and how the game darkens them (RivetBeatsDraw.GRADE).
WORN = {'70': (('rivet_walk8', (1, 1, 1)), ('rivet_run8', (1, 1, 1))),
        '55': (('rivet_walk8', (.79, .83, .75)), ('rivet_run8', (.78, .83, .75)))}


def key(path):
    im = np.asarray(Image.open(path).convert('RGB').resize((W, H), Image.LANCZOS)).astype(np.float32)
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


def figures(path, pitch, cells, cols):
    """One (rgba crop, ground point in it, overlap, pose, heading) a cell, and the factor to the dummy's size."""
    im = key(path)
    w, h = W / cols, H / 2
    solid = ndimage.binary_opening(im[..., 3] > 128, iterations=1)
    labels, n = ndimage.label(solid)
    mid = ndimage.center_of_mass(solid, labels, range(1, n + 1))
    area = ndimage.sum(solid, labels, range(1, n + 1))
    out, sizes = [], []
    for i, (p, o) in enumerate(cells):
        own = [k + 1 for k in range(n) if area[k] > 150 and int(mid[k][0] // h) * cols + int(mid[k][1] // w) == i]
        mask = np.isin(labels, own)
        near = ndimage.binary_dilation(mask, iterations=3)
        fig = im.copy()
        fig[..., 3] = np.where(near, fig[..., 3], 0)
        ys, xs = np.where(near)
        y0, y1, x0, x1 = max(ys.min() - PAD, 0), ys.max() + PAD, max(xs.min() - PAD, 0), xs.max() + PAD
        fig, mask = fig[y0:y1, x0:x1], mask[y0:y1, x0:x1]
        spheres, _ = body(p, 'p' + pitch)
        guide = np.asarray(render(spheres, o * pi / 4, ART['p' + pitch], PX['p' + pitch], (700, 700), (350, 420)))[..., 3] > 0
        size = float(np.sqrt(mask.sum() / guide.sum())) / INK
        small = guide if abs(size - 1) < .1 else np.asarray(render(
            spheres, o * pi / 4, ART['p' + pitch], PX['p' + pitch] * size, (700, 700), (350, 420)))[..., 3] > 0
        dx, dy, over = best_shift(mask, small)
        sizes.append(size)
        out.append((fig, (350 - dx, 420 - dy), over, p, o))
    return out, 1 / float(np.median(sizes))


def bronze(rgb):
    """0..1: how much a colour is his metal (not the hazard orange, the visor, the hose or the ink)."""
    v, lo = rgb.max(axis=-1), rgb.min(axis=-1)
    sat = 1 - lo / np.maximum(v, 1)
    return np.clip((sat - .12) / .08, 0, 1) * np.clip((.68 - sat) / .06, 0, 1) * np.clip((v - 45) / 20, 0, 1)


def spread(rgb):
    return np.percentile(rgb[bronze(rgb) > .9], STEPS, axis=0)


def worn(pitch, row):
    """The colours of his metal in the walk and (twice as heavy) the run of one facing as the game shows them."""
    out = []
    for name, grade in WORN[pitch]:
        a = np.asarray(Image.open(os.path.join(VIEW, 'p' + pitch, name + '.png')).convert('RGBA')).astype(np.float32)
        h = a.shape[0] // len(WAYS)
        a = a[row * h:(row + 1) * h]
        out.append(spread(a[a[..., 3] > 250][:, :3] * np.array(grade)))
    return (out[0] + 2 * out[1]) / 3


def grade(fig, have, want):
    rgb = fig[..., :3]
    k = bronze(rgb)[..., None]
    new = np.stack([np.interp(rgb[..., c], np.r_[0, have[:, c], 255], np.r_[0, want[:, c], max(255, want[-1, c])]) for c in range(3)], -1)
    return np.dstack([rgb * (1 - k) + new * k, fig[..., 3]])


def cell(fig, at, size):
    """The figure at sheet scale in its cell, ground point at the bottom middle."""
    cw, ch = CELL
    pre = fig.copy()
    pre[..., :3] *= pre[..., 3:] / 255.0
    img = Image.fromarray(np.clip(pre, 0, 255).astype(np.uint8), 'RGBA')
    w, h = round(img.width * size), round(img.height * size)
    a = np.asarray(img.resize((w, h), Image.LANCZOS)).astype(np.float32)
    a[..., :3] = np.where(a[..., 3:] > 0, a[..., :3] * 255.0 / np.maximum(a[..., 3:], 1), 0)
    small = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')
    out = Image.new('RGBA', CELL, (0, 0, 0, 0))
    x, y = round(cw / 2 - at[0] * size), round(ch - FOOT - at[1] * size)
    l, t, r, b = small.getbbox()
    assert x + l >= 0 and y + t >= 0 and x + r <= cw and y + b <= ch, (x + l, y + t, x + r, y + b)
    out.paste(small, (x, y))
    return out


def sheet_cells(path, pitch, cells, cols, rows):
    """The packed cells of one generated sheet, in its order; `rows` = the row each is drawn for."""
    figs, fit = figures(path, pitch, cells, cols)
    have = spread(np.concatenate([f[f[..., 3] > 250][:, :3] for f, *_ in figs]))
    print(os.path.basename(path), 'overlap', [round(f[2], 2) for f in figs], 'metal', have[len(STEPS) // 2].round(), 'size', round(fit, 3), flush=True)
    out = []
    for (f, at, _, p, o), row in zip(figs, rows):
        f = grade(f, have, worn(pitch, row))
        flat = os.path.basename(path).split('_')[0] in FLAT
        f = harden(f, 'p' + pitch) if flat else repaint(f, at, p, o, 'p' + pitch, 1 / fit)
        out.append(cell(f, at, SCALE * fit * AS_RUN[pitch][row]))
    return out


def drawn(src, pitch, row, of_row):
    """The eight cells of `row`, from the drawings of `of_row` (itself, or the row it mirrors)."""
    way, o = WAYS[of_row]
    path = lambda name: os.path.join(src, '%s_%s.png' % (name, pitch))
    out = sheet_cells(path(way), pitch, [(p, o) for p in of(o)], 4, [row] * COLS)
    again = sheet_cells(path('redraw'), pitch, [(of(a)[i], a) for i, a in REDRAWN], 5, [row] * len(REDRAWN))
    for (i, a), c in zip(REDRAWN, again):
        if a == o:
            out[i] = c
    return out if row == of_row else [c.transpose(Image.FLIP_LEFT_RIGHT) for c in out]


def pack(src, pitch):
    cw, ch = CELL
    sheet = Image.new('RGBA', (cw * COLS, ch * len(WAYS)), (0, 0, 0, 0))
    for row in range(len(WAYS)):
        for col, c in enumerate(drawn(src, pitch, row, MIRROR.get(row, row))):
            sheet.paste(c, (col * cw, row * ch))
    sheet.save(os.path.join(VIEW, 'p' + pitch, 'rivet_roll.png'))


if __name__ == '__main__':
    for pitch in ('70', '55'):
        if len(sys.argv) < 3 or pitch in sys.argv[2:]:
            pack(sys.argv[1], pitch)
