"""n34 reach: the bare claw's strike grid (p70/rivet_strike.png, 3 cols x 8 rows, 244 x 231 px cells) draws
its raised claw and forearm farther from him than the claw hits (wind-up cells: 135, 180, 225; the strike
cell at 270). Each EDIT moves the claw hand and the forearm tail d px toward the shoulder (shift_tail).
Usage: python claw_windup.py <src rivet_strike.png> <out.png> [<cmp.png>]"""
import sys
import numpy as np
from PIL import Image
from shift_tail import shift_tail

W, H = 244, 231
# row, col, P0 (cell px), unit chord (toward the claw), d px (< 0 = shorter), half width px
EDITS = [
    (5, 0, (188, 48), (0.5, -0.87), -24, 14, 20, 6),
    (6, 0, (182, 56), (0.45, -0.89), -14, 14, 20, 6),
    (7, 0, (182, 50), (0.35, -0.94), -22, 15, 20, 6),
    (4, 1, (173, 30), (0.1, -1.0), -46, 11, 16, 6),
    (7, 1, (34, 38), (-0.87, -0.5), -30, 11, 12, 6, 4),
    (7, 1, (184, 120), (0.55, 0.83), -8, 12, 0, 0, 2),
]

def main(src, out, cmp=None):
    im = np.array(Image.open(src).convert("RGBA"))
    before = im.copy()
    for r, c, p0, u, d, hw, wide, hand, *inner in EDITS:
        cell = im[r * H:(r + 1) * H, c * W:(c + 1) * W].copy()
        im[r * H:(r + 1) * H, c * W:(c + 1) * W] = shift_tail(cell, p0, u, d, hw, wide, hand, *inner)
    Image.fromarray(im).save(out, optimize=True)
    print("changed px", int((im != before).any(-1).sum()))
    if cmp:
        tiles = []
        for r, c, *_ in EDITS:
            a = Image.fromarray(before[r * H:(r + 1) * H, c * W:(c + 1) * W])
            b = Image.fromarray(im[r * H:(r + 1) * H, c * W:(c + 1) * W])
            t = Image.new("RGBA", (W * 2, H), (60, 60, 90, 255))
            t.alpha_composite(a, (0, 0)); t.alpha_composite(b, (W, 0)); tiles.append(t)
        m = Image.new("RGBA", (W * 4, H * 3), (60, 60, 90, 255))
        for i, t in enumerate(tiles):
            m.alpha_composite(t, ((i % 2) * W * 2, (i // 2) * H))
        m.convert("RGB").save(cmp)

if __name__ == "__main__":
    main(*sys.argv[1:])
