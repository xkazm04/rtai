"""n34 reach: shorten (d < 0) a rod-like weapon whose end is a head (a baton's spiked head): everything past P0
along the unit chord u within +-half_w px is moved d px along u; the band between is cleared first (the rod is a
plain cylinder, so the joint hides). Pixel edit only, nothing outside the band changes.
Usage: python shift_tail.py <sheet.png> <cells> <cell> p0x,p0y ux,uy d half_w <out.png> [<cmp.png>]"""
import sys
import numpy as np
from scipy import ndimage
from PIL import Image

def shift_tail(c, P0, u, d, half_w, wide=0.0, hand=6.0, inner=2.0):
    u = np.array(u, float); u /= np.hypot(*u)
    v = np.array([-u[1], u[0]])
    h, w = c.shape[:2]
    ys, xs = np.mgrid[0:h, 0:w]
    s = (xs - P0[0]) * u[0] + (ys - P0[1]) * u[1]
    p = (xs - P0[0]) * v[0] + (ys - P0[1]) * v[1]
    band = np.abs(p) <= half_w
    cap = (p <= half_w + wide) & (p >= -half_w - inner)   # past `hand` px the tail is `wide` px wider on the outer side (a claw's prongs)
    tail = (band & (s >= 0)) | (cap & (s >= hand))
    out = c.copy()
    out[(band & (s >= d)) | (cap & (s >= hand + d))] = 0   # d < 0: clears from the new head position back
    ty, tx = np.nonzero(tail)
    nx = np.round(tx + d * u[0]).astype(int)
    ny = np.round(ty + d * u[1]).astype(int)
    ok = (nx >= 0) & (nx < w) & (ny >= 0) & (ny < h) & (c[ty, tx, 3] > 0)
    out[ny[ok], nx[ok]] = c[ty[ok], tx[ok]]
    a = out[..., 3] > 0                       # orphans: an opaque pixel with no opaque neighbour, in the band, goes
    n = sum(np.roll(np.roll(a, i, 0), j, 1) for i in (-1, 0, 1) for j in (-1, 0, 1)) - a
    out[a & (n == 0) & band] = 0
    lab, k = ndimage.label(out[..., 3] > 0, structure=np.ones((3, 3)))   # slivers the band cut off the head
    for i in range(1, k + 1):
        m = lab == i
        if m.sum() < 80:
            out[m] = 0
    return out

def main(a):
    src, cells, cell = a[0], int(a[1]), int(a[2])
    P0 = [float(x) for x in a[3].split(",")]
    u = [float(x) for x in a[4].split(",")]
    d, half_w, out = float(a[5]), float(a[6]), a[7]
    im = np.array(Image.open(src).convert("RGBA"))
    w = im.shape[1] // cells
    c = im[:, cell * w:(cell + 1) * w].copy()
    new = shift_tail(c, P0, u, d, half_w)
    im[:, cell * w:(cell + 1) * w] = new
    Image.fromarray(im).save(out, optimize=True)
    print("changed px", int((new != c).any(-1).sum()))
    if len(a) > 8:
        s = Image.new("RGBA", (w * 4, c.shape[0] * 2), (60, 60, 90, 255))
        s.alpha_composite(Image.fromarray(c).resize((w * 2, c.shape[0] * 2), Image.NEAREST), (0, 0))
        s.alpha_composite(Image.fromarray(new).resize((w * 2, c.shape[0] * 2), Image.NEAREST), (w * 2, 0))
        s.convert("RGB").save(a[8])

if __name__ == "__main__":
    main(sys.argv[1:])
