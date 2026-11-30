"""n34 reach: lengthen/shorten one blade cell along its chord (blade_warp.warp), pixel edit only.
Usage: python warp_cell.py <sheet.png> <cells> <cell> gx,gy tx,ty d_px L_px <out.png> [<cmp.png>]"""
import sys
import numpy as np
from PIL import Image
import blade_warp as bw

def main(a):
    src, cells, cell = a[0], int(a[1]), int(a[2])
    G = tuple(float(v) for v in a[3].split(","))
    T = tuple(float(v) for v in a[4].split(","))
    d, L, out = float(a[5]), float(a[6]), a[7]
    im = np.array(Image.open(src).convert("RGBA"))
    w = im.shape[1] // cells
    c = im[:, cell * w:(cell + 1) * w].copy()
    new, nt, bd = bw.warp(c, G, T, d, L, None)
    im[:, cell * w:(cell + 1) * w] = new
    Image.fromarray(im).save(out, optimize=True)
    print("new tip", nt, "tip reach px", bw.tip_reach(c, G, T), "->", bw.tip_reach(new, G, T), "changed px", int((new != c).any(-1).sum()))
    if len(a) > 8:
        s = Image.new("RGBA", (w * 2 * 2, c.shape[0] * 2), (60, 60, 90, 255))
        s.alpha_composite(Image.fromarray(c).resize((w * 2, c.shape[0] * 2), Image.NEAREST), (0, 0))
        s.alpha_composite(Image.fromarray(new).resize((w * 2, c.shape[0] * 2), Image.NEAREST), (w * 2, 0))
        s.convert("RGB").save(a[8])

if __name__ == "__main__":
    main(sys.argv[1:])
