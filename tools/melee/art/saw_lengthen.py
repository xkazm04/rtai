"""n34 reach: the chainsaw's camera cell (p70 rivet_eq_chainsaw.png cell 6: the saw driven at the viewer, facing 90)
draws the saw 1.46 m from him against a 2.10 m hit (1.65 + body). The cell has no room below the bar, so the whole
sheet gets N transparent rows at its bottom and, in cell 6 only, N rows of the bar are inserted at row Y_C (the bar's
plain rust section tiled; everything below, the sparks and the tip, moves down N). The other seven cells keep their
pixels (only the canvas below them grows); code seats them the same (RivetStrips.FOOT_PX, RivetCellFeet.FEET + N).
Usage: python saw_lengthen.py <src.png> <out.png> [N=44] [<cmp.png>]"""
import sys
import numpy as np
from PIL import Image

W, CELL = 273, 6
Y_C = 148            # insert here: below his boots (145), above the spark flares
BAR = (118, 168)     # the bar's columns in the cell
SRC0, SRC_N = 150, 40  # the plain bar rows tiled into the gap

def lengthen(c, n):
    h = c.shape[0]
    out = np.zeros((h + n, c.shape[1], 4), c.dtype)
    out[:Y_C] = c[:Y_C]
    out[Y_C + n:] = c[Y_C:]
    for y in range(Y_C, Y_C + n):
        sy = SRC0 + (y - Y_C) % SRC_N
        out[y, BAR[0]:BAR[1]] = c[sy, BAR[0]:BAR[1]]
    return out

if __name__ == "__main__":
    src, dst = sys.argv[1], sys.argv[2]
    n = int(sys.argv[3]) if len(sys.argv) > 3 else 44
    im = np.array(Image.open(src).convert("RGBA"))
    h = im.shape[0]
    new = np.zeros((h + n, im.shape[1], 4), im.dtype)
    new[:h] = im
    cell = im[:, CELL * W:(CELL + 1) * W]
    new[:, CELL * W:(CELL + 1) * W] = lengthen(cell, n)
    Image.fromarray(new).save(dst, optimize=True)
    print("sheet", im.shape[:2], "->", new.shape[:2])
    if len(sys.argv) > 4:
        t = Image.new("RGBA", (W * 2, h + n), (60, 60, 90, 255))
        t.alpha_composite(Image.fromarray(np.pad(cell, ((0, n), (0, 0), (0, 0)))), (0, 0))
        t.alpha_composite(Image.fromarray(new[:, CELL * W:(CELL + 1) * W]), (W, 0))
        t.convert("RGB").save(sys.argv[4])
