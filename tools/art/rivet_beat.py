"""Cut a generated 5x4 sheet of Rivet (chroma green) into his guard sheet's layout (n39 rivet).

usage: python tools/art/rivet_beat.py <generated.png> <existing rivet_guard.png> <out.png> [scale]

Rows: deflect, hit, fall, land; five facings, front through back (rivet_beat.png, the rows
PlayerGuardPose draws past STAGGER; RivetBeatRows names them). One scale for the whole sheet:
the deflect row's dome width (the widest chord in the top fifth of the figure) levelled with
the guard sheet's standing row, median over the five facings; pass a scale to override it.
Soles on the baseline with SOLE_PAD empty rows under them (PlayerGuardPose.SOLE_PAD), cells at
least the guard sheet's size and a multiple of 4, colours levelled to the guard sheet's mean.
"""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

FACINGS, ROWS, SOLE_PAD = 5, 4, 2
src, guard_path, out = sys.argv[1:4]
override = float(sys.argv[4]) if len(sys.argv) > 4 else 0.0

im = np.asarray(Image.open(src).convert('RGB')).astype(np.float32)
r, g, b = im[..., 0], im[..., 1], im[..., 2]
green = g - np.maximum(r, b)
alpha = np.clip(1.0 - (green - 20.0) / 50.0, 0.0, 1.0)
spill = np.minimum(g, np.maximum(r, b) + 6.0)
g2 = np.where(alpha < 1.0, spill, g)
rgba = np.dstack([r, g2, b, alpha * 255.0]).astype(np.uint8)
solid = alpha > 0.5
solid = ndimage.binary_opening(solid, iterations=1)
labels, n = ndimage.label(solid)
sizes = ndimage.sum(solid, labels, range(1, n + 1))
keep = [i + 1 for i, s in enumerate(sizes) if s > 1500]
boxes = ndimage.find_objects(labels)
figs = []
for i in keep:
    sl = boxes[i - 1]
    figs.append((sl[0].start, sl[0].stop, sl[1].start, sl[1].stop, i))
assert len(figs) == FACINGS * ROWS, 'found %d figures' % len(figs)
figs.sort(key=lambda f: (f[0] + f[1]) / 2)
grid = [sorted(figs[k * FACINGS:(k + 1) * FACINGS], key=lambda f: f[2]) for k in range(ROWS)]

def dome(mask):
    top = mask[:max(int(mask.shape[0] * 0.20), 4)]
    rows = top[top.any(axis=1)]
    left = rows.argmax(axis=1)
    right = rows.shape[1] - rows[:, ::-1].argmax(axis=1)
    return float((right - left).max())

guard = Image.open(guard_path).convert('RGBA')
cw, ch = guard.width // FACINGS, guard.height // ROWS
ga = np.asarray(guard)
ref_dome, ref_h = [], []
for f in range(FACINGS):
    cell = ga[0:ch, f * cw:(f + 1) * cw, 3] > 128
    ys, xs = np.where(cell)
    ref_dome.append(dome(cell[ys.min():ys.max() + 1, xs.min():xs.max() + 1]))
    ref_h.append(ys.max() + 1 - ys.min())
new_dome = []
for f in range(FACINGS):
    y0, y1, x0, x1, i = grid[0][f]
    new_dome.append(dome(labels[y0:y1, x0:x1] == i))
ratios = [a / b for a, b in zip(ref_dome, new_dome)]
scale = override if override > 0 else float(np.median(ratios))
print('dome ref', ref_dome, 'new', new_dome, 'ratios', [round(x, 3) for x in ratios], 'scale', round(scale, 4))

cells = []
for row in grid:
    for (y0, y1, x0, x1, i) in row:
        part = rgba[y0:y1, x0:x1].copy()
        part[..., 3] = np.where(labels[y0:y1, x0:x1] == i, part[..., 3], 0)
        fig = Image.fromarray(part, 'RGBA')
        w, h = max(1, round(fig.width * scale)), max(1, round(fig.height * scale))
        cells.append(fig.resize((w, h), Image.LANCZOS))
maxw = max(c.width for c in cells)
maxh = max(c.height for c in cells)
ncw = max(cw, (maxw + 4 + 3) // 4 * 4)
nch = max(ch, (maxh + SOLE_PAD + 2 + 3) // 4 * 4)
sheet = Image.new('RGBA', (ncw * FACINGS, nch * ROWS), (0, 0, 0, 0))
for k, c in enumerate(cells):
    rr, ff = divmod(k, FACINGS)
    a = np.asarray(c)[..., 3] > 128
    if rr < 2:  # standing rows: centre on the feet (the lowest sixth of the figure)
        feet = a[int(a.shape[0] * 0.84):]
        xs = np.where(feet.any(axis=0))[0]
        cx = (xs.min() + xs.max()) / 2.0 if len(xs) else c.width / 2.0
        cx = (cx + c.width / 2.0) / 2.0  # half way to the body's middle: arms stay inside
    else:
        cx = c.width / 2.0
    x = int(round(ff * ncw + ncw / 2.0 - cx))
    x = min(max(x, ff * ncw), (ff + 1) * ncw - c.width)
    y = rr * nch + nch - SOLE_PAD - c.height
    sheet.alpha_composite(c, (x, y))
sa = np.asarray(sheet).astype(np.float32)
m_new = sa[..., 3] > 200
m_ref = ga[..., 3] > 200
k = [float(ga[..., j][m_ref].mean() / sa[..., j][m_new].mean()) for j in range(3)]
k = [min(max(v, 0.8), 1.3) for v in k]
for j in range(3):
    sa[..., j] = np.clip(sa[..., j] * k[j], 0, 255)
Image.fromarray(sa.astype(np.uint8), 'RGBA').save(out)
print('cell', ncw, nch, 'guard cell', cw, ch, 'max fig', maxw, maxh, 'grade', [round(v, 3) for v in k], '->', out)
