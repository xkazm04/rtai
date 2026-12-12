"""n39 foes: pack a generated MOVE sheet and ATTACK sheet of one new street kind into its card.

  python -I tools/art/new_foe_pack.py <move.png> <attack.png> <out.png> [--stand=190]

Each source is one chroma-green 1536x1024 sheet of five facing bands (down, down-right, right,
up-right, up) with four poses per band. The card is 5 columns (the same facings, RigHeadCard's
order) by 8 rows (stand, walk a, walk b, hit, tell a, strike a, tell b, strike b) of CELL px
cells, every figure standing on FOOT with one scale for the whole kind (the standing figures'
median height becomes --stand px). Prints the grid it found; exits 1 when a sheet does not hold
twenty figures.
"""
import sys

import numpy as np
from PIL import Image
from scipy import ndimage

CELL = (512, 288)
FOOT = (256, 264)
BANDS = 5
POSES = 4
MIN_AREA = 2500


def keyed(path):
    """RGBA array of `path` with the chroma green removed and its spill pulled out of the edge."""
    rgb = np.asarray(Image.open(path).convert('RGB')).astype(np.float32)
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    green = g - np.maximum(r, b)
    alpha = np.clip(1.0 - (green - 24.0) / 56.0, 0.0, 1.0)
    spill = green > 0
    g = np.where(spill, np.maximum(r, b), g)
    out = np.dstack([r, g, b, alpha * 255.0])
    return out.astype(np.uint8)


def figures(rgba):
    """The twenty figures as [band][pose] boxes (x0, y0, x1, y1), small scraps joined to the nearest."""
    mask = rgba[..., 3] > 96
    mask = ndimage.binary_closing(mask, iterations=2)
    labels, count = ndimage.label(mask)
    boxes = []
    for i, sl in enumerate(ndimage.find_objects(labels), start=1):
        area = int((labels[sl] == i).sum())
        boxes.append([sl[1].start, sl[0].start, sl[1].stop, sl[0].stop, area])
    big = [b for b in boxes if b[4] >= MIN_AREA]
    for s in (b for b in boxes if b[4] < MIN_AREA and b[4] >= 12):
        cx, cy = (s[0] + s[2]) / 2, (s[1] + s[3]) / 2
        near = min(big, key=lambda b: (cx - (b[0] + b[2]) / 2) ** 2 + (cy - (b[1] + b[3]) / 2) ** 2)
        near[0], near[1] = min(near[0], s[0]), min(near[1], s[1])
        near[2], near[3] = max(near[2], s[2]), max(near[3], s[3])
    if len(big) != BANDS * POSES:
        raise SystemExit(f'expected {BANDS * POSES} figures, found {len(big)}')
    big.sort(key=lambda b: (b[1] + b[3]) / 2)
    grid = []
    for band in range(BANDS):
        row = sorted(big[band * POSES:(band + 1) * POSES], key=lambda b: (b[0] + b[2]) / 2)
        grid.append([tuple(b[:4]) for b in row])
    return grid


def foot_x(cut):
    """The x of the figure's planted mass: the centre of the lowest sixth of its ink."""
    alpha = cut[..., 3] > 96
    rows = np.where(alpha.any(axis=1))[0]
    low = alpha[rows[-1] - max(len(rows) // 6, 4):rows[-1] + 1]
    cols = np.where(low.any(axis=0))[0]
    return (cols[0] + cols[-1]) / 2.0


def main(argv):
    stand = 190.0
    paths = [a for a in argv if not a.startswith('--')]
    for a in argv:
        if a.startswith('--stand='):
            stand = float(a.split('=')[1])
    move, attack, out = paths
    sheets = [keyed(move), keyed(attack)]
    grids = [figures(s) for s in sheets]
    heights = sorted(b[3] - b[1] for b in (grids[0][band][0] for band in range(BANDS)))
    k = stand / heights[len(heights) // 2]
    card = Image.new('RGBA', (CELL[0] * BANDS, CELL[1] * POSES * 2), (0, 0, 0, 0))
    for s, (sheet, grid) in enumerate(zip(sheets, grids)):
        for band in range(BANDS):
            for pose in range(POSES):
                x0, y0, x1, y1 = grid[band][pose]
                cut = sheet[y0:y1, x0:x1]
                airborne = s == 1 and pose == 1 and '--leap' in argv
                fx = (x1 - x0) / 2.0 if airborne else foot_x(cut)
                img = Image.fromarray(cut, 'RGBA')
                size = (max(1, round(img.width * k)), max(1, round(img.height * k)))
                img = img.resize(size, Image.LANCZOS)
                cx = band * CELL[0] + FOOT[0] - round(fx * k)
                cy = (s * POSES + pose) * CELL[1] + FOOT[1] - size[1]
                if cx < band * CELL[0] or cx + size[0] > (band + 1) * CELL[0] or cy < (s * POSES + pose) * CELL[1]:
                    print(f'warning: band {band} sheet {s} pose {pose} leaves its cell ({size})')
                card.alpha_composite(img, (max(cx, 0), max(cy, 0)))
    card.save(out)
    print(f'{out}: scale {k:.3f}, stand heights {heights}, card {card.size}')


if __name__ == '__main__':
    main(sys.argv[1:])
