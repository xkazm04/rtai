"""n40 foes: pack a generated DOWN sheet of one n39 street kind into its down card.

  python -I tools/art/new_foe_down_pack.py <down.png> <out.png> [--k=1.0] [--min-area=2500] [--green]

The source is one chroma-green 1536x1024 sheet of five facing bands (down, down-right, right,
up-right, up) with four poses per band: broken a, broken b (a stance break's two sways), dying,
wreck. The card is 5 columns (the facings, RigHeadCard's order) by 4 rows (the poses) of the
kind card's CELL px, every figure on the card's FOOT. The sheet was drawn at the scale of the
kind card it was shown (190 px a standing figure), so --k defaults to 1; the dying and wreck
figures are centred on the foot, the broken ones stand on their planted mass. --min-area: a
broken-off part (the lobber's scoop) smaller than this joins the figure nearest to it.
--green: the lobber's sheet came back olive; its mid-value plates are moved to the card's
green (hue 100), the cream canisters (bright) and the grey steel (unsaturated) stay as drawn.
"""
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, __file__.rsplit('/', 1)[0].rsplit('\\', 1)[0])
import new_foe_pack  # noqa: E402
from new_foe_pack import BANDS, CELL, FOOT, POSES, figures, foot_x, keyed  # noqa: E402


def green(card):
    """The lobber's olive plates re-painted the card's green; a grade, no shape changes."""
    a = np.asarray(card).copy()
    hsv = np.asarray(card.convert('RGB').convert('HSV')).astype(np.float32) / 255.0
    h, s, v = hsv[..., 0] * 360.0, hsv[..., 1], hsv[..., 2]
    plate = (a[..., 3] > 0) & (s >= 0.14) & (v <= 0.72) & (h >= 48.0) & (h <= 140.0)
    hsv[..., 0] = np.where(plate, 100.0 / 360.0, hsv[..., 0])
    hsv[..., 1] = np.where(plate, np.minimum(0.8, s * 2.8), s)
    hsv[..., 2] = np.where(plate, np.minimum(1.0, v * 1.3), v)
    rgb = Image.fromarray((hsv * 255.0).astype(np.uint8), 'HSV').convert('RGB')
    a[..., :3] = np.asarray(rgb)
    return Image.fromarray(a, 'RGBA')


def main(argv):
    k = 1.0
    paths = [a for a in argv if not a.startswith('--')]
    for a in argv:
        if a.startswith('--k='):
            k = float(a.split('=')[1])
        if a.startswith('--min-area='):
            new_foe_pack.MIN_AREA = int(a.split('=')[1])
    src, out = paths
    sheet = keyed(src)
    grid = figures(sheet)
    card = Image.new('RGBA', (CELL[0] * BANDS, CELL[1] * POSES), (0, 0, 0, 0))
    for band in range(BANDS):
        for pose in range(POSES):
            x0, y0, x1, y1 = grid[band][pose]
            cut = sheet[y0:y1, x0:x1]
            fx = foot_x(cut) if pose < 2 else (x1 - x0) / 2.0
            img = Image.fromarray(cut, 'RGBA')
            size = (max(1, round(img.width * k)), max(1, round(img.height * k)))
            img = img.resize(size, Image.LANCZOS)
            cx = band * CELL[0] + FOOT[0] - round(fx * k)
            cy = pose * CELL[1] + FOOT[1] - size[1]
            if cx < band * CELL[0] or cx + size[0] > (band + 1) * CELL[0] or cy < pose * CELL[1]:
                print(f'warning: band {band} pose {pose} leaves its cell ({size})')
            card.alpha_composite(img, (max(cx, 0), max(cy, 0)))
    if '--green' in argv:
        card = green(card)
    card.save(out)
    print(f'{out}: k {k:.3f}, card {card.size}')


if __name__ == '__main__':
    main(sys.argv[1:])
